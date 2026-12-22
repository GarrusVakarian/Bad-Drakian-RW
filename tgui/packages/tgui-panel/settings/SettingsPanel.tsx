/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { Section, Stack, Tabs } from 'tgui-core/components';

import { ChatPageSettings } from '../chat';
import { useDispatch, useSelector } from '../panelStore';
import { changeSettingsTab } from './actions';
import { SETTINGS_TABS } from './constants';
import { selectActiveTab } from './selectors';
import { SettingsGeneral } from './SettingsGeneral';
import { SettingsStatPanel } from './SettingsStatPanel';
import { TextHighlightSettings } from './TextHighlight';

export function SettingsPanel({ legacyStatPanel }) {
  const selectedTab = useSelector(selectActiveTab);
  const activeTab =
    legacyStatPanel && selectedTab === 'statPanel' ? 'general' : selectedTab;
  const tabs = legacyStatPanel
    ? SETTINGS_TABS.filter((tab) => tab.id !== 'statPanel')
    : SETTINGS_TABS;
  const dispatch = useDispatch();

  return (
    <Stack fill>
      <Stack.Item>
        <Section fitted fill minHeight="8em">
          <Tabs vertical>
            {tabs.map((tab) => (
              <Tabs.Tab
                key={tab.id}
                selected={tab.id === activeTab}
                onClick={() =>
                  dispatch(
                    changeSettingsTab({
                      tabId: tab.id,
                    }),
                  )
                }
              >
                {tab.name}
              </Tabs.Tab>
            ))}
          </Tabs>
        </Section>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        {activeTab === 'general' && <SettingsGeneral />}
        {activeTab === 'chatPage' && <ChatPageSettings />}
        {activeTab === 'textHighlight' && <TextHighlightSettings />}
        {activeTab === 'statPanel' && <SettingsStatPanel />}
      </Stack.Item>
    </Stack>
  );
}
