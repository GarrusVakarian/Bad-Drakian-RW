import { memo, useCallback, useState } from 'react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { CraftingBrowser, type CraftingEntry } from './common/CraftingBrowser';
import {
  type ActFn,
  type CatalogData,
  CraftingPin,
  craftingPinHelp,
  emptyCatalog,
  type PinScope,
  useCraftingCatalog,
} from './common/CraftingCatalog';
import {
  FONT_BODY,
  FONT_SMALL,
  INK,
  INK_SOFT,
  inkButtonStyle,
  PARCHMENT_SHADOW,
  SEAL_AMBER,
  SEAL_GREEN,
  SERIF,
} from './common/parchment';

const groups = {
  Armor: ['Auxiliary Armor', 'Light Armor', 'Medium Armor', 'Heavy Armor'],
  Weapons: [
    'Swords',
    'Knives & Daggers',
    'Unarmed',
    'Axes',
    'Maces & Hammers',
    'Polearms',
    'Whips & Flails',
    'Shields',
    'Ranged Weapons',
    'Projectiles',
    'Explosives',
    'Weapons',
  ],
};

type StationEntry = CraftingEntry & {
  icon: string;
  skill: string;
  quantity: number;
  materials: string;
};

type Details = { product: string; description?: string };

type Data = CatalogData & {
  catalog_version: string;
  material: string;
  session: number;
  [key: `detail:${string}:${string}`]: Details | undefined;
};

const StationRow = memo(
  (props: {
    recipe: StationEntry;
    details?: Details;
    pin?: PinScope;
    canPin: boolean;
    canSave: boolean;
    act: ActFn;
  }) => {
    const { recipe, details, pin, canPin, canSave, act } = props;
    const [open, setOpen] = useState(false);
    const choose = () => act('choose_recipe', { item: recipe.path });
    return (
      <div
        style={{
          borderBottom: `1px dashed ${PARCHMENT_SHADOW}`,
          padding: '6px 4px',
          fontSize: FONT_BODY,
        }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <button
            type="button"
            style={inkButtonStyle({ color: SEAL_GREEN })}
            title="Start recipe"
            aria-label={`Start ${recipe.name}`}
            onClick={choose}
          >
            &#128296;
          </button>
          {canPin && (
            <CraftingPin
              pin={pin}
              canSavePins={canSave}
              pinHelp={craftingPinHelp(canSave)}
              onClick={() => act('cycle_pin', { item: recipe.path })}
            />
          )}
          <button
            type="button"
            onClick={choose}
            title="Start recipe"
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              flex: 1,
              minWidth: 0,
              textAlign: 'left',
              cursor: 'pointer',
              background: 'transparent',
              border: 'none',
              color: INK,
              fontFamily: SERIF,
              fontSize: FONT_BODY,
              padding: 0,
            }}
          >
            <span className={recipe.icon} style={{ flexShrink: 0 }} />
            <span>
              <strong>
                {recipe.quantity > 1 &&
                  !/(?:\bx\d+|\b\d+x)\b/i.test(recipe.name) &&
                  `${recipe.quantity}× `}
                {recipe.name}
              </strong>
              <span
                style={{
                  display: 'block',
                  color: SEAL_AMBER,
                  fontSize: FONT_SMALL,
                }}
              >
                {recipe.skill}
              </span>
              {!!recipe.materials && (
                <span
                  style={{
                    display: 'block',
                    color: INK_SOFT,
                    fontSize: FONT_SMALL,
                  }}
                >
                  + {recipe.materials}
                </span>
              )}
            </span>
          </button>
          <button
            type="button"
            aria-label={`Details for ${recipe.name}`}
            title="Recipe details"
            aria-expanded={open}
            style={inkButtonStyle()}
            onClick={() => {
              if (!open && !details) {
                act('recipe_details', { item: recipe.path });
              }
              setOpen(!open);
            }}
          >
            {open ? '▼' : '▶'}
          </button>
        </div>
        {open && (
          <div style={{ padding: '6px 4px 2px', color: INK_SOFT }}>
            {details ? (
              <>
                <strong>
                  {recipe.quantity}× {details.product}
                </strong>
                {details.description && <div>{details.description}</div>}
              </>
            ) : (
              'Loading recipe details…'
            )}
          </div>
        )}
      </div>
    );
  },
);

export const StationCrafting = () => {
  const { data, act } = useBackend<Data>();
  const session = data.session;
  const version = data.catalog_version;
  const send = useCallback<ActFn>(
    (action, params) => act(action, { ...params, session }),
    [act, session],
  );
  const entries = useCraftingCatalog(data, send);
  const renderRow = useCallback(
    (recipe: CraftingEntry) => (
      <StationRow
        recipe={recipe as StationEntry}
        details={data[`detail:${version}:${recipe.path}`]}
        pin={data.pins?.[recipe.path]}
        canPin={!!data.can_pin}
        canSave={!!data.can_save_pins}
        act={send}
      />
    ),
    [data, send, version],
  );
  return (
    <Window width={720} height={760} theme="parchment">
      <Window.Content>
        <CraftingBrowser
          key={session}
          recipes={entries ?? emptyCatalog}
          catalogLoading={!entries}
          pins={data.pins}
          onlyCraftable={false}
          pinHelp={craftingPinHelp(!!data.can_save_pins)}
          renderRow={renderRow}
          groups={groups}
          headerExtra={
            <strong style={{ color: SEAL_AMBER, maxWidth: '38%' }}>
              {data.material}
            </strong>
          }
        />
      </Window.Content>
    </Window>
  );
};
