import { useEffect, useMemo } from 'react';

import type { CraftingEntry } from './CraftingBrowser';
import { INK_FAINT, inkButtonStyle, SEAL_AMBER } from './parchment';

export type Recipe = {
  name: string;
  path: string;
  aliases?: string;
  category: string;
};

export type PinScope = 'saved' | 'round';

export type ActFn = (action: string, params?: Record<string, unknown>) => void;

export type CatalogData = {
  catalog_version?: string;
  catalog_batches?: number;
  [batchKey: `catalog_${string}_${number}`]: Recipe[] | undefined;
  pins?: Record<string, PinScope>;
  can_pin: number;
  can_save_pins: number;
};

export const emptyCatalog: CraftingEntry[] = [];

// As in #892, a pooled TGUI page keeps its last complete catalog across reopen.
let cachedCatalog: { version: string; entries: CraftingEntry[] } | undefined;

export function useCraftingCatalog(data: CatalogData, act: ActFn) {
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

export const craftingPinHelp = (canSave: boolean) =>
  canSave
    ? 'Click the star once to pin a recipe for this round. Click it again to save the recipe to this character across rounds.'
    : 'Click the star to pin a recipe for this round.';

export const CraftingPin = (props: {
  pin?: PinScope;
  canSavePins: boolean;
  pinHelp: string;
  onClick: () => void;
}) => {
  const { pin, canSavePins } = props;
  const pinLabel =
    pin === 'saved'
      ? 'Saved to this character. Click to unpin.'
      : pin === 'round'
        ? canSavePins
          ? 'Pinned for this round. Click to save to this character.'
          : 'Pinned for this round. Click to unpin.'
        : 'Pin for this round';

  return (
    <button
      type="button"
      style={inkButtonStyle({ color: pin ? SEAL_AMBER : INK_FAINT })}
      title={pin ? pinLabel : props.pinHelp}
      aria-label={pinLabel}
      onClick={props.onClick}
    >
      {pin === 'saved' ? '📌' : pin === 'round' ? '★' : '☆'}
    </button>
  );
};
