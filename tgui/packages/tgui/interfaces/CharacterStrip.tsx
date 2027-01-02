import { Box, Button, LabeledList, Section } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type StripRow = {
  slot: number;
  hand: number;
  label: string;
  item?: string;
  obscured: BooleanLike;
};

type Data = {
  target: string;
  groups: { name: string; rows: StripRow[] }[];
  loot: { id: string; label: string }[];
  clothing?: {
    id: string;
    label: string;
    status: 'Nothing' | 'Locked' | 'Remove';
  }[];
};

export const CharacterStrip = () => {
  const { act, data } = useBackend<Data>();

  return (
    <Window width={355} height={650} title={data.target}>
      <Window.Content scrollable>
        {!!data.loot.length && (
          <Section title="Loot">
            {data.loot.map((entry) => (
              <Button
                key={entry.id}
                onClick={() => act('loot', { filter: entry.id })}
              >
                {entry.label}
              </Button>
            ))}
          </Section>
        )}
        {data.groups.map((group) => (
          <Section key={group.name} title={group.name}>
            <LabeledList>
              {group.rows.map((row) => (
                <LabeledList.Item
                  key={row.slot + ':' + row.hand}
                  label={row.label}
                >
                  {row.obscured ? (
                    <Box color="label">Obscured</Box>
                  ) : (
                    <Button
                      icon={row.item ? 'minus' : 'plus'}
                      onClick={() =>
                        act('slot', { slot: row.slot, hand: row.hand })
                      }
                    >
                      {row.item ? decodeHtmlEntities(row.item) : 'Empty'}
                    </Button>
                  )}
                </LabeledList.Item>
              ))}
            </LabeledList>
          </Section>
        ))}
        {!!data.clothing?.length && (
          <Section title="Other clothing">
            <LabeledList>
              {data.clothing.map((entry) => (
                <LabeledList.Item key={entry.id} label={entry.label}>
                  <Button
                    disabled={entry.status === 'Nothing'}
                    onClick={() => act(entry.id)}
                  >
                    {entry.status}
                  </Button>
                </LabeledList.Item>
              ))}
            </LabeledList>
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
