/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { pingSoft, pingSuccess } from '../ping/actions';
import {
  connectionLost,
  connectionRestored,
  intentionalDisconnect,
  reconnectStopped,
} from './actions';
import {
  CONNECTION_LOST_AFTER,
  RECONNECT_INTERVAL,
  RECONNECT_TIMEOUT,
} from './constants';
import { selectGame } from './selectors';

export const gameMiddleware = (store) => {
  let lastPingedAt;
  let nextReconnectAt = 0;
  let disconnectedIntentionally = false;

  setInterval(() => {
    const state = store.getState();
    if (!state || lastPingedAt === undefined) {
      return;
    }

    const game = selectGame(state);
    const now = Date.now();
    if (now < lastPingedAt + CONNECTION_LOST_AFTER) {
      if (game.connectionLostAt !== null) {
        nextReconnectAt = 0;
        store.dispatch(connectionRestored());
      }
      return;
    }

    if (game.connectionLostAt === null) {
      store.dispatch(
        connectionLost({ at: now, reconnecting: !disconnectedIntentionally }),
      );
    }

    if (disconnectedIntentionally) {
      return;
    }

    const connectionLostAt = game.connectionLostAt ?? now;
    if (now >= connectionLostAt + RECONNECT_TIMEOUT) {
      if (game.reconnecting) {
        store.dispatch(reconnectStopped());
      }
      return;
    }

    if (now >= nextReconnectAt) {
      nextReconnectAt = now + RECONNECT_INTERVAL;
      Byond.command('.reconnect');
    }
  }, 1000);

  return (next) => (action) => {
    if (action.type === pingSuccess.type || action.type === pingSoft.type) {
      lastPingedAt = Date.now();
    }

    if (action.type === intentionalDisconnect.type) {
      // A final heartbeat may still arrive. The next login creates a fresh panel.
      disconnectedIntentionally = true;
      return next(reconnectStopped());
    }

    return next(action);
  };
};
