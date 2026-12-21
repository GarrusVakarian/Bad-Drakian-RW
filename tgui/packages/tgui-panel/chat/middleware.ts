/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import type { Store } from 'common/redux';
import { IMPL_IFRAME_INDEXED_DB, storage } from 'common/storage';
import DOMPurify from 'dompurify';

import { connectionLost } from '../game/actions';
import {
  addHighlightSetting,
  importSettings,
  loadSettings,
  removeHighlightSetting,
  updateHighlightSetting,
  updateSettings,
} from '../settings/actions';
import { selectSettings } from '../settings/selectors';
import {
  addChatPage,
  changeChatPage,
  changeScrollTracking,
  clearChat,
  loadChat,
  moveChatPageLeft,
  moveChatPageRight,
  rebuildChat,
  removeChatPage,
  saveChatToDisk,
  toggleAcceptedType,
  updateMessageCount,
} from './actions';
import { MAX_CHAT_MESSAGES, MESSAGE_SAVE_INTERVAL } from './constants';
import { createMessage, serializeMessage } from './model';
import { chatRenderer } from './renderer';
import { selectChat, selectCurrentChatPage } from './selectors';
import { SequenceTracker } from './sequences';

storage.subscribe((diagnostic) => {
  if (diagnostic.level === 'info') return;
  const notice = document.createElement('span');
  notice.className = 'warning';
  notice.textContent = diagnostic.message;
  chatRenderer.processBatch([
    createMessage({ type: 'internal/storage', html: notice.outerHTML }),
  ]);
});

// List of blacklisted tags
const FORBID_TAGS = ['a', 'iframe', 'link', 'video'];

const CHAT_HISTORY_KEY = 'chat-messages';
const CHAT_RECOVERY_KEY = 'chat-messages-recovery';
const CHAT_HISTORY_RETRY_DELAY = 500;
const CHAT_STORAGE_READ_TIMEOUT = 1500;
const CHAT_SAVE_SLICE_MS = 2;

class InvalidChatSnapshot extends Error {}

const readChatStorage = async (key: string) => {
  if ((await storage.getImpl()) === IMPL_IFRAME_INDEXED_DB) {
    // Iframe reads already enforce their own deadline.
    return storage.get(key, true);
  }
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    return await Promise.race([
      storage.get(key, true),
      new Promise<never>((_, reject) => {
        timer = setTimeout(() => {
          reject(new Error(`Timed out reading ${key}.`));
        }, CHAT_STORAGE_READ_TIMEOUT);
      }),
    ]);
  } finally {
    clearTimeout(timer);
  }
};

type ChatHistory = {
  revision: number;
  savedAt?: number;
  messages: ReturnType<typeof serializeMessage>[];
};

const writeChatHistory = async (key: string, snapshot: ChatHistory) => {
  if (!(await storage.setWithConfirmation(key, snapshot))) {
    // Older storage iframes require a readback.
    const saved = await readChatStorage(key);
    if (
      saved?.revision !== snapshot.revision ||
      saved?.savedAt !== snapshot.savedAt
    ) {
      throw new Error(`Could not verify the chat snapshot at ${key}.`);
    }
  }
};

// A reconnect divider alone must not make a damaged snapshot outrank readable chat.
// Empty snapshots and snapshots containing only dividers can follow Clear Chat.
const hasReadableMessages = (messages: ChatHistory['messages']) =>
  messages.every((message) => message?.type === 'internal/reconnected') ||
  messages.some(
    (message) =>
      message &&
      message.type !== 'internal/reconnected' &&
      ((typeof message.text === 'string' && message.text.length > 0) ||
        (typeof message.html === 'string' && message.html.length > 0)),
  );

const readChatHistory = async (
  key: string,
): Promise<ChatHistory | undefined> => {
  const value = await readChatStorage(key);
  if (value === null || value === undefined) {
    return undefined;
  }
  // Old versions stored a bare array under either key.
  if (Array.isArray(value) && hasReadableMessages(value)) {
    return { revision: 0, messages: value };
  }
  if (
    Number.isSafeInteger(value.revision) &&
    value.revision > 0 &&
    Array.isArray(value.messages) &&
    hasReadableMessages(value.messages)
  ) {
    return {
      revision: value.revision,
      savedAt: Number.isFinite(value.savedAt) ? value.savedAt : undefined,
      messages: value.messages,
    };
  }
  throw new InvalidChatSnapshot('Invalid saved chat snapshot.');
};

const readChatHistoryWithRetry = async (key: string) => {
  try {
    return await readChatHistory(key);
  } catch {
    await new Promise((resolve) =>
      setTimeout(resolve, CHAT_HISTORY_RETRY_DELAY),
    );
    return readChatHistory(key);
  }
};

const otherHistoryKey = (key: string) =>
  key === CHAT_HISTORY_KEY ? CHAT_RECOVERY_KEY : CHAT_HISTORY_KEY;

const isDamagedSnapshot = (error: unknown) =>
  error instanceof InvalidChatSnapshot || error instanceof SyntaxError;

const selectChatHistory = async () => {
  const [primary, recovery] = await Promise.allSettled([
    readChatHistoryWithRetry(CHAT_HISTORY_KEY),
    readChatHistoryWithRetry(CHAT_RECOVERY_KEY),
  ]);
  if (primary.status === 'rejected' && recovery.status === 'rejected') {
    if (
      !isDamagedSnapshot(primary.reason) ||
      !isDamagedSnapshot(recovery.reason)
    ) {
      throw new Error('Neither saved chat snapshot could be read.');
    }
    // Start a new log only when both reads confirmed damaged data.
    return {
      key: CHAT_RECOVERY_KEY,
      history: undefined,
      protectedKey: undefined,
      fallback: undefined,
    };
  }

  const protectedKey =
    primary.status === 'rejected' && !isDamagedSnapshot(primary.reason)
      ? CHAT_HISTORY_KEY
      : recovery.status === 'rejected' && !isDamagedSnapshot(recovery.reason)
        ? CHAT_RECOVERY_KEY
        : undefined;
  const main = primary.status === 'fulfilled' ? primary.value : undefined;
  const backup = recovery.status === 'fulfilled' ? recovery.value : undefined;
  // Legacy recovery arrays were written only after a primary read failed.
  if (
    backup &&
    (!main ||
      backup.revision > main.revision ||
      (backup.revision === main.revision &&
        (backup.savedAt ?? 0) >= (main.savedAt ?? 0)))
  ) {
    return {
      key: CHAT_RECOVERY_KEY,
      history: backup,
      protectedKey,
      fallback: main,
    };
  }
  if (main) {
    return {
      key: CHAT_HISTORY_KEY,
      history: main,
      protectedKey,
      fallback: backup,
    };
  }
  // If one key is unreadable and the other is empty, write to the empty key.
  return {
    key: primary.status === 'rejected' ? CHAT_HISTORY_KEY : CHAT_RECOVERY_KEY,
    history: undefined,
    protectedKey,
    fallback: undefined,
  };
};

const restoreChatMessages = (history: ChatHistory, version4: boolean) => {
  const batch: ChatHistory['messages'] = [];
  const messages =
    history.messages.length > MAX_CHAT_MESSAGES
      ? history.messages.slice(-MAX_CHAT_MESSAGES)
      : history.messages;
  for (const message of messages) {
    if (!message || typeof message !== 'object' || Array.isArray(message)) {
      continue;
    }
    const { type, text, html, times, createdAt } = message;
    const plainText = typeof text === 'string' ? text : undefined;
    // Version 4 stored markup in text. Version 5 split plain text and HTML.
    const legacyHtml = version4 && typeof html !== 'string';
    const savedHtml = legacyHtml ? plainText : html;
    const restoredHtml =
      typeof savedHtml === 'string' && savedHtml
        ? DOMPurify.sanitize(savedHtml, { FORBID_TAGS })
        : undefined;
    const restoredText = legacyHtml ? undefined : plainText;
    if (!restoredText && !restoredHtml && type !== 'internal/reconnected') {
      continue;
    }
    batch.push({
      type: typeof type === 'string' ? type : undefined,
      text: restoredText,
      html: restoredHtml,
      times: Number.isSafeInteger(times) && times > 0 ? times : undefined,
      createdAt: Number.isFinite(createdAt) ? createdAt : 0,
    });
  }

  // A snapshot can pass structural checks but lose its last readable item
  // during sanitization. Only an intentionally empty history can win that way.
  if (
    batch.every((message) => message.type === 'internal/reconnected') &&
    !messages.every((message) => message?.type === 'internal/reconnected')
  ) {
    return undefined;
  }
  return batch;
};

const loadChatFromStorage = async (
  store: Store,
  onTabReadError: (error: unknown) => void,
) => {
  // Start the per-read deadline after selecting the storage backend.
  await storage.getImpl();
  const [state, { key, history, protectedKey, fallback }] = await Promise.all([
    readChatStorage('chat-state').catch((error) => {
      console.warn('Could not restore chat tab settings.', error);
      onTabReadError(error);
      return undefined;
    }),
    selectChatHistory(),
  ]);
  const restore = (snapshot: ChatHistory, sourceKey: string) =>
    restoreChatMessages(
      snapshot,
      snapshot.revision === 0 &&
        sourceKey === CHAT_HISTORY_KEY &&
        state?.version === 4,
    );
  let restoredKey = key;
  let batch = history ? restore(history, key) : undefined;
  if (!batch && fallback) {
    const fallbackKey = otherHistoryKey(key);
    batch = restore(fallback, fallbackKey);
    if (batch) {
      restoredKey = fallbackKey;
    }
  }
  if (batch) {
    batch.push(
      createMessage({
        type: 'internal/reconnected',
      }),
    );
    chatRenderer.processBatch(batch, {
      prepend: true,
    });
  }
  // A valid JSON value can still contain broken tab settings.
  const pages = state?.pages;
  const pageById = state?.pageById;
  const validSettings =
    Array.isArray(pages) &&
    typeof state.currentPageId === 'string' &&
    pages.includes(state.currentPageId) &&
    pageById &&
    typeof pageById === 'object' &&
    !Array.isArray(pageById) &&
    pages.every(
      (id) => typeof id === 'string' && Object.hasOwn(pageById, id),
    ) &&
    Object.entries(pageById).every(
      ([id, page]) =>
        page &&
        typeof page === 'object' &&
        'id' in page &&
        page.id === id &&
        'name' in page &&
        typeof page.name === 'string' &&
        'acceptedTypes' in page &&
        page.acceptedTypes &&
        typeof page.acceptedTypes === 'object' &&
        !Array.isArray(page.acceptedTypes),
    );
  store.dispatch(loadChat(validSettings ? state : undefined));
  const otherKey = otherHistoryKey(restoredKey);
  return {
    nextKey: otherKey === protectedKey ? restoredKey : otherKey,
    revision: history?.revision ?? 0,
    protectedKey,
  };
};

export const chatMiddleware = (store: Store) => {
  let initialized = false;
  let loaded = false;
  let checkpoint: Awaited<ReturnType<typeof loadChatFromStorage>> | undefined;
  let saveTabSettings = true;
  let savePending = false;
  let saving = false;
  let messageChanges = 0;
  let savedChanges = 0;
  let clearPending = false;
  let savingTabState = false;
  let savedTabState: ReturnType<typeof selectChat> | undefined;

  const saveChatTabs = async () => {
    if (!saveTabSettings || savingTabState) {
      return;
    }
    const tabState = selectChat(store.getState());
    if (savedTabState === tabState) {
      return;
    }
    savingTabState = true;
    try {
      await storage.set('chat-state', tabState);
      savedTabState = tabState;
    } catch (error) {
      console.warn('Could not save chat tab settings.', error);
    } finally {
      savingTabState = false;
    }
  };

  let resumeSave: (() => void) | undefined;
  const saveChat = async (periodic = false) => {
    if (periodic && saving) return;
    if (!loaded || !chatRenderer.isReady() || saving) {
      savePending = true;
      // Let a disconnect, restart or clear interrupt a paused autosave.
      if (!periodic) resumeSave?.();
      return;
    }
    if (!checkpoint) {
      return;
    }
    savePending = false;
    // Tabs have their own key. A stalled settings write must not block history.
    void saveChatTabs();
    if (savedChanges === messageChanges && !clearPending) {
      return;
    }
    saving = true;
    const savingChanges = messageChanges;
    const cleared = clearPending;
    clearPending = false;
    try {
      const source = chatRenderer.messages.slice(-MAX_CHAT_MESSAGES);
      const messages: ChatHistory['messages'] = [];
      let started = performance.now();
      for (let i = 0; i < source.length; i++) {
        messages.push(serializeMessage(source[i]));
        if (
          periodic &&
          i + 1 < source.length &&
          (i + 1) % 32 === 0 &&
          performance.now() - started >= CHAT_SAVE_SLICE_MS
        ) {
          await new Promise<void>((resolve) => {
            // Yield a task without chaining timers in minimized windows.
            const { port1, port2 } = new MessageChannel();
            resumeSave = () => {
              port1.close();
              port2.close();
              resolve();
            };
            port1.onmessage = resumeSave;
            port2.postMessage(null);
          });
          resumeSave = undefined;
          // Restart with current messages if a checkpoint superseded this batch.
          if (savePending) {
            clearPending ||= cleared;
            return;
          }
          started = performance.now();
        }
      }
      const snapshot: ChatHistory = {
        revision: checkpoint.revision + 1,
        savedAt: Date.now(),
        messages,
      };
      const writtenKey = checkpoint.nextKey;
      const otherKey = otherHistoryKey(writtenKey);
      await writeChatHistory(writtenKey, snapshot);
      checkpoint = {
        ...checkpoint,
        nextKey: otherKey === checkpoint.protectedKey ? writtenKey : otherKey,
        revision: snapshot.revision,
      };
      // A successful Clear must also replace the snapshot used for fallback.
      if (cleared) {
        await writeChatHistory(otherKey, snapshot);
        checkpoint.protectedKey = undefined;
        checkpoint.nextKey = otherKey;
      }
      savedChanges = savingChanges;
    } catch (error) {
      clearPending ||= cleared;
      console.warn('Could not save chat history.', error);
    } finally {
      saving = false;
      if (savePending) {
        void saveChat();
      }
    }
  };
  const flushPendingSave = () => {
    if (savePending) {
      saveChat();
    }
  };
  chatRenderer.events.on('mounted', flushPendingSave);
  const sequences = new SequenceTracker();
  chatRenderer.events.on('batchProcessed', (countByType) => {
    // Use this flag to workaround unread messages caused by
    // loading them from storage. Side effect of that, is that
    // message count can not be trusted, only unread count.
    if (loaded) {
      store.dispatch(updateMessageCount(countByType));
    }
  });
  chatRenderer.events.on('scrollTrackingChanged', (scrollTracking) => {
    store.dispatch(changeScrollTracking(scrollTracking));
  });
  return (next) => (action) => {
    const { type, payload } = action;
    const settings = selectSettings(store.getState());
    // Load the chat once settings are loaded
    if (!initialized && settings.initialized) {
      initialized = true;
      setInterval(() => saveChat(true), MESSAGE_SAVE_INTERVAL);
      loadChatFromStorage(store, (error) => {
        // Repair corrupt JSON on save. Preserve settings after other read errors.
        saveTabSettings = error instanceof SyntaxError;
      })
        .then((restoredCheckpoint) => {
          checkpoint = restoredCheckpoint;
          savePending ||= messageChanges > 0;
          flushPendingSave();
        })
        .catch((error) => {
          // Keep chat usable if no safe destination for new history was found.
          console.warn('Could not restore chat history.', error);
          if (!loaded) {
            store.dispatch(loadChat());
          }
        });
    }
    if (type === 'chat/message') {
      let payload_obj;
      try {
        payload_obj = JSON.parse(payload);
      } catch (err) {
        return;
      }

      const { show, request } = sequences.receive(payload_obj.sequence);
      for (const missing of request) {
        Byond.sendMessage('chat/resend', missing);
      }
      if (show) {
        chatRenderer.processBatch([payload_obj.content]);
        if (++messageChanges === 1 && checkpoint) {
          void saveChat();
        }
      }
      return;
    }
    if (type === loadChat.type) {
      next(action);
      const page = selectCurrentChatPage(store.getState());
      chatRenderer.changePage(page);
      chatRenderer.onStateLoaded();
      loaded = true;
      return;
    }
    if (
      type === changeChatPage.type ||
      type === addChatPage.type ||
      type === removeChatPage.type ||
      type === toggleAcceptedType.type ||
      type === moveChatPageLeft.type ||
      type === moveChatPageRight.type
    ) {
      next(action);
      const page = selectCurrentChatPage(store.getState());
      chatRenderer.changePage(page);
      return;
    }
    if (type === rebuildChat.type) {
      chatRenderer.rebuildChat();
      return next(action);
    }

    if (
      type === updateSettings.type ||
      type === loadSettings.type ||
      type === addHighlightSetting.type ||
      type === removeHighlightSetting.type ||
      type === updateHighlightSetting.type ||
      type === importSettings.type
    ) {
      next(action);
      const nextSettings = selectSettings(store.getState());
      chatRenderer.setHighlight(
        nextSettings.highlightSettings,
        nextSettings.highlightSettingById,
      );

      return;
    }
    if (
      type === connectionLost.type ||
      type === 'chat/checkpoint' ||
      type === 'roundrestart'
    ) {
      saveChat();
      return next(action);
    }
    if (type === saveChatToDisk.type) {
      if (loaded && chatRenderer.isReady()) {
        chatRenderer.saveToDisk();
      }
      return;
    }
    if (type === clearChat.type) {
      if (loaded && chatRenderer.isReady()) {
        chatRenderer.clearChat();
        messageChanges++;
        clearPending = true;
        void saveChat();
      }
      return;
    }
    return next(action);
  };
};
