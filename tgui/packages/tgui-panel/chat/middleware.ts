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

const saveChatToStorage = async (store: Store, saveTabSettings: boolean) => {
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
    storage.set('chat-messages', messages),
  ]);
};

const loadChatFromStorage = async (
  store: Store,
  onTabReadError: (error: unknown) => void,
) => {
  const [state, messages] = await Promise.all([
    storage.get('chat-state').catch((error) => {
      console.warn('Could not restore chat tab settings.', error);
      onTabReadError(error);
      return undefined;
    }),
    storage.get('chat-messages'),
  ]);
  // Discard incompatible versions
  if (typeof state?.version === 'number' && state.version <= 4) {
    store.dispatch(loadChat());
    return;
  }
  if (messages) {
    for (const message of messages) {
      if (message.html) {
        message.html = DOMPurify.sanitize(message.html, {
          FORBID_TAGS,
        });
      }
    }
    const batch = [
      ...messages,
      createMessage({
        type: 'internal/reconnected',
      }),
    ];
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
    pages.every((id) => typeof id === 'string' && Object.hasOwn(pageById, id)) &&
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
};

export const chatMiddleware = (store: Store) => {
  let initialized = false;
  let loaded = false;
  let restoreFailed = false;
  let saveTabSettings = true;
  let savePending = false;
  const saveChat = () => {
    if (restoreFailed) {
      return;
    }
    if (!loaded || !chatRenderer.isReady()) {
      savePending = true;
      return;
    }
    savePending = false;
    saveChatToStorage(store, saveTabSettings).catch((error) => {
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
      }).catch((error) => {
        // Keep chat usable without replacing data we could not read.
        restoreFailed = true;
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
      flushPendingSave();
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
