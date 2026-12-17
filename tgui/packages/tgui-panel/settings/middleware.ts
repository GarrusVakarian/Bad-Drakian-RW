/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { storage } from 'common/storage';

import {
  addHighlightSetting,
  exportSettings,
  importSettings,
  loadSettings,
  removeHighlightSetting,
  updateHighlightSetting,
  updateSettings,
} from './actions';
import { FONTS_DISABLED } from './constants';
import { setDisplayScaling } from './scaling';
import { selectSettings } from './selectors';
import { exportChatSettings } from './settingsImExport';

let overrideRule: HTMLStyleElement;
let overrideFontFamily: string | undefined;
let overrideFontSize: string;

/** Updates the global CSS rule to override the font family and size. */
function updateGlobalOverrideRule() {
  let fontFamily = '';

  if (overrideFontFamily !== undefined) {
    fontFamily = `font-family: ${overrideFontFamily} !important;`;
  }

  const constructedRule = `body * :not(.Icon) {
    ${fontFamily}
  }`;

  if (overrideRule === undefined) {
    overrideRule = document.createElement('style');
    document.querySelector('head')!.append(overrideRule);
  }

  // no other way to force a CSS refresh other than to update its innerText
  overrideRule.innerText = constructedRule;

  document.body.style.setProperty('font-size', overrideFontSize);
}

function setGlobalFontFamily(fontFamily: string) {
  overrideFontFamily = fontFamily === FONTS_DISABLED ? undefined : fontFamily;
}

function sendStatPanelSettings(settings: ReturnType<typeof selectSettings>) {
  const size = settings.statLinked ? settings.fontSize : settings.statFontSize;
  Byond.command('.output statbrowser:set_font_size ' + size + 'px');
  Byond.command('.output statbrowser:set_tabs_style ' + settings.statTabsStyle);
  Byond.command(
    '.output statbrowser:set_tab_font_size ' + settings.statTabFontSize + 'px',
  );
  Byond.command(
    '.output statbrowser:set_verb_font_size ' +
      settings.statVerbFontSize +
      'px',
  );
}

export function settingsMiddleware(store) {
  let initialized = false;

  return (next) => (action) => {
    const { type, payload } = action;

    if (!initialized) {
      initialized = true;

      setDisplayScaling();

      storage.get('panel-settings').then((settings) => {
        store.dispatch(loadSettings(settings));
      });
    }
    if (type === 'statPanel/mode') {
      const result = next(action);
      if (!payload.legacy) {
        sendStatPanelSettings(selectSettings(store.getState()));
      }
      return result;
    }
    if (type === exportSettings.type) {
      const state = store.getState();
      const settings = selectSettings(state);
      exportChatSettings(settings, state.chat.pageById);
      return;
    }
    if (
      type !== updateSettings.type &&
      type !== loadSettings.type &&
      type !== addHighlightSetting.type &&
      type !== removeHighlightSetting.type &&
      type !== updateHighlightSetting.type &&
      type !== importSettings.type
    ) {
      return next(action);
    }

    // Set client theme
    // const theme = payload?.theme;
    // if (theme) {
    //   setClientTheme(theme);
    // }

    // Pass action to get an updated state
    next(action);

    const settings = selectSettings(store.getState());

    // if (importSettings.type) {
    //   setClientTheme(settings.theme);
    // }

    if (!store.getState().game.legacyStatPanel) {
      sendStatPanelSettings(settings);
    }

    overrideFontSize = settings.fontSize + 'px';
    setGlobalFontFamily(settings.fontFamily);
    updateGlobalOverrideRule();

    // Save settings to the web storage
    storage.set('panel-settings', settings);

    return;
  };
}
