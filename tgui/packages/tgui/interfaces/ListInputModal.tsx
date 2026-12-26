import {
  type ComponentProps,
  type ComponentType,
  Fragment,
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  useState,
} from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Autofocus,
  Box,
  Button,
  Divider,
  Input,
  Section,
  Stack,
} from 'tgui-core/components';
import { isAlphabetic, isNumeric, KEY } from 'tgui-core/keys';
import { classes } from 'tgui-core/react';

import { InputButtons } from './common/InputButtons';
import { Loader } from './common/Loader';

type OptionDetails = {
  label?: string;
  description: string;
  description_details?: string;
  cost?: string;
  subtitle?: string;
  thumbnail?: string;
  scene_quirk?: boolean;
};

type ListInputData = {
  option_details?: Record<string, OptionDetails>;
  option_groups?: Record<string, { title: string; description?: string }>;
  large_window?: boolean;
  enable_preview: boolean;
  init_value: string;
  items: string[];
  large_buttons: boolean;
  message: string;
  description?: string;
  previewing: boolean;
  stash_picker?: boolean;
  stash_items?: string[];
  stash_busy?: boolean;
  can_equip_stash?: boolean;
  timeout: number;
  title: string;
  window_width?: number | null;
  window_height?: number | null;
};

export const ListInputModal = (props) => {
  const { act, data } = useBackend<ListInputData>();
  const {
    items: staticItems = [],
    option_details = {},
    option_groups,
    large_window = false,
    message = '',
    description,
    init_value,
    large_buttons,
    timeout,
    title,
    enable_preview,
    previewing,
    stash_picker,
    stash_items,
    stash_busy,
    can_equip_stash,
    window_width,
    window_height,
  } = data;
  const items = stash_items ?? staticItems;
  const hasDetails = Object.keys(option_details).length > 0;
  const expandedWindow = hasDetails || large_window;
  const initialSelection = items.indexOf(init_value);
  const [selected, setSelected] = useState(initialSelection);
  const [searchBarVisible, setSearchBarVisible] = useState(items.length > 9);
  const [searchQuery, setSearchQuery] = useState('');
  const searchSession = useRef(0);
  const [currentSearchSession, setCurrentSearchSession] = useState(0);
  const debounceSearch = !stash_picker && items.length > 100;

  useEffect(() => {
    if (initialSelection > 0) {
      document
        .getElementById(initialSelection.toString())
        ?.scrollIntoView({ block: 'nearest' });
    }
  }, [initialSelection]);

  // User presses up or down on keyboard
  // Simulates clicking an item

  const onArrowKey = (key: KEY) => {
    const len = filteredItems.length - 1;
    if (len < 0) {
      return;
    }
    if (key === KEY.Down) {
      if (selectedIndex === null || selectedIndex === len) {
        setSelected(0);
        document!.getElementById('0')?.scrollIntoView();
      } else {
        setSelected(selectedIndex + 1);
        document!
          .getElementById((selectedIndex + 1).toString())
          ?.scrollIntoView();
      }
    } else if (key === KEY.Up) {
      if (selectedIndex === null || selectedIndex === 0) {
        setSelected(len);
        document!.getElementById(len.toString())?.scrollIntoView();
      } else {
        setSelected(selectedIndex - 1);
        document!
          .getElementById((selectedIndex - 1).toString())
          ?.scrollIntoView();
      }
    }
  };
  // User selects an item with mouse
  const onClick = (index: number) => {
    if (index === selected) {
      return;
    }
    setSelected(index);
  };
  // Remount the search field so it focuses with the typed character in place.
  const onFocusSearch = (key: string) => {
    setCurrentSearchSession(++searchSession.current);
    setSearchQuery(key);
    setSelected(0);
    document.getElementById('0')?.scrollIntoView({ block: 'nearest' });
  };
  // User presses a letter key with no searchbar visible
  const onLetterSearch = (key: string) => {
    const foundItem = items.find((item) => {
      return item?.toLowerCase().startsWith(key?.toLowerCase());
    });
    if (foundItem) {
      const foundIndex = items.indexOf(foundItem);
      setSelected(foundIndex);
      document!.getElementById(foundIndex.toString())?.scrollIntoView();
    }
  };
  // User types into search bar
  const onSearch = (query: string) => {
    if (
      currentSearchSession !== searchSession.current ||
      query === searchQuery
    ) {
      return;
    }
    setSearchQuery(query);
    setSelected(0);
    document!.getElementById('0')?.scrollIntoView();
  };
  // User presses the search button
  const onSearchBarToggle = () => {
    // Discard callbacks queued by the previous search field.
    setCurrentSearchSession(++searchSession.current);
    setSelected(Math.max(0, items.indexOf(selectedEntry)));
    setSearchBarVisible(!searchBarVisible);
    setSearchQuery('');
  };
  const filteredItems = useMemo(() => {
    const query = searchQuery.toLowerCase();
    return query
      ? items.filter((item) => item?.toLowerCase().includes(query))
      : items;
  }, [items, searchQuery]);
  const selectedIndex = stash_picker
    ? Math.min(selected, filteredItems.length - 1)
    : selected;
  const selectedEntry = filteredItems[selectedIndex];
  useLayoutEffect(() => {
    if (!stash_picker || searchBarVisible) {
      return;
    }
    const focused = document.activeElement;
    if (
      focused === document.body ||
      focused?.classList.contains('ListInput__StashRow')
    ) {
      const nextFocus = selectedEntry
        ? document.getElementById(selectedIndex.toString())
        : document.querySelector<HTMLElement>('.input-button__cancel');
      nextFocus?.focus();
    }
  }, [stash_picker, searchBarVisible, selectedIndex, selectedEntry]);
  const windowWidth = window_width ?? (expandedWindow ? 900 : 325);
  const descriptionHeight = description
    ? 8 +
      18 *
        Math.ceil(
          description.length / Math.max(20, Math.floor((windowWidth - 40) / 8)),
        )
    : 0;
  const messageHeight =
    Math.ceil(message.length / 3) + descriptionHeight + (large_buttons ? 5 : 0);
  let windowHeight = 325 + messageHeight;
  if (expandedWindow) {
    // Reserve space for the title, controls, and the fixed-width option names.
    const descriptionChars = Math.max(20, Math.floor((windowWidth - 240) / 7));
    windowHeight = 120 + messageHeight;
    for (const item of items) {
      if (hasDetails) {
        const description = option_details[item]?.description || '';
        const thumbnail = option_details[item]?.thumbnail;
        const lineCapacity = thumbnail
          ? Math.max(20, descriptionChars - 12)
          : descriptionChars;
        const lines = description
          .split('\n')
          .reduce(
            (total, line) =>
              total + Math.max(1, Math.ceil(line.length / lineCapacity)),
            0,
          );
        windowHeight += Math.max(thumbnail ? 70 : 48, 16 + 20 * lines);
      } else {
        windowHeight += 28;
      }
      if (windowHeight >= 900) break;
    }
    windowHeight = Math.min(900, Math.max(275, windowHeight));
  }
  useEffect(() => {
    if (!searchBarVisible && !stash_picker) {
      document.getElementById(selectedIndex.toString())?.focus();
    }
  }, [searchBarVisible, selectedIndex, stash_picker]);

  const submit = (entry: string | undefined) => {
    if (entry === undefined || (stash_picker && stash_busy)) {
      return;
    }
    act('submit', { entry });
  };

  function handleKeyDown<T>(event: React.KeyboardEvent<T>) {
    const key = event.key;
    if (key === KEY.Down || key === KEY.Up) {
      event.preventDefault();
      onArrowKey(key);
    }
    if (key === KEY.Enter && !event.defaultPrevented) {
      event.preventDefault();
      if (!event.repeat) {
        if (
          event.target instanceof Element &&
          event.target.closest('.ListInput__SearchToggle')
        ) {
          onSearchBarToggle();
        } else {
          submit(selectedEntry);
        }
      }
    }
    if (!searchBarVisible && (isAlphabetic(key) || isNumeric(key))) {
      event.preventDefault();
      onLetterSearch(key);
    }
    if (key === KEY.Escape) {
      event.preventDefault();
      act('cancel');
    }
  }

  return (
    <Window
      title={title}
      width={windowWidth}
      height={window_height ?? windowHeight}
    >
      {timeout && <Loader value={timeout} />}
      <Window.Content
        onKeyDown={(event) => {
          handleKeyDown(event);
        }}
      >
        <Section
          buttons={
            <Button
              className="ListInput__SearchToggle"
              compact
              icon={searchBarVisible ? 'search' : 'font'}
              selected
              tooltip={
                searchBarVisible
                  ? 'Search Mode. Type to search or use arrow keys to select manually.'
                  : 'Hotkey Mode. Type a letter to jump to the first match. Enter to select.'
              }
              tooltipPosition="left"
              onClick={() => onSearchBarToggle()}
            />
          }
          className="ListInput__Section"
          fill
          title={message}
        >
          <Stack fill vertical>
            {!!description && (
              <Stack.Item>
                <Box color="label">{description}</Box>
              </Stack.Item>
            )}
            <Stack.Item grow>
              {stash_picker && !items.length && (
                <Section>No items left in the stash.</Section>
              )}
              <ListDisplay
                optionDetails={option_details}
                optionGroups={option_groups}
                largeWindow={large_window}
                filteredItems={filteredItems}
                onClick={onClick}
                onSubmit={stash_picker ? submit : undefined}
                onFocusSearch={onFocusSearch}
                searchBarVisible={searchBarVisible}
                selected={selectedIndex}
              />
            </Stack.Item>
            {searchBarVisible && (
              <Input
                key={currentSearchSession}
                autoFocus
                fluid
                expensive={debounceSearch}
                onKeyDown={(event) => {
                  if (event.key === KEY.Enter && !event.repeat) {
                    const query = event.currentTarget.value.toLowerCase();
                    const entry =
                      query === searchQuery.toLowerCase()
                        ? selectedEntry
                        : items.find((item) =>
                            item?.toLowerCase().includes(query),
                          );
                    submit(entry);
                  }
                }}
                onChange={onSearch}
                placeholder="Search..."
                value={searchQuery}
              />
            )}
            {!searchBarVisible && <Divider />}
            <Stack.Item>
              <Stack align="center" fill justify="space-around">
                {!!enable_preview && (
                  <Stack.Item>
                    <Button
                      color="transparent"
                      className={
                        previewing
                          ? 'input-button__cancel'
                          : 'input-button__submit'
                      }
                      disabled={
                        !filteredItems.length ||
                        selected === null ||
                        selected < 0
                      }
                      m={0.5}
                      onClick={() =>
                        act('preview_toggle', {
                          entry: filteredItems[selected],
                        })
                      }
                      textAlign="center"
                    >
                      {previewing ? 'STOP' : 'LISTEN'}
                    </Button>
                  </Stack.Item>
                )}
                <Stack.Item>
                  <InputButtons
                    input={selectedEntry}
                    submitLabel={stash_picker ? 'Take' : undefined}
                    cancelLabel={stash_picker ? 'Close' : undefined}
                    disabled={
                      selectedEntry === undefined ||
                      (stash_picker && stash_busy)
                    }
                    on_submit={
                      stash_picker
                        ? (event) => {
                            if (!event.repeat) {
                              submit(selectedEntry);
                            }
                          }
                        : undefined
                    }
                  />
                </Stack.Item>
                {!!stash_picker && (
                  <Stack.Item>
                    <Stack align="center">
                      <Stack.Item>
                        <Button
                          m={0.5}
                          disabled={!items.length || stash_busy}
                          onClick={(event) => {
                            if (!event.repeat) {
                              act('take_all');
                            }
                          }}
                        >
                          Take All
                        </Button>
                      </Stack.Item>
                      {!!can_equip_stash && (
                        <Stack.Item>
                          <Button
                            m={0.5}
                            disabled={!items.length || stash_busy}
                            onClick={(event) => {
                              if (!event.repeat) {
                                act('equip_or_store_all');
                              }
                            }}
                          >
                            Equip or Store All
                          </Button>
                        </Stack.Item>
                      )}
                    </Stack>
                  </Stack.Item>
                )}
              </Stack>
            </Stack.Item>
          </Stack>
        </Section>
      </Window.Content>
    </Window>
  );
};

// Button forwards focus events to its div, but its declared props omit onFocus.
const ListButton: ComponentType<
  ComponentProps<typeof Button> & Pick<ComponentProps<'div'>, 'onFocus'>
> = Button;

/**
 * Displays the list of selectable items.
 * If a search query is provided, filters the items.
 */
const ListDisplay = (props) => {
  const { act } = useBackend<ListInputData>();
  const {
    filteredItems,
    onClick,
    onSubmit,
    onFocusSearch,
    searchBarVisible,
    selected,
    optionDetails,
    largeWindow,
  } = props;
  const optionGroups: ListInputData['option_groups'] = props.optionGroups;
  const hasDetails = Object.keys(optionDetails).length > 0;

  function handleKeyDown(event: React.KeyboardEvent<HTMLDivElement>) {
    const key = event.key;
    if (
      searchBarVisible &&
      !event.ctrlKey &&
      !event.metaKey &&
      !event.altKey &&
      key.length === 1 &&
      (isAlphabetic(key.toLowerCase()) || isNumeric(key))
    ) {
      event.preventDefault();
      onFocusSearch(key);
    }
  }

  return (
    <Section fill scrollable>
      {!onSubmit && <Autofocus />}
      {filteredItems.map((item, index) => {
        const group = optionGroups?.[item];
        const thumbnail = optionDetails[item]?.thumbnail;
        const key = onSubmit ? item : index;
        const button = (
          <ListButton
            className={classes([
              onSubmit
                ? 'candystripe ListInput__StashRow'
                : hasDetails
                  ? thumbnail
                    ? 'candystripe ListInput__DetailedRow ListInput__DetailedRow--thumbnail'
                    : 'candystripe ListInput__DetailedRow'
                  : largeWindow
                    ? 'candystripe ListInput__PlainExpandedRow'
                    : 'candystripe',
              optionDetails[item]?.scene_quirk && 'ListInput__SceneQuirk',
            ])}
            color="transparent"
            captureKeys={!onSubmit}
            fluid
            id={index}
            key={key}
            onClick={() => onClick(index)}
            onFocus={() => onClick(index)}
            onDoubleClick={(event) => {
              event.preventDefault();
              if (onSubmit) {
                event.stopPropagation();
                onSubmit(item);
                return;
              }
              act('submit', { entry: item });
            }}
            onKeyDown={handleKeyDown}
            selected={index === selected}
            style={{
              animation: 'none',
              transition: 'none',
            }}
          >
            {hasDetails ? (
              <>
                {!!thumbnail && (
                  <span className="ListInput__Thumbnail">
                    <img
                      src={`data:image/png;base64,${thumbnail}`}
                      alt=""
                      draggable={false}
                    />
                  </span>
                )}
                <span className="ListInput__OptionName">
                  {optionDetails[item]?.label || item}
                  {!!optionDetails[item]?.subtitle && (
                    <span className="ListInput__OptionCost">
                      {optionDetails[item].subtitle}
                    </span>
                  )}
                  {!!optionDetails[item]?.cost && (
                    <span className="ListInput__OptionCost">
                      {optionDetails[item].cost}
                    </span>
                  )}
                </span>
                <span className="ListInput__OptionDescription">
                  {optionDetails[item]?.description ||
                    'No description available.'}
                  {!!optionDetails[item]?.description_details && (
                    <span className="ListInput__OptionCost">
                      {optionDetails[item].description_details}
                    </span>
                  )}
                </span>
              </>
            ) : (
              item.replace(/^\w/, (c) => c.toUpperCase())
            )}
          </ListButton>
        );
        if (
          !group ||
          group.title === optionGroups?.[filteredItems[index - 1]]?.title
        ) {
          return button;
        }
        return (
          <Fragment key={key}>
            <Box mt={index ? 1 : 0} mb={0.5} mx={0.5}>
              <Box as="h3" m={0} fontSize={1.1} bold>
                {group.title}
              </Box>
              <Box color="label">{group.description}</Box>
            </Box>
            {button}
          </Fragment>
        );
      })}
    </Section>
  );
};
