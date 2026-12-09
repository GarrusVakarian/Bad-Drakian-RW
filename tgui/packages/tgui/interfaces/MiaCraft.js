import { useEffect, useMemo, useState } from 'react';
import {
  Button,
  Collapsible,
  Icon,
  Input,
  LabeledList,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

// Each pooled browser page remembers the last catalog it received.
let cachedCatalog;

function useCraftingCatalog(data, act) {
  const version = data.catalog_version;
  const batchCount = data.catalog_batches;
  const recipes = useMemo(() => {
    if (!version) {
      return undefined;
    }
    if (cachedCatalog?.version === version) {
      return cachedCatalog.recipes;
    }

    const categories = {};
    for (let index = 1; index <= batchCount; index++) {
      const batch = data['catalog_' + version + '_' + index];
      if (!batch) {
        return undefined;
      }
      for (const entry of batch) {
        (categories[entry.category] ??= []).push(entry);
      }
    }
    return categories;
  }, [data, version, batchCount]);

  useEffect(() => {
    if (recipes) {
      cachedCatalog = { version, recipes };
      return;
    }
    if (!version) {
      return;
    }
    const requestCatalog = () => act('load_catalog', { version });
    requestCatalog();
    const retry = setInterval(requestCatalog, 2000);
    return () => clearInterval(retry);
  }, [act, recipes, version]);

  return recipes;
}

// Keep component types stable between updates.
const CraftingCategory = ({ crafties, key3, onlyCraftable, craftability, actfunc, searchText }) => {
    const visibleElements = useMemo(() => {
      return crafties
        .filter((recipe) => (!onlyCraftable || craftability?.[recipe.name] === 1)
          && recipe.name.toLowerCase().includes(searchText))
        .sort((a, b) => a.name.localeCompare(b.name));
    }, [crafties, onlyCraftable, craftability, searchText]);
    return (visibleElements.length > 0 ? 
        <Collapsible title={key3}>
          {visibleElements.map((recipe) => (
            <CraftingRecipe recipe={recipe} key={recipe.path} craftability={craftability} actfunc={actfunc} />
          ))}
          
        </Collapsible> 
      : null);
  };

  const CraftingRecipe = ({ recipe, craftability, actfunc }) => {
    return(
      <Stack>
        <Stack.Item>
          <Button content="🛠" onClick={() => {
            actfunc('craft', {
              item : recipe.path,
            });
          }}
          />
        </Stack.Item>
        <Stack.Item basis="80%">
          <Collapsible title={recipe.name} style={{ backgroundColor: craftability?.[recipe.name] === 1 ? "" : "grey" }}>
            <LabeledList >
              <LabeledList.Item label="Ingredients" style={{ 'margin-left': '20px' }}>
                {recipe.req_text}
              </LabeledList.Item>
              <LabeledList.Item label="Difficulty" style={{ 'margin-left': '20px' }}>
                {recipe.craftingdifficulty}
              </LabeledList.Item>
              { recipe.tool_text &&
                <LabeledList.Item label="Tool" style={{ 'margin-left': '20px' }}>
                  {recipe.tool_text}
                </LabeledList.Item>
              }
              {recipe.catalyst_text && 
                  <LabeledList.Item label="Catalyst" style={{ 'margin-left': '20px' }}>
                    {recipe.catalyst_text}
                  </LabeledList.Item>
              }
              <LabeledList.Item label="Sell Price" style={{ 'margin-left': '20px' }}>
                {recipe.sellprice}
              </LabeledList.Item>
              <LabeledList.Item label="Craft it!" style={{ 'margin-left': '20px', 'gap': '4px' }}>
                <Button content="1x" onClick={() => {
                  actfunc('craft', {
                    item : recipe.path,
                  });
                }}
                />
                <Button content="2x" onClick={() => {
                  actfunc('craft', {
                    item: recipe.path,
                    amount: 2,
                  });
                }}
                />
                <Button content="3x" onClick={() => {
                  actfunc('craft', {
                    item: recipe.path,
                    amount: 3,
                  });
                }}
                />
                <Button content="5x" onClick={() => {
                  actfunc('craft', {
                    item: recipe.path,
                    amount: 5,
                  });
                }}
                />
                <Button content="∞" onClick={() => {
                  actfunc('craft', {
                    item : recipe.path,
                    auto: true,
                  });
                }}
                />
              </LabeledList.Item>
            </LabeledList>
          </Collapsible>
        </Stack.Item>
      </Stack>
    );
  };

export const MiaCraft = (props, context) => {
  const { act, data } = useBackend();
  const craftability = data.craftability;
  const craftingRecipes = useCraftingCatalog(data, act);
  const onlyCraftable = data.showonlycraftable;
  const [searchText, setSearchText] = useState("");

  function ToggleOnlyCraftable() {
    act('checkboxonlycraftable', { state : !onlyCraftable });
  }

  function SearchTextModify(val) {
    setSearchText(val);
  }

  const renderColumn = () => {
    return (
      <Stack vertical>
          <Stack.Item style={{ 'position': 'sticky' }}>
              <Stack>
                <Stack.Item grow>
                  <div style={{ position: 'relative' }}>
                    <Input placeholder="Search..." autoFocus fluid style={{ paddingRight: '18px' }} value={searchText} onInput={(e) => SearchTextModify(e.target.value.toLowerCase())} />
                    {!!searchText && (
                      <Icon
                        name="times"
                        onClick={() => SearchTextModify("")}
                        style={{ position: 'absolute', top: '50%', right: '6px', transform: 'translateY(-50%)', cursor: 'pointer', opacity: 0.6 }}
                      />
                    )}
                  </div>
                </Stack.Item>
                <Stack.Item>
                  <label>Show only craftables</label>
                  <input type="checkbox" checked={onlyCraftable} onClick={() => ToggleOnlyCraftable()} />
                </Stack.Item>
              </Stack>
          </Stack.Item>
          <Stack.Item>
            {
              craftingRecipes ? Object.entries(craftingRecipes).sort(([a], [b]) => String(a).localeCompare(String(b))).map(([key, item]) => (
                <CraftingCategory crafties={item} key3={key} onlyCraftable={onlyCraftable} craftability={craftability} key={key} actfunc={act} searchText={searchText} />
              )) : 'Loading recipes...'
            }
          </Stack.Item>
      </Stack>
    );
  };
  
  return(
    <Window title='Crafting' width={340} height={600} resizeable>
      <Window.Content scrollable>
        <Stack horizontal>
          {renderColumn()}
        </Stack>
      </Window.Content>
    </Window>
  );
  };
