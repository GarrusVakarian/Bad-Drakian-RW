import { storage } from 'common/storage';
import {
  Fragment,
  memo,
  type ReactNode,
  useEffect,
  useMemo,
  useRef,
  useState,
} from 'react';

import { inkButtonStyle, inkInputStyle } from './parchment';
import {
  RAIL_ALL,
  RAIL_PINNED,
  recipeEmptyStyle,
  recipeGroupHeaderStyle,
  RecipeRail,
  RecipeRailLayout,
} from './RecipeRail';

export type CraftingEntry = {
  name: string;
  path: string;
  aliases?: string;
  category: string;
  searchText: string[];
};

type RecipeSection = {
  key: string;
  label?: string;
  recipes: CraftingEntry[];
};

const BATCH_SIZE = 40;
const OPEN_VIEW_KEY = 'crafting_open_view';

const RecipeResults = memo(
  (props: {
    sections: RecipeSection[];
    renderRow: (recipe: CraftingEntry) => ReactNode;
  }) => {
    const { sections, renderRow } = props;
    const [limit, setLimit] = useState(BATCH_SIZE);
    const marker = useRef<HTMLButtonElement>(null);
    const total = sections.reduce(
      (count, section) => count + section.recipes.length,
      0,
    );
    const more = total > limit;

    useEffect(() => {
      const element = marker.current;
      if (!more || !element || typeof IntersectionObserver === 'undefined') {
        return;
      }
      const observer = new IntersectionObserver(
        ([entry]) => {
          if (entry.isIntersecting) {
            observer.disconnect();
            setLimit((count) => count + BATCH_SIZE);
          }
        },
        { root: element.parentElement, rootMargin: '0px 0px 250px 0px' },
      );
      observer.observe(element);
      return () => observer.disconnect();
    }, [more, limit, total]);

    let remaining = limit;
    const rows: ReactNode[] = [];
    for (const section of sections) {
      if (!remaining) {
        break;
      }
      const recipes = section.recipes.slice(0, remaining);
      if (section.label) {
        rows.push(
          <div key={`header:${section.key}`} style={recipeGroupHeaderStyle}>
            {section.label}
          </div>,
        );
      }
      for (const recipe of recipes) {
        rows.push(<Fragment key={recipe.path}>{renderRow(recipe)}</Fragment>);
      }
      remaining -= recipes.length;
    }

    return (
      <>
        {rows}
        {more && (
          <button
            ref={marker}
            type="button"
            style={inkButtonStyle()}
            onClick={() => setLimit((count) => count + BATCH_SIZE)}
          >
            Show more recipes
          </button>
        )}
      </>
    );
  },
);

export const CraftingBrowser = (props: {
  recipes: CraftingEntry[];
  catalogLoading?: boolean;
  pins?: Record<string, string>;
  craftability?: Record<string, number>;
  onlyCraftable: boolean;
  pinHelp: string;
  renderRow: (recipe: CraftingEntry) => ReactNode;
  headerExtra: ReactNode;
  groups?: Record<string, string[]>;
}) => {
  const {
    recipes,
    pins,
    craftability,
    onlyCraftable,
    pinHelp,
    renderRow,
    headerExtra,
    groups,
    catalogLoading,
  } = props;
  const [openOn, setOpenOn] = useState<string>();
  const [chosenView, setChosenView] = useState<string>();
  const [search, setSearch] = useState('');
  const changedPreference = useRef(false);
  useEffect(() => {
    let active = true;
    storage.get(OPEN_VIEW_KEY).then(
      (saved) => {
        if (active && !changedPreference.current) {
          setOpenOn(saved === RAIL_ALL ? RAIL_ALL : RAIL_PINNED);
        }
      },
      () => {
        if (active && !changedPreference.current) {
          setOpenOn(RAIL_PINNED);
        }
      },
    );
    return () => {
      active = false;
    };
  }, []);

  const visible = useMemo(
    () =>
      onlyCraftable
        ? recipes.filter((recipe) => craftability?.[recipe.name] === 1)
        : recipes,
    [recipes, onlyCraftable, craftability],
  );
  const pinned = useMemo(
    () => recipes.filter((recipe) => !!pins?.[recipe.path]),
    [recipes, pins],
  );
  const [openingView, setOpeningView] = useState<string>();
  useEffect(() => {
    // Select the preferred view once. Pinning a recipe later must not jump tabs.
    if (openOn && openingView === undefined && recipes.length) {
      setOpeningView(
        openOn === RAIL_PINNED && pinned.length ? RAIL_PINNED : RAIL_ALL,
      );
    }
  }, [openOn, openingView, recipes.length, pinned.length]);
  const preferredView =
    openOn === RAIL_PINNED && pinned.length ? RAIL_PINNED : RAIL_ALL;
  const view = chosenView ?? openingView ?? preferredView;
  const loading =
    catalogLoading ||
    (!chosenView && openOn === undefined && pinned.length > 0);
  const needle = search.trim().toLowerCase();

  const counts = useMemo(() => {
    const result = new Map<string, number>();
    for (const recipe of visible) {
      result.set(recipe.category, (result.get(recipe.category) || 0) + 1);
    }
    return result;
  }, [visible]);

  const nodes = useMemo(() => {
    const categories = [...counts.keys()];
    if (view !== RAIL_ALL && view !== RAIL_PINNED && !counts.has(view)) {
      categories.push(view);
    }
    const headings = new Map<string, string>();
    categories.sort((a, b) => a.localeCompare(b));
    if (groups) {
      const ordered: string[] = [];
      for (const [heading, keys] of Object.entries(groups)) {
        const present = keys.filter((key) => categories.includes(key));
        if (present.length) {
          headings.set(present[0], heading);
          ordered.push(...present);
        }
      }
      const rest = categories.filter((key) => !ordered.includes(key));
      if (rest.length) headings.set(rest[0], 'Other');
      categories.splice(0, categories.length, ...ordered, ...rest);
    }
    return [
      {
        key: RAIL_PINNED,
        label: '★ Pinned',
        count: pinned.length,
        title: pinHelp,
      },
      { key: RAIL_ALL, label: 'All', count: visible.length },
      ...categories.map((category) => ({
        key: category,
        heading: headings.get(category),
        label: category,
        count: counts.get(category) || 0,
      })),
    ];
  }, [counts, groups, pinHelp, pinned.length, view, visible.length]);

  const sections = useMemo(() => {
    if (loading) {
      return [];
    }
    const shown = needle
      ? visible.filter((recipe) =>
          recipe.searchText.some((text) => text.includes(needle)),
        )
      : view === RAIL_PINNED
        ? pinned
        : view === RAIL_ALL
          ? visible
          : visible.filter((recipe) => recipe.category === view);

    if (!needle && view !== RAIL_ALL && view !== RAIL_PINNED) {
      return shown.length ? [{ key: view, recipes: shown }] : [];
    }

    const groups = new Map<string, RecipeSection>();
    for (const recipe of shown) {
      const leadPinned = view !== RAIL_PINNED && pins?.[recipe.path];
      const key = leadPinned ? RAIL_PINNED : recipe.category;
      const section = groups.get(key);
      if (section) {
        section.recipes.push(recipe);
      } else {
        groups.set(key, {
          key,
          label: leadPinned ? '★ Pinned' : key,
          recipes: [recipe],
        });
      }
    }
    const lead = groups.get(RAIL_PINNED);
    groups.delete(RAIL_PINNED);
    const categories = [...groups.values()].sort((a, b) =>
      a.key.localeCompare(b.key),
    );
    return lead ? [lead, ...categories] : categories;
  }, [loading, needle, pinned, pins, view, visible]);

  const listKey = JSON.stringify([view, needle, onlyCraftable]);
  return (
    <RecipeRailLayout
      scrollKey={listKey}
      header={
        <>
          <input
            aria-label="Search recipes"
            autoFocus
            type="search"
            style={{ ...inkInputStyle, flex: 1, minWidth: 0 }}
            placeholder="Search..."
            value={search}
            onChange={(event) => setSearch(event.target.value)}
          />
          {headerExtra}
          <button
            type="button"
            style={inkButtonStyle()}
            title={openOn === RAIL_ALL ? undefined : pinHelp}
            onClick={() => {
              const next = openOn === RAIL_ALL ? RAIL_PINNED : RAIL_ALL;
              changedPreference.current = true;
              setOpenOn(next);
              storage.set(OPEN_VIEW_KEY, next);
            }}
          >
            {openOn === RAIL_ALL ? 'Opens on All' : 'Opens on ★ Pinned'}
          </button>
        </>
      }
      rail={
        <RecipeRail
          nodes={nodes}
          selected={needle ? null : view}
          onSelect={(key) => {
            setChosenView(key);
            setSearch('');
          }}
        />
      }
    >
      {loading ? (
        <div role="status" style={recipeEmptyStyle}>
          Loading recipes…
        </div>
      ) : sections.length ? (
        <RecipeResults
          key={listKey}
          sections={sections}
          renderRow={renderRow}
        />
      ) : (
        <div style={recipeEmptyStyle}>
          {view === RAIL_PINNED && !needle
            ? 'No pinned recipes.'
            : 'No recipes found.'}
        </div>
      )}
    </RecipeRailLayout>
  );
};
