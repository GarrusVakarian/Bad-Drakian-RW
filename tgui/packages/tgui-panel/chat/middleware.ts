/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import type { Store } from 'common/redux';
import { storage } from 'common/storage';
import DOMPurify from 'dompurify';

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

// List of blacklisted tags
const FORBID_TAGS = ['a', 'iframe', 'link', 'video'];

const CHAT_HISTORY_KEY = 'chat-messages';
const CHAT_RECOVERY_KEY = 'chat-messages-recovery';
const CHAT_HISTORY_RETRY_DELAY = 500;

const readChatHistory = async (key: string) => {
  const messages = await storage.get(key);
  if (messages != null && !Array.isArray(messages)) {
    throw new TypeError('Saved chat history is not an array.');
  }
  return messages;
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

const selectChatHistory = async () => {
  // Once a recovery log exists, it contains the newest history. Leave the
  // previous log intact and continue using the recovery log across reconnects.
  const recovery = await readChatHistoryWithRetry(CHAT_RECOVERY_KEY);
  if (recovery != null) {
    return { key: CHAT_RECOVERY_KEY, messages: recovery };
  }

  try {
    const messages = await readChatHistoryWithRetry(CHAT_HISTORY_KEY);
    return { key: CHAT_HISTORY_KEY, messages };
  } catch (error) {
    console.warn('Saving new chat to a recovery log.', error);
    return { key: CHAT_RECOVERY_KEY, messages: undefined };
  }
};

const saveChatToStorage = async (
  store: Store,
  historyKey: string,
  saveTabSettings: boolean,
) => {
  const fromIndex = Math.max(
    0,
    chatRenderer.messages.length - MAX_CHAT_MESSAGES,
  );
  const messages = chatRenderer.messages
    .slice(fromIndex)
    .map((message) => serializeMessage(message));
  await Promise.all([
    ...(saveTabSettings
      ? [storage.set('chat-state', selectChat(store.getState()))]
      : []),
    storage.set(historyKey, messages),
  ]);
};

const loadChatFromStorage = async (
  store: Store,
  onTabReadError: (error: unknown) => void,
) => {
  const [state, { key, messages }] = await Promise.all([
    storage.get('chat-state').catch((error) => {
      console.warn('Could not restore chat tab settings.', error);
      onTabReadError(error);
      return undefined;
    }),
    selectChatHistory(),
  ]);
  if (messages != null) {
    const batch = [];
    const version4 = key === CHAT_HISTORY_KEY && state?.version === 4;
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
  return key;
};

export const chatMiddleware = (store: Store) => {
  let initialized = false;
  let loaded = false;
  let historyKey: string | undefined;
  let saveTabSettings = true;
  let savePending = false;
  const saveChat = () => {
    if (!loaded || !chatRenderer.isReady()) {
      savePending = true;
      return;
    }
    if (!historyKey) {
      return;
    }
    savePending = false;
    saveChatToStorage(store, historyKey, saveTabSettings).catch((error) => {
      console.warn('Could not save chat history.', error);
    });
  };
  const flushPendingSave = () => {
    if (savePending) {
      saveChat();
    }
  };
  chatRenderer.events.on('mounted', flushPendingSave);
  const sequences: number[] = [];
  const sequences_requested: number[] = [];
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
      setInterval(saveChat, MESSAGE_SAVE_INTERVAL);
      loadChatFromStorage(store, (error) => {
        // Repair corrupt JSON on save. Preserve settings after other read errors.
        saveTabSettings = error instanceof SyntaxError;
      })
        .then((key) => {
          historyKey = key;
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

      const sequence: number = payload_obj.sequence;
      if (sequences.includes(sequence)) {
        return;
      }

      const sequence_count = sequences.length;
      seq_check: if (sequence_count > 0) {
        if (sequences_requested.includes(sequence)) {
          sequences_requested.splice(sequences_requested.indexOf(sequence), 1);
          // if we are receiving a message we requested, we can stop reliability checks
          break seq_check;
        }

        // cannot do reliability if we don't have any messages
        const expected_sequence = sequences[sequence_count - 1] + 1;
        if (sequence !== expected_sequence) {
          for (
            let requesting = expected_sequence;
            requesting < sequence;
            requesting++
          ) {
            sequences_requested.push(requesting);
            Byond.sendMessage('chat/resend', requesting);
          }
        }
      }

      chatRenderer.processBatch([payload_obj.content]);
      sequences.push(sequence);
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
    if (type === 'chat/checkpoint' || type === 'roundrestart') {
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
      chatRenderer.clearChat();
      return;
    }
    return next(action);
  };
};
