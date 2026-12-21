/**
 * Browser-agnostic abstraction of key-value web storage.
 *
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

export const IMPL_MEMORY = 0;
export const IMPL_HUB_STORAGE = 1;
export const IMPL_IFRAME_INDEXED_DB = 2;

export type StorageImplementation =
  | typeof IMPL_MEMORY
  | typeof IMPL_HUB_STORAGE
  | typeof IMPL_IFRAME_INDEXED_DB;

type StorageBackend = {
  impl: StorageImplementation;
  get(key: string, strict?: boolean): Promise<any>;
  set(key: string, value: any): Promise<void>;
  remove(key: string): Promise<void>;
  clear(): Promise<void>;
};

export type StorageDiagnostic = {
  level: 'info' | 'warn' | 'error';
  message: string;
};

const testGeneric = (testFn: () => boolean) => (): boolean => {
  try {
    return Boolean(testFn());
  } catch {
    return false;
  }
};

const testHubStorage = testGeneric(
  () => window.hubStorage && !!window.hubStorage.getItem,
);

const STORAGE_CDN_TIMEOUT = 5000;
const persistedStorageKeys = [
  'panel-settings',
  'chat-state',
  'chat-messages',
  'chat-messages-recovery',
];
const legacyHubMigrationKeys = ['panel-settings'];

async function enableHubStorage(): Promise<boolean> {
  if (testHubStorage()) return true;

  return new Promise((resolve) => {
    const finish = (available: boolean) => {
      clearTimeout(timeout);
      document.removeEventListener('byondstorageupdated', listener);
      resolve(available);
    };
    const listener = () => {
      // BYOND can announce the option before exposing the storage object.
      setTimeout(() => {
        if (testHubStorage()) finish(true);
      }, 1);
    };
    const timeout = setTimeout(
      () => finish(testHubStorage()),
      STORAGE_CDN_TIMEOUT,
    );

    document.addEventListener('byondstorageupdated', listener);
    try {
      Byond.winset(null, 'browser-options', '+byondstorage');
      if (testHubStorage()) finish(true);
    } catch {
      finish(false);
    }
  });
}

class MemoryBackend implements StorageBackend {
  public readonly impl = IMPL_MEMORY;
  private store = new Map<string, any>();

  async get(key: string): Promise<any> {
    return this.store.get(key);
  }

  async set(key: string, value: any): Promise<void> {
    this.store.set(key, value);
  }

  async remove(key: string): Promise<void> {
    this.store.delete(key);
  }

  async clear(): Promise<void> {
    this.store.clear();
  }
}

class HubStorageBackend implements StorageBackend {
  public impl: StorageImplementation;

  constructor() {
    this.impl = IMPL_HUB_STORAGE;
  }

  async get(key: string): Promise<any> {
    const value = await window.hubStorage.getItem(key);
    if (typeof value === 'string') {
      return JSON.parse(value);
    }
    return undefined;
  }

  async set(key: string, value: any): Promise<void> {
    await window.hubStorage.setItem(key, JSON.stringify(value));
  }

  async remove(key: string): Promise<void> {
    window.hubStorage.removeItem(key);
  }

  async clear(): Promise<void> {
    window.hubStorage.clear();
  }
}

class IFrameIndexedDbBackend implements StorageBackend {
  public impl: StorageImplementation;

  private documentElement: HTMLIFrameElement;
  private iframeWindow: Window;
  private supportsWriteReceipts = false;
  private onReadTimeout: (key: string) => void;
  // keys we asked for but never heard back about. this is like, so we can differientate them from "keys that just had no value at all"
  private unreadKeys = new Set<string>();

  constructor(onReadTimeout: (key: string) => void) {
    this.impl = IMPL_IFRAME_INDEXED_DB;
    this.onReadTimeout = onReadTimeout;
  }

  async ready(): Promise<boolean | null> {
    const iframe = document.createElement('iframe');
    iframe.style.display = 'none';
    iframe.allow = 'storage-access';
    iframe.src = Byond.storageCdn;

    const completePromise: Promise<boolean> = new Promise((resolve) => {
      const listener = (message: MessageEvent) => {
        if (message.source !== iframe.contentWindow) return;
        if (message.data === 'supports-write-receipts') {
          this.supportsWriteReceipts = true;
        } else if (message.data === 'ready') {
          resolveReady(true);
        }
      };
      const resolveReady = (ready: boolean) => {
        clearTimeout(timeout);
        window.removeEventListener('message', listener);
        resolve(ready);
      };
      const timeout = setTimeout(
        () => resolveReady(false),
        STORAGE_CDN_TIMEOUT,
      );

      fetch(Byond.storageCdn, { method: 'HEAD' })
        .then((response) => {
          if (response.status !== 200) {
            resolveReady(false);
          }
        })
        .catch(() => {
          resolveReady(false);
        });

      window.addEventListener('message', listener);
    });

    this.documentElement = document.body.appendChild(iframe);
    if (!this.documentElement.contentWindow) {
      return new Promise((res) => res(false));
    }

    this.iframeWindow = this.documentElement.contentWindow;

    return completePromise;
  }

  async get(key: string, strict = false): Promise<any> {
    const promise = new Promise((resolve, reject) => {
      const listener = (message: MessageEvent) => {
        if (
          message.source === this.iframeWindow &&
          message.data.key &&
          message.data.key === key
        ) {
          clearTimeout(timeout);
          window.removeEventListener('message', listener);
          this.unreadKeys.delete(key);
          resolve(message.data.value);
        }
      };
      const timeout = setTimeout(() => {
        window.removeEventListener('message', listener);
        this.unreadKeys.add(key);
        this.onReadTimeout(key);
        if (strict) {
          reject(new Error(`Timed out reading ${key}.`));
        } else {
          resolve(undefined);
        }
      }, STORAGE_CDN_TIMEOUT);

      window.addEventListener('message', listener);
    });

    this.iframeWindow.postMessage({ type: 'get', key: key }, '*');
    return promise;
  }

  async set(key: string, value: any): Promise<void> {
    if (this.unreadKeys.has(key)) return;
    this.iframeWindow.postMessage({ type: 'set', key: key, value: value }, '*');
  }

  canConfirm(key: string): boolean {
    return this.supportsWriteReceipts && !this.unreadKeys.has(key);
  }

  async setWithReceipt(key: string, value: any): Promise<void> {
    const { port1, port2 } = new MessageChannel();
    let timeout: ReturnType<typeof setTimeout> | undefined;
    try {
      await new Promise<void>((resolve, reject) => {
        timeout = setTimeout(
          () => reject(new Error(`Timed out saving ${key}.`)),
          STORAGE_CDN_TIMEOUT,
        );
        port1.onmessage = ({ data }) => {
          if (data === true) resolve();
          else reject(new Error(`Failed to save ${key}.`));
        };
        this.iframeWindow.postMessage({ type: 'set', key, value }, '*', [
          port2,
        ]);
      });
    } finally {
      clearTimeout(timeout);
      port1.close();
    }
  }

  async remove(key: string): Promise<void> {
    this.iframeWindow.postMessage({ type: 'remove', key: key }, '*');
  }

  async clear(): Promise<void> {
    this.iframeWindow.postMessage({ type: 'clear' }, '*');
  }

  async destroy(): Promise<void> {
    document.body.removeChild(this.documentElement);
  }
}

/**
 * Web Storage Proxy object, which selects the best backend available
 * depending on the environment.
 */
class StorageProxy {
  private backendPromise: Promise<StorageBackend>;
  private diagnostics: StorageDiagnostic[] = [];
  private listener?: (diagnostic: StorageDiagnostic) => void;

  private log(level: StorageDiagnostic['level'], message: string) {
    const diagnostic = { level, message };
    this.diagnostics.push(diagnostic);
    this.listener?.(diagnostic);
  }

  /** Calls `listener` with every diagnostic logged so far, then with each new one as it happens. */
  subscribe(listener: (diagnostic: StorageDiagnostic) => void): void {
    this.listener = listener;
    for (const diagnostic of this.diagnostics) {
      listener(diagnostic);
    }
  }

  constructor() {
    this.backendPromise = (async () => {
      // Prefer the configured iframe storage when available. hubStorage may
      // already be enabled by another window/server, but the iframe origin is
      // the server-configured storage boundary.
      if (Byond.storageCdn) {
        const iframe = new IFrameIndexedDbBackend((key) =>
          this.log(
            'warn',
            `Timed out reading '${key}'. Using defaults for now, and not saving over what you had.`,
          ),
        );

        if ((await iframe.ready()) === true) {
          this.log('info', `Using iframe storage (${Byond.storageCdn})`);

          if (await iframe.get('byondstorage-migrated')) return iframe;

          const iframeHasPersistedStorage = (
            await Promise.all(
              persistedStorageKeys.map((setting) => iframe.get(setting)),
            )
          ).some((settings) => settings !== undefined);

          if (!iframeHasPersistedStorage) {
            this.log(
              'info',
              'No existing iframe data, migrating from byondstorage',
            );
            const hubStorageWasEnabled = testHubStorage();
            if (!hubStorageWasEnabled && !(await enableHubStorage())) {
              this.log(
                'warn',
                'Legacy BYOND storage was unavailable. Using the storage CDN.',
              );
              return iframe;
            }

            const hub = new HubStorageBackend();

            // Migrate safe legacy settings from byondstorage to the IFrame.
            // Chat history may contain server-specific HTML/components from
            // other codebases that shared the old byondstorage namespace.
            const migrated = await Promise.all(
              legacyHubMigrationKeys.map(async (setting) => {
                let timeout: ReturnType<typeof setTimeout> | undefined;
                try {
                  const settings = await Promise.race([
                    hub.get(setting),
                    new Promise<never>((_, reject) => {
                      timeout = setTimeout(
                        () => reject(new Error('Legacy storage read timed out.')),
                        STORAGE_CDN_TIMEOUT,
                      );
                    }),
                  ]);
                  if (settings !== undefined) {
                    await iframe.set(setting, settings);
                    this.log('info', `Migrated '${setting}' from byondstorage`);
                  }
                  return true;
                } catch {
                  this.log(
                    'warn',
                    `Failed to migrate '${setting}' from byondstorage`,
                  );
                  return false;
                } finally {
                  clearTimeout(timeout);
                }
              }),
            );

            if (!hubStorageWasEnabled) {
              Byond.winset(null, 'browser-options', '-byondstorage');
            }
            if (migrated.includes(false)) return iframe;
          }

          await iframe.set('byondstorage-migrated', true);

          return iframe;
        }

        this.log(
          'warn',
          `Iframe storage failed to load from ${Byond.storageCdn}`,
        );
        iframe.destroy();
      } else {
        this.log('info', 'No storage CDN configured');
      }

      if (testHubStorage()) {
        this.log(
          Byond.storageCdn ? 'warn' : 'info',
          'Falling back to hubStorage (byondstorage)',
        );
        return new HubStorageBackend();
      }

      // IFrame hasn't worked out for us, we'll need to enable byondstorage
      this.log(
        Byond.storageCdn ? 'warn' : 'info',
        'Enabling byondstorage as last resort',
      );
      if (await enableHubStorage()) {
        return new HubStorageBackend();
      }

      return this.memoryFallback();
    })().catch(() => this.memoryFallback());
  }

  private memoryFallback(): StorageBackend {
    this.log(
      'warn',
      'Persistent storage is unavailable. Changes will last for this session.',
    );
    return new MemoryBackend();
  }

  async getImpl(): Promise<StorageImplementation> {
    return (await this.backendPromise).impl;
  }

  async get(key: string, strict = false): Promise<any> {
    const backend = await this.backendPromise;
    if (strict) return backend.get(key, true);
    try {
      return await backend.get(key);
    } catch {
      // usually a save that got cut off halfway, so it isn't valid json anymore. nothing in there to rescue, and letting it throw leaves chat dead on every join
      this.log(
        'warn',
        `Your saved '${key}' was unreadable, so it's starting fresh.`,
      );
      return undefined;
    }
  }

  async set(key: string, value: any): Promise<void> {
    const backend = await this.backendPromise;
    return backend.set(key, value);
  }

  // A legacy iframe accepts writes without confirming them. The caller
  // must verify those writes before rotating recovery snapshots.
  async setWithConfirmation(key: string, value: any): Promise<boolean> {
    const backend = await this.backendPromise;
    if (backend instanceof IFrameIndexedDbBackend && backend.canConfirm(key)) {
      await backend.setWithReceipt(key, value);
      return true;
    }
    await backend.set(key, value);
    return backend.impl !== IMPL_IFRAME_INDEXED_DB;
  }

  async remove(key: string): Promise<void> {
    const backend = await this.backendPromise;
    return backend.remove(key);
  }

  async clear(): Promise<void> {
    const backend = await this.backendPromise;
    return backend.clear();
  }
}

export const storage = new StorageProxy();
