import { useEffect, useRef, useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Input,
  Section,
  Stack,
  Table,
  Tooltip,
} from 'tgui-core/components';
import { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type ToggleEntry = {
  id: string;
  label: string;
  enabled: BooleanLike;
  desc: string;
  disabled?: BooleanLike;
  is_new?: BooleanLike;
  stat_loss_limit?: number | null;
  gnoll_drain_type?: string;
};

type SelectOption = {
  label: string;
  value: string;
};

type SelectEntry = {
  id: string;
  label: string;
  value: string;
  desc: string;
  options: SelectOption[];
};

type RunechatLimits = {
  characters: number;
  lines: number;
  maxCharacters: number;
  maxLines: number;
};

type ToggleCategory = {
  name: string;
  entries: ToggleEntry[];
  selects?: SelectEntry[];
  runechat?: RunechatLimits;
};

type Data = {
  categories: ToggleCategory[];
};

export const ToggleOptionsMenu = () => {
  const { act, data } = useBackend<Data>();
  const { categories = [] } = data;

  return (
    <Window width={560} height={840}>
      <Window.Content scrollable>
        <Stack vertical>
          <Stack.Item>
            <Section title="Guidance Notifications">
              <Button
                fluid
                icon="bell"
                onClick={() => act('guidance_notifications')}
              >
                Configure Guidance Notifications
              </Button>
            </Section>
          </Stack.Item>
          {categories.map((category) => (
            <Stack.Item key={category.name}>
              <ToggleCategorySection category={category} />
            </Stack.Item>
          ))}
        </Stack>
      </Window.Content>
    </Window>
  );
};

const ToggleCategorySection = ({ category }: { category: ToggleCategory }) => {
  return (
    <Section title={category.name}>
      <Table>
        {category.entries.map((entry) => (
          <ToggleEntryRow key={entry.id} entry={entry} />
        ))}
        {category.runechat && <RunechatLimitsRow limits={category.runechat} />}
        {(category.selects || []).map((entry) => (
          <SelectEntryRow key={entry.id} entry={entry} />
        ))}
      </Table>
    </Section>
  );
};

const RunechatLimitInput = ({
  field,
  maximum,
  value,
}: {
  field: 'characters' | 'lines';
  maximum: number;
  value: number;
}) => {
  const { act } = useBackend<Data>();
  const timer = useRef<number | undefined>(undefined);
  const [reset, setReset] = useState(0);

  useEffect(() => () => window.clearTimeout(timer.current), []);

  const valid = (text: string) =>
    /^[1-9]\d*$/.test(text) && Number(text) <= maximum;

  const save = (text: string) => {
    window.clearTimeout(timer.current);
    timer.current = undefined;
    act('set_runechat_limits', { [field]: Number(text) });
  };

  return (
    <Input
      key={reset}
      width={field === 'characters' ? 4 : 3}
      value={String(value)}
      onChange={(text) => {
        window.clearTimeout(timer.current);
        timer.current = valid(text)
          ? window.setTimeout(() => save(text), 500)
          : undefined;
      }}
      onBlur={(text) => {
        if (!valid(text)) {
          setReset((previous) => previous + 1);
        } else if (timer.current !== undefined) {
          save(text);
        }
      }}
    />
  );
};

const RunechatLimitsRow = ({ limits }: { limits: RunechatLimits }) => {
  return (
    <Table.Row className="candystripe">
      <Table.Cell>
        <Stack align="center">
          <Stack.Item grow>
            <Tooltip
              content="Limits the text above characters. Full messages stay in chat."
              position="bottom"
            >
              <Box bold>Runechat</Box>
            </Tooltip>
          </Stack.Item>
          <Stack.Item>Characters (1–{limits.maxCharacters})</Stack.Item>
          <Stack.Item>
            <RunechatLimitInput
              field="characters"
              maximum={limits.maxCharacters}
              value={limits.characters}
            />
          </Stack.Item>
          <Stack.Item>Lines (1–{limits.maxLines})</Stack.Item>
          <Stack.Item>
            <RunechatLimitInput
              field="lines"
              maximum={limits.maxLines}
              value={limits.lines}
            />
          </Stack.Item>
        </Stack>
      </Table.Cell>
    </Table.Row>
  );
};

const ToggleEntryRow = ({ entry }: { entry: ToggleEntry }) => {
  const { act } = useBackend<Data>();

  return (
    <>
      <Table.Row className="candystripe">
        <Table.Cell>
          <Tooltip content={entry.desc} position="bottom">
            <Button.Checkbox
              checked={entry.enabled}
              disabled={!!entry.disabled}
              fluid
              onClick={() => act('toggle', { id: entry.id })}
            >
              {entry.is_new ? (
                <Box as="span" color="yellow" bold>
                  {entry.label}
                  <Box
                    as="small"
                    ml={1}
                    px={0.5}
                    style={{ border: '1px solid currentColor' }}
                  >
                    NEW
                  </Box>
                </Box>
              ) : (
                entry.label
              )}
            </Button.Checkbox>
          </Tooltip>
        </Table.Cell>
      </Table.Row>
      {!!entry.enabled && typeof entry.stat_loss_limit === 'number' && (
        <DrainOptionsRow
          key={entry.stat_loss_limit}
          value={entry.stat_loss_limit}
          gnollDrain={entry.gnoll_drain_type ?? 'Energy drain'}
        />
      )}
    </>
  );
};

const gnollDrainOptions = ['Energy drain', 'Stat drain'];

const DrainOptionsRow = ({
  value,
  gnollDrain,
}: {
  value: number;
  gnollDrain: string;
}) => {
  const { act } = useBackend<Data>();
  const [text, setText] = useState(String(value));
  const valid = /^(?:[1-9]|1[0-9])$/.test(text);
  const canSave = valid && Number(text) !== value;
  const save = () => {
    if (canSave) {
      act('set_stat_drain_max_loss', { value: Number(text) });
    }
  };

  return (
    <Table.Row className="candystripe">
      <Table.Cell>
        <Stack align="center" ml={2}>
          <Stack.Item>
            <Tooltip content="1–19 points per affected stat." position="bottom">
              <span>Max stat loss:</span>
            </Tooltip>
          </Stack.Item>
          <Stack.Item>
            <Input width={4} value={text} onChange={setText} onEnter={save} />
          </Stack.Item>
          <Stack.Item>
            <Button disabled={!canSave} onClick={save}>
              Save
            </Button>
          </Stack.Item>
          <Stack.Item ml="auto">
            <Tooltip
              content="Applies the next time you become a Gnoll, Dragon, or Werewolf."
              position="bottom"
            >
              <span>Villain drain:</span>
            </Tooltip>
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="110px"
              options={gnollDrainOptions}
              selected={gnollDrain}
              onSelected={(value) => act('set_gnoll_drain_type', { value })}
            />
          </Stack.Item>
        </Stack>
      </Table.Cell>
    </Table.Row>
  );
};

const SelectEntryRow = ({ entry }: { entry: SelectEntry }) => {
  const { act } = useBackend<Data>();
  const options = Array.isArray(entry.options) ? entry.options : [];

  return (
    <Table.Row className="candystripe">
      <Table.Cell>
        <Tooltip content={entry.desc} position="bottom">
          <Stack align="center">
            <Stack.Item grow>{entry.label}</Stack.Item>
            {options.map((option) => (
              <Stack.Item key={option.value}>
                <Button
                  selected={entry.value === option.value}
                  onClick={() =>
                    act('select', { id: entry.id, value: option.value })
                  }
                >
                  {option.label}
                </Button>
              </Stack.Item>
            ))}
          </Stack>
        </Tooltip>
      </Table.Cell>
    </Table.Row>
  );
};
