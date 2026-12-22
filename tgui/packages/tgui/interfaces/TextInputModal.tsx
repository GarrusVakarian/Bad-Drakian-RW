import { useRef, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, Section, Stack, TextArea } from 'tgui-core/components';
import { isEscape, KEY } from 'tgui-core/keys';
import type { BooleanLike } from 'tgui-core/react';

import { InputButtons } from './common/InputButtons';
import { Loader } from './common/Loader';

type TextInputData = {
  count_unicode_characters?: BooleanLike;
  roleplay_tags?: string[];
  selected_tags?: number;
  large_buttons: boolean;
  max_length: number;
  message: string;
  multiline: boolean;
  placeholder: string;
  timeout: number;
  title: string;
  spellcheck: BooleanLike;
  bigmodal?: boolean;
  disable_paste?: boolean; // right now just used by chastity code to force players to type out a message with ctrl+c ctrl+v, other use cases may exist. Options are nice :).
  preview_leadin?: string | null; // Optional prefix shown as a live preview ahead of the typed text.
};

export const sanitizeMultiline = (toSanitize: string) => {
  return toSanitize.replace(/(\n|\r\n){3,}/, '\n\n');
};

export const removeAllSkiplines = (toSanitize: string) => {
  return toSanitize.replace(/[\r\n]+/, '');
};

const pauseEvent = (event) => {
  if (event.stopPropagation) {
    event.stopPropagation();
  }
  if (event.preventDefault) {
    event.preventDefault();
  }
  event.cancelBubble = true;
  event.returnValue = false;
  return false;
};

export const TextInputModal = (props) => {
  const { act, data } = useBackend<TextInputData>();
  const {
    count_unicode_characters,
    large_buttons,
    max_length,
    message = '',
    multiline,
    placeholder = '',
    timeout,
    title,
    spellcheck,
    bigmodal,
    disable_paste,
    preview_leadin,
  } = data;

  // Only initialize input from placeholder on first mount
  const [tags, setTags] = useState(data.selected_tags ?? 0);
  const initialInput = useRef(placeholder || '');
  const [input, setInput] = useState(initialInput.current);
  const inputLength = count_unicode_characters
    ? Array.from(input).length
    : input.length;
  const overLimit =
    !!count_unicode_characters && !!max_length && inputLength > max_length;

  const onType = (value: string) => {
    if (value === input) {
      return;
    }
    const sanitizedInput = multiline
      ? sanitizeMultiline(value)
      : removeAllSkiplines(value);
    setInput(sanitizedInput);
  };

  const visualMultiline = multiline || input.length >= 30;
  // Dynamically expands the window to accommodate longer prompt messages.
  const dynamicHeight = message.length > 30 ? (message.length / 40) * 18 : 18;

  // Explicitly multiline inputs (flavor text, OOC notes, ERP prefs, etc.) get a large canvas
  // so they're comfortable to read and edit. visualMultiline (input overflow) gets a modest bump.
  // bigmodal hard-overrides both for the largest inputs.
  let windowHeight =
    145 +
    dynamicHeight +
    (multiline ? 225 : visualMultiline ? 80 : 0) +
    (message.length && large_buttons ? 5 : 0);
  if (preview_leadin) windowHeight += 30;
  if (bigmodal) windowHeight = 500;
  const windowWidth = bigmodal ? 530 : multiline ? 425 : 325;

  function submit() {
    act(
      'submit',
      data.roleplay_tags ? { entry: input, tags } : { entry: input },
    );
  }

  function handleKeyDown(event: React.KeyboardEvent<HTMLDivElement>) {
    if (
      event.key === KEY.Enter &&
      (!visualMultiline || !event.shiftKey) &&
      !overLimit
    ) {
      submit();
    }
    if (isEscape(event.key)) {
      act('cancel');
    }
  }
  // gate for chastity hardmode prayer to prevent cheaters from copy pasting
  const handleBlockedInput = (event) => {
    if (!disable_paste) {
      return;
    }
    pauseEvent(event);
  };

  return (
    <Window title={title} width={windowWidth} height={windowHeight}>
      {timeout && <Loader value={timeout} />}
      <Window.Content onKeyDown={handleKeyDown}>
        <Section fill>
          <Stack fill vertical>
            <Stack.Item>
              <Box color="label">{message}</Box>
            </Stack.Item>
            {data.roleplay_tags && (
              <Stack.Item>
                <RoleplayTags
                  labels={data.roleplay_tags}
                  mask={tags}
                  onChange={setTags}
                />
              </Stack.Item>
            )}
            <Stack.Item grow>
              {/* height:100% propagates the Stack.Item's grown height down to the TextArea */}
              <div
                style={{ height: '100%' }}
                onDrop={handleBlockedInput}
                onPaste={handleBlockedInput}
              >
                <TextArea
                  autoFocus
                  autoSelect
                  fluid
                  userMarkup={{ u: '_', i: '|', b: '+' }}
                  height={multiline || input.length >= 30 ? '100%' : '1.8rem'}
                  maxLength={
                    count_unicode_characters && max_length
                      ? max_length * 2
                      : max_length
                  }
                  onEscape={() => act('cancel')}
                  onChange={onType}
                  placeholder="Type something..."
                  value={input}
                />
              </div>
            </Stack.Item>
            {!!preview_leadin && (
              <Stack.Item>
                <Box color="label" italic>
                  {preview_leadin} {input.trim() || '...'}
                </Box>
              </Stack.Item>
            )}
            <Stack.Item>
              <InputButtons
                disabled={overLimit}
                on_submit={submit}
                submitLabel={data.roleplay_tags ? 'Save' : undefined}
                cancelLabel={data.roleplay_tags ? 'Cancel' : undefined}
                input={input}
                message={
                  count_unicode_characters && max_length
                    ? `${inputLength}/${max_length}`
                    : `${inputLength}`
                }
              />
            </Stack.Item>
          </Stack>
        </Section>
      </Window.Content>
    </Window>
  );
};

function RoleplayTags({
  labels,
  mask,
  onChange,
}: {
  labels: string[];
  mask: number;
  onChange: (mask: number) => void;
}) {
  const [open, setOpen] = useState(false);
  const selected = labels.filter((_, i) => mask & (1 << i));
  return (
    <div
      style={{ position: 'relative', zIndex: 2 }}
      onBlur={(event) => {
        if (!event.currentTarget.contains(event.relatedTarget)) {
          setOpen(false);
        }
      }}
      onKeyDown={(event) => {
        if (isEscape(event.key) && open) {
          event.stopPropagation();
          setOpen(false);
        } else if (event.key === KEY.Enter) {
          event.stopPropagation();
        }
      }}
    >
      <button
        type="button"
        aria-expanded={open}
        className="Button Button--fluid"
        style={{
          width: '100%',
          background: '#401714',
          border: '1px solid #75554e',
          color: '#efddcb',
          padding: '4px 6px',
          textAlign: 'left',
          height: 'auto',
          whiteSpace: 'normal',
        }}
        onClick={() => setOpen(!open)}
      >
        <span style={{ float: 'right' }}>{open ? '▲' : '▼'}</span>
        Tags: {selected.join(', ') || 'Select tags...'}
      </button>
      {open && (
        <div
          style={{
            position: 'absolute',
            top: '100%',
            left: 0,
            right: 0,
            background: '#211817',
            border: '1px solid #75554e',
            maxHeight: '50vh',
            overflowY: 'auto',
          }}
        >
          {labels.map((label, i) => {
            const checked = !!(mask & (1 << i));
            return (
              <button
                key={label}
                type="button"
                role="checkbox"
                aria-checked={checked}
                onClick={() => onChange(mask ^ (1 << i))}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  width: '100%',
                  height: '24px',
                  padding: '0 10px',
                  border: 0,
                  background: 'transparent',
                  color: '#efddcb',
                  font: 'inherit',
                  cursor: 'pointer',
                }}
              >
                <span
                  aria-hidden="true"
                  style={{
                    width: '13px',
                    height: '13px',
                    marginRight: '6px',
                    borderRadius: '2px',
                    background: checked ? '#0674df' : '#fff',
                    color: '#fff',
                    font: 'bold 12px/13px Arial',
                    textAlign: 'center',
                  }}
                >
                  {checked && '✓'}
                </span>
                {label}
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}
