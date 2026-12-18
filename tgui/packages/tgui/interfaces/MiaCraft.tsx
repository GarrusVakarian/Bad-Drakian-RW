import {
  type CSSProperties,
  memo,
  useCallback,
  useEffect,
  useMemo,
  useState,
} from 'react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { CraftingBrowser, type CraftingEntry } from './common/CraftingBrowser';
import {
  FONT_BODY,
  FONT_SMALL,
  INK,
  INK_FAINT,
  INK_SOFT,
  inkButtonStyle,
  PARCHMENT_SHADOW,
  SEAL_AMBER,
  SEAL_GREEN,
  SERIF,
} from './common/parchment';

type Recipe = {
  name: string;
  path: string;
  aliases?: string;
  category: string;
};

type RecipeDetails = {
  req_text: string;
  tool_text: string;
  catalyst_text: string;
  craftingdifficulty: string;
  sellprice: number;
  has_item_quality: number;
};

export type PinScope = 'saved' | 'round';

type ActFn = (action: string, params?: Record<string, unknown>) => void;

type Data = {
  showonlycraftable: number;
  craftability?: Record<string, number>;
  catalog_version?: string;
  catalog_batches?: number;
  [batchKey: `catalog_${string}_${number}`]: Recipe[] | undefined;
  detail_version: number;
  [detailKey: `recipe_detail:${number}:${string}`]: RecipeDetails | undefined;
  pins?: Record<string, PinScope>;
  can_pin: number;
  can_save_pins: number;
};

const emptyCatalog: CraftingEntry[] = [];

// As in #892, a pooled TGUI page keeps its last complete catalog across reopen.
let cachedCatalog: { version: string; entries: CraftingEntry[] } | undefined;

function useCraftingCatalog(data: Data, act: ActFn) {
  const { catalog_version: version, catalog_batches: batchCount } = data;
  const entries = useMemo(() => {
    if (!version || batchCount === undefined) {
      return undefined;
    }
    if (cachedCatalog?.version === version) {
      return cachedCatalog.entries;
    }
    if (batchCount && !data[`catalog_${version}_${batchCount}`]) {
      return undefined;
    }
    const recipes: CraftingEntry[] = [];
    for (let index = 1; index <= batchCount; index++) {
      const batch = data[`catalog_${version}_${index}`];
      if (!batch) {
        return undefined;
      }
      for (const recipe of batch) {
        recipes.push({
          ...recipe,
          searchText: [
            recipe.name.toLowerCase(),
            recipe.aliases?.toLowerCase() || '',
          ],
        });
      }
    }
    return recipes.sort((a, b) => a.name.localeCompare(b.name));
  }, [data, version, batchCount]);

  useEffect(() => {
    if (!version || batchCount === undefined) {
      return;
    }
    if (entries) {
      cachedCatalog = { version, entries };
      return;
    }
    const request = () => act('load_catalog', { version });
    request();
    const retry = setInterval(request, 2000);
    return () => clearInterval(retry);
  }, [act, batchCount, entries, version]);

  return entries;
}

const labelStyle: CSSProperties = {
  flex: '0 0 130px',
  color: SEAL_AMBER,
  fontWeight: 500,
};

const detailRowStyle: CSSProperties = {
  display: 'flex',
  padding: '3px 0',
  fontSize: FONT_BODY,
  lineHeight: 1.4,
};

const RecipeDetail = (props: { label: string; children: React.ReactNode }) => (
  <div style={detailRowStyle}>
    <div style={labelStyle}>{props.label}</div>
    <div style={{ flex: 1, color: INK }}>{props.children}</div>
  </div>
);

const CRAFT_AMOUNTS: { label: string; params: Record<string, unknown> }[] = [
  { label: '1x', params: {} },
  { label: '2x', params: { amount: 2 } },
  { label: '3x', params: { amount: 3 } },
  { label: '5x', params: { amount: 5 } },
  { label: '∞', params: { auto: true } },
];

const CraftingRecipe = memo(
  (props: {
    recipe: Recipe;
    craftable: boolean;
    details?: RecipeDetails;
    pin?: PinScope;
    canPin: boolean;
    canSavePins: boolean;
    pinHelp: string;
    act: ActFn;
  }) => {
    const { recipe, craftable, details, pin, canPin, canSavePins, act } = props;
    const [open, setOpen] = useState(false);
    const pinLabel =
      pin === 'saved'
        ? 'Saved to this character. Click to unpin.'
        : pin === 'round'
          ? canSavePins
            ? 'Pinned for this round. Click to save to this character.'
            : 'Pinned for this round. Click to unpin.'
          : 'Pin for this round';

    useEffect(() => {
      if (open && !details) {
        act('recipe_details', { item: recipe.path });
      }
    }, [act, recipe.path, open, details]);

    const craft = (extra: Record<string, unknown>) =>
      act('craft', { item: recipe.path, ...extra });

    return (
      <div
        style={{
          borderBottom: `1px dashed ${PARCHMENT_SHADOW}`,
          opacity: craftable ? 1 : 0.55,
        }}
      >
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            padding: '5px 4px',
          }}
        >
          <button
            type="button"
            style={inkButtonStyle({
              color: craftable ? SEAL_GREEN : INK_FAINT,
            })}
            title="Craft one"
            aria-label={`Craft one ${recipe.name}`}
            onClick={() => craft({})}
          >
            &#128296;
          </button>
          {canPin && (
            <button
              type="button"
              style={inkButtonStyle({ color: pin ? SEAL_AMBER : INK_FAINT })}
              title={pin ? pinLabel : props.pinHelp}
              aria-label={pinLabel}
              onClick={() => act('cycle_pin', { item: recipe.path })}
            >
              {pin === 'saved' ? '📌' : pin === 'round' ? '★' : '☆'}
            </button>
          )}
          <button
            type="button"
            style={{
              flex: 1,
              textAlign: 'left',
              background: 'transparent',
              border: 'none',
              fontFamily: SERIF,
              fontSize: FONT_BODY,
              color: INK,
              cursor: 'pointer',
              padding: '2px 0',
            }}
            aria-expanded={open}
            onClick={() => setOpen(!open)}
          >
            <span style={{ color: INK_SOFT, marginRight: '6px' }}>
              {open ? '▼' : '▶'}
            </span>
            {recipe.name}
            {!craftable && (
              <span style={{ color: INK_FAINT, fontSize: FONT_SMALL }}>
                {' '}
                - missing materials
              </span>
            )}
          </button>
        </div>
        {open && !details && <div role="status">Loading recipe details…</div>}
        {open && details && (
          <div
            style={{
              padding: '2px 4px 8px 8px',
            }}
          >
            {recipe.aliases && (
              <RecipeDetail label="Also known as">
                {recipe.aliases}
              </RecipeDetail>
            )}
            <RecipeDetail label="Ingredients">{details.req_text}</RecipeDetail>
            <RecipeDetail label="Difficulty">
              {details.craftingdifficulty}
            </RecipeDetail>
            {details.tool_text && (
              <RecipeDetail label="Tool">{details.tool_text}</RecipeDetail>
            )}
            {details.catalyst_text && (
              <RecipeDetail label="Catalyst">
                {details.catalyst_text}
              </RecipeDetail>
            )}
            <RecipeDetail label="Sell price">
              {details.sellprice || '-'}
              {!!details.has_item_quality && !!details.sellprice && (
                <span style={{ color: INK_SOFT, marginLeft: '6px' }}>
                  (varies by quality)
                </span>
              )}
            </RecipeDetail>
            <div
              style={{
                display: 'flex',
                gap: '5px',
                marginTop: '6px',
                flexWrap: 'wrap',
              }}
            >
              {CRAFT_AMOUNTS.map((amt) => (
                <button
                  key={amt.label}
                  type="button"
                  style={inkButtonStyle()}
                  onClick={() => craft(amt.params)}
                >
                  {amt.label}
                </button>
              ))}
            </div>
          </div>
        )}
      </div>
    );
  },
);

export const MiaCraft = () => {
  const { act, data } = useBackend<Data>();
  const onlyCraftable = !!data.showonlycraftable;
  const entries = useCraftingCatalog(data, act);
  const pinHelp = data.can_save_pins
    ? 'Click the star once to pin a recipe for this round. Click it again to save the recipe to this character across rounds.'
    : 'Click the star to pin a recipe for this round.';

  const renderRow = useCallback(
    (recipe: CraftingEntry) => (
      <CraftingRecipe
        recipe={recipe}
        craftable={data.craftability?.[recipe.name] === 1}
        details={data[`recipe_detail:${data.detail_version}:${recipe.path}`]}
        pin={data.pins?.[recipe.path]}
        canPin={!!data.can_pin}
        canSavePins={!!data.can_save_pins}
        pinHelp={pinHelp}
        act={act}
      />
    ),
    [act, data, pinHelp],
  );

  return (
    <Window width={720} height={760} theme="parchment" title="Crafting">
      <Window.Content>
        <CraftingBrowser
          recipes={entries ?? emptyCatalog}
          catalogLoading={!entries}
          pins={data.pins}
          craftability={data.craftability}
          onlyCraftable={onlyCraftable}
          pinHelp={pinHelp}
          renderRow={renderRow}
          headerExtra={
            <button
              type="button"
              aria-pressed={onlyCraftable}
              style={{
                ...inkButtonStyle({
                  color: onlyCraftable ? SEAL_GREEN : INK_SOFT,
                }),
                whiteSpace: 'nowrap',
              }}
              onClick={() =>
                act('checkboxonlycraftable', { state: !onlyCraftable })
              }
            >
              {onlyCraftable ? '✓ ' : ''}Craftable only
            </button>
          }
        />
      </Window.Content>
    </Window>
  );
};
