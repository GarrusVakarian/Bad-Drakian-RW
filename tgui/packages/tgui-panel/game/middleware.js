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
  roundRestarted,
} from './actions';
import {
  CONNECTION_LOST_AFTER,
  RECONNECT_INTERVAL,
  RECONNECT_TIMEOUT,
  RESTART_RECONNECT_DELAY,
} from './constants';
import { selectGame } from './selectors';

export const gameMiddleware = (store) => {
  let lastPingedAt;
  let nextReconnectAt = 0;
  let restartRetryAt = 0;
  let disconnectedIntentionally = false;

  const reconnect = (game, now) => {
    if (game.connectionLostAt === null) {
      store.dispatch(connectionLost({ at: now, reconnecting: true }));
    }
    Byond.command('.reconnect');
  };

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
        restartRetryAt = 0;
        store.dispatch(connectionRestored());
      }
      return;
    }

    // Give Dream Seeker's own round-reboot reconnect time to finish.
    if (now < restartRetryAt) {
      return;
    }

    if (disconnectedIntentionally) {
      if (game.connectionLostAt === null) {
        store.dispatch(connectionLost({ at: now, reconnecting: false }));
      }
      return;
    }

    const { connectionLostAt } = game;
    if (
      connectionLostAt !== null &&
      now >= connectionLostAt + RECONNECT_TIMEOUT
    ) {
      if (game.reconnecting) {
        store.dispatch(reconnectStopped());
      }
      return;
    }

    if (now < nextReconnectAt) {
      return;
    }

    const retryAt = now + RECONNECT_INTERVAL;
    nextReconnectAt = retryAt;
    if (!restartRetryAt) {
      reconnect(game, now);
      return;
    }

    // A native reconnect can already be receiving resources while the old
    // panel is waiting for a heartbeat. Only retry once the socket is gone.
    const restartAt = restartRetryAt;
    void Byond.winget(null, 'url')
      .then((url) => {
        const checkedAt = Date.now();
        if (
          (url === null || url === '') &&
          retryAt === nextReconnectAt &&
          restartAt === restartRetryAt &&
          !disconnectedIntentionally &&
          checkedAt >= lastPingedAt + CONNECTION_LOST_AFTER &&
          (connectionLostAt === null ||
            checkedAt < connectionLostAt + RECONNECT_TIMEOUT)
        ) {
          reconnect(game, checkedAt);
        }
      })
      .catch(() => {
        // Try the status check again on the next interval.
      });
  }, 1000);

  return (next) => (action) => {
    // The panel's first ping reply can arrive while the server is still
    // loading. Periodic soft pings start once the server is running.
    if (
      action.type === pingSoft.type ||
      (action.type === pingSuccess.type && lastPingedAt !== undefined)
    ) {
      const now = Date.now();
      if (
        action.type === pingSoft.type &&
        now >= lastPingedAt + CONNECTION_LOST_AFTER
      ) {
        restartRetryAt = 0;
      }
      lastPingedAt = now;
    }

    if (action.type === roundRestarted.type) {
      const now = Date.now();
      // A panel may receive the restart notice before its first heartbeat.
      lastPingedAt ??= now;
      restartRetryAt = now + RESTART_RECONNECT_DELAY;
    }

    if (action.type === intentionalDisconnect.type) {
      // A final heartbeat may still arrive. The next login creates a fresh panel.
      disconnectedIntentionally = true;
      return next(reconnectStopped());
    }

    return next(action);
  };
};
