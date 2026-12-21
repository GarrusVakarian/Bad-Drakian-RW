/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import {
  connectionLost,
  connectionRestored,
  reconnectStopped,
  restartWaiting,
} from './actions';

const initialState = {
  // TODO: This is where round info should be.
  roundId: null,
  roundTime: null,
  connectionLostAt: null,
  reconnecting: false,
  legacyStatPanel: true,
  waitingForRound: false,
};

export const gameReducer = (state = initialState, action) => {
  const { type, payload } = action;
  if (type === 'statPanel/mode') {
    return { ...state, legacyStatPanel: Boolean(payload.legacy) };
  }
  if (type === restartWaiting.type) {
    return { ...state, waitingForRound: true };
  }
  if (type === connectionLost.type) {
    return {
      ...state,
      waitingForRound: false,
      connectionLostAt: payload.at,
      reconnecting: payload.reconnecting,
    };
  }
  if (type === connectionRestored.type) {
    return {
      ...state,
      waitingForRound: false,
      connectionLostAt: null,
      reconnecting: false,
    };
  }
  if (type === reconnectStopped.type) {
    return {
      ...state,
      reconnecting: false,
    };
  }
  return state;
};
