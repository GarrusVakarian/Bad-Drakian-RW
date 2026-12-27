// Adapted from Azure-Peak/Azure-Peak at b909200befe0745fc7194bc9f5704ace780d54f1 (AGPL-3.0).
import { memo } from 'react';
import { Box, Button, Section } from 'tgui-core/components';

import { useBackend } from '../backend';
import type { RecipeBookData } from './RecipeBook';

const RecipeLinks = () => {
  const { data, act } = useBackend<RecipeBookData>();
  return (
    <>
      {[
        { name: 'Ingredient recipes', entries: data.made_by },
        { name: 'Used in', entries: data.used_by },
      ].map(({ name, entries }) =>
        entries?.length ? (
          <Box key={name} mt={1}>
            <Box bold mb={0.5}>
              {name}
            </Box>
            {entries.map((entry) => (
              <Button
                key={entry.path}
                onClick={() => act('related_recipe', { path: entry.path })}
              >
                {entry.name}
              </Button>
            ))}
          </Box>
        ) : null,
      )}
    </>
  );
};

const DETAIL_STYLES = `
      .recipe-detail .icon { margin-right: 8px; vertical-align: middle; }
      .recipe-detail h2, .recipe-detail h3 { border-bottom: 1px solid currentColor; padding-bottom: 4px; }
      .recipe-detail ul, .recipe-detail ol { padding-left: 20px; }
      .recipe-detail li { margin: 4px 0; }
`;

export const RecipeBookEntry = memo(({ html }: { html: string }) => (
  <Section fill scrollable>
    <style>{DETAIL_STYLES}</style>
    {html ? (
      <Box
        className="recipe-detail"
        style={{ textAlign: 'left', padding: '4px 8px 24px' }}
        dangerouslySetInnerHTML={{ __html: html }}
      />
    ) : (
      <Box color="label" textAlign="center" mt={4}>
        Select an entry from the list to view details.
      </Box>
    )}
    {!!html && <RecipeLinks />}
  </Section>
));
