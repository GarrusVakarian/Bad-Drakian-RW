import './style.scss';

import {
  readGameBounds,
  readWindowBounds,
  startEmbeddedDrag,
} from '../tgui/embeddedDrag';
import { embeddedPanelLayout } from '../tgui/windowWorkArea';
import { type Edit, SpeechDrafts } from './drafts';

// Keep the textarea mounted, including while the browser is hidden. The local
// hotkey can focus it before the server supplies the channel and request id.
const label = document.createElement('label');
label.id = 'speech-channel';
label.htmlFor = 'speech-input';
label.title = 'Drag to move';
const input = document.createElement('textarea');
input.id = 'speech-input';
input.rows = 1;
input.spellcheck = false;
input.placeholder = 'Type a message…';
const count = document.createElement('span');
const closeButton = document.createElement('button');
closeButton.type = 'button';
closeButton.title = 'Cancel (Esc)';
closeButton.textContent = '×';
document.body.append(label, input, count, closeButton);

type OpenRequest = {
  id: number;
  channel: string;
  trackFocus: boolean;
  second: boolean;
  limit: number;
  returnFocus: string;
};

let active: OpenRequest | undefined;
let pending: 'entry' | 'cancel' | undefined;
const drafts = new SpeechDrafts();
let deletions: Edit['deletions'] = [];
const draftKey = (channel: string, second: boolean) =>
  channel + (second ? ' II' : '');
let height = 0;
let placement = 0;

label.addEventListener('pointerdown', (event) => {
  placement++;
  startEmbeddedDrag(event, 'fixed-size');
  input.focus();
});

async function fitEditor(version: number) {
  const [panel, game] = await Promise.all([
    readWindowBounds(Byond.windowId, 'size'),
    readGameBounds(),
  ]);
  if (!panel || !game || version !== placement) return;
  const { dock } = embeddedPanelLayout(
    { pos: panel.pos, size: [500, height] },
    game,
  );
  if (dock.pos !== panel.pos.join(',')) {
    Byond.winset(Byond.windowId, { ...dock, anchor2: dock.anchor1 });
  }
}

const observer = new ResizeObserver(([entry]) => {
  // Dream Seeker sizes browser controls in device pixels, not CSS pixels.
  const desired = Math.ceil(
    entry.borderBoxSize[0].blockSize * window.devicePixelRatio,
  );
  if (desired <= 0 || desired === height) return;
  const growing = desired > height;
  height = desired;
  placement++;
  Byond.winset(Byond.windowId, { size: '500x' + height });
  if (growing && (active || drafts.channel)) fitEditor(placement);
});
let initialized = false;

const autoSize = CSS.supports('field-sizing', 'content');
let scheduled = false;

function resize() {
  if (!autoSize && !scheduled) {
    scheduled = true;
    requestAnimationFrame(() => {
      scheduled = false;
      const scroll = input.scrollTop;
      input.style.height = '22px';
      input.style.height = Math.min(176, input.scrollHeight) + 'px';
      input.scrollTop = scroll;
    });
  }
  const remaining = input.maxLength - input.value.length;
  const text = remaining < 150 ? String(remaining) : '';
  if (count.textContent !== text) count.textContent = text;
}

function selectDraft(channel: string, second = false) {
  const key = draftKey(channel, second);
  if (key === drafts.channel) return;
  const draft = drafts.select(
    key,
    {
      text: input.value,
      start: input.selectionStart,
      end: input.selectionEnd,
    },
    deletions,
    input.maxLength,
  );
  deletions = [];
  if (draft.text !== input.value) input.value = draft.text;
  input.setSelectionRange(draft.start, draft.end);
  const name = channel === 'Admin' ? 'ASay' : channel;
  label.textContent = name + (second ? ' II' : '');
  label.dataset.channel = name;
  resize();
}

// Dream Seeker can focus the map without a WebView blur event. Only sample
// locally while this editor owns an indicator.
let focusTimer: number | undefined;
let focusSequence = 0;
let retryAfter = 0;
let indicatorVisible = true;

function sampleFocus() {
  if (!active?.trackFocus) return;
  const now = performance.now();
  if (now < retryAfter) return;
  retryAfter = now + 1000;
  Byond.call('winget', {
    id: '',
    property: 'focus',
    callback: 'speechFocus[' + ++focusSequence + ']',
  });
}

function stopTrackingFocus() {
  window.clearInterval(focusTimer);
  focusTimer = undefined;
  focusSequence++;
  retryAfter = 0;
}

// BYOND invokes the callback by name. Resolve its sequence on arrival so a
// delayed reply can't affect a new draft, without retaining one callback per poll.
const speechFocus = new Proxy(
  {},
  {
    get(_target, sequence) {
      return ({ focus }: { focus: string }) => {
        if (sequence !== String(focusSequence) || !active?.trackFocus) return;
        retryAfter = 0;
        if (typeof focus !== 'string') return;
        const focused =
          document.hasFocus() &&
          (focus === Byond.windowId || focus.endsWith('.' + Byond.windowId));
        if (focused !== indicatorVisible) {
          indicatorVisible = focused;
          Byond.sendMessage('speech/focus', { id: active.id, focused });
        }
      };
    },
  },
);

function reset() {
  stopTrackingFocus();
  drafts.finish();
  deletions = [];
  active = undefined;
  pending = undefined;
  input.readOnly = false;
  input.value = '';
  label.textContent = '';
  resize();
}

function finish(action: 'entry' | 'cancel') {
  // A very fast Enter/Esc can beat the server's reply to the opening macro.
  if (!active) {
    if (!pending) {
      pending = action;
      input.readOnly = true;
    }
    return;
  }
  const entry = input.value;
  const { id, returnFocus } = active;
  reset();
  Byond.winset('tgui_say', { 'is-visible': false });
  Byond.winset(returnFocus, { focus: true });
  Byond.sendMessage(action, { id, entry: action === 'entry' ? entry : '' });
}

input.addEventListener('input', resize);
input.addEventListener('keydown', (event) => {
  if (event.isComposing) {
    return;
  }
  if (event.key === 'Escape' || (event.key === 'Enter' && !event.shiftKey)) {
    event.preventDefault();
    if (!event.repeat) {
      finish(event.key === 'Escape' ? 'cancel' : 'entry');
    }
  }
});
closeButton.onclick = () => finish('cancel');
window.addEventListener('focus', () => input.focus());

Object.assign(window, {
  speechFocus,
  speechHotkey(channel: string) {
    if (!['Say', 'Me', 'Admin', 'LOOC'].includes(channel)) return;
    if (drafts.channel === channel) {
      input.focus();
      return;
    }
    if (drafts.channel) {
      pending = undefined;
      input.readOnly = false;
    }
    stopTrackingFocus();
    active = undefined;
    drafts.request(channel);
    selectDraft(channel);
    input.focus();
  },
});

input.addEventListener('beforeinput', (event) => {
  if (drafts.channel || !event.inputType.startsWith('delete')) return;
  if (input.selectionStart !== input.selectionEnd) return;
  // The browser handles deletes inside the early text. At either end,
  // apply the deletion to the adjacent saved text once it arrives.
  const backward = event.inputType.endsWith('Backward');
  const boundary = backward ? 0 : input.value.length;
  if (input.selectionStart !== boundary) return;
  if (event.inputType.startsWith('deleteWord')) {
    deletions.push(backward ? 'wordBack' : 'wordForward');
  } else {
    deletions.push(backward ? 'back' : 'forward');
  }
});

function openEditor(request: OpenRequest) {
  if (!drafts.confirm(draftKey(request.channel, request.second))) return;
  input.maxLength = request.limit;
  selectDraft(request.channel, request.second);
  stopTrackingFocus();
  if (active?.id !== request.id) indicatorVisible = true;
  active = request;
  input.focus();
  resize();
  if (pending) {
    finish(pending);
  } else {
    Byond.sendMessage('opened', { id: request.id });
    if (request.trackFocus) {
      focusTimer = window.setInterval(sampleFocus, 250);
    }
  }
}

Byond.subscribe((type, payload) => {
  // Keep initial window resizing out of the page's ready handshake.
  if (!initialized && (type === 'dismiss' || type === 'open')) {
    initialized = true;
    observer.observe(document.body, { box: 'border-box' });
  }
  if (type === 'dismiss') {
    if (drafts.dismiss(payload?.closeAll)) reset();
  } else if (type === 'probe' && active) {
    Byond.sendMessage('opened', { id: active.id });
  } else if (type === 'open') {
    openEditor(payload as OpenRequest);
  }
});
input.maxLength = 2047;
input.focus();
