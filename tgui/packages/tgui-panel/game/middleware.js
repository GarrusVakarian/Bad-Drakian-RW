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
  manualReconnect,
  reconnectStopped,
  restartWaiting,
  roundRestarted,
} from './actions';
import {
  CONNECTION_LOST_AFTER,
  RECONNECT_INTERVAL,
  RECONNECT_TIMEOUT,
  RESTART_FALLBACK_DELAY,
  RESTART_RECONNECT_DELAY,
} from './constants';
import { selectGame } from './selectors';

export const gameMiddleware = (store) => {
  let lastPingedAt;
  let nextReconnectAt = 0;
  let restart;
  let pendingCheck;
  let disconnectedIntentionally = false;

  // Every attempt consumes the one forced retry for this restart. Invalidate
  // outstanding URL replies before Dream Seeker begins loading again.
  const requestReconnect = (now) => {
    pendingCheck = undefined;
    if (restart) {
      restart.allowFallback = false;
    }
    nextReconnectAt = now + RECONNECT_INTERVAL;
    Byond.command('.reconnect');
  };

  const reconnect = (game, now) => {
    if (game.connectionLostAt === null) {
      // A single login reply may clear the banner without completing startup.
      // Keep the original retry deadline until regular heartbeats return.
      if (restart) {
        restart.lostAt ??= now;
      }
      store.dispatch(
        connectionLost({ at: restart?.lostAt ?? now, reconnecting: true }),
      );
    }
    requestReconnect(now);
  };

  // Only confirmed disconnects may trigger repeated attempts.
  const checkRestart = async (game, now) => {
    const check = { expires: now + RECONNECT_INTERVAL };
    pendingCheck = check;
    let url;
    try {
      url = await Byond.winget(null, 'url');
    } catch {
      // Missing, rejected and stalled checks share a single fallback.
    }
    if (pendingCheck !== check) return;
    pendingCheck = undefined;

    const checkedAt = Date.now();
    if (
      checkedAt >= check.expires ||
      (restart.lostAt !== null &&
        checkedAt >= restart.lostAt + RECONNECT_TIMEOUT)
    ) {
      return;
    }
    if (url === null || url === '') {
      reconnect(game, checkedAt);
    }
  };

  setInterval(() => {
    const state = store.getState();
    if (!state || lastPingedAt === undefined) {
      return;
    }

    const game = selectGame(state);
    const now = Date.now();
    if (now < lastPingedAt + CONNECTION_LOST_AFTER) {
      if (game.connectionLostAt !== null || game.waitingForRound) {
        nextReconnectAt = 0;
        store.dispatch(connectionRestored());
      }
      return;
    }

    // Give Dream Seeker's own round-reboot reconnect time to finish.
    if (restart && now < restart.at + RESTART_RECONNECT_DELAY) {
      return;
    }

    if (disconnectedIntentionally) {
      if (game.connectionLostAt === null) {
        store.dispatch(connectionLost({ at: now, reconnecting: false }));
      }
      return;
    }

    const connectionLostAt = restart?.lostAt ?? game.connectionLostAt;
    if (
      connectionLostAt !== null &&
      now >= connectionLostAt + RECONNECT_TIMEOUT
    ) {
      if (game.connectionLostAt === null) {
        store.dispatch(
          connectionLost({ at: connectionLostAt, reconnecting: false }),
        );
      } else if (game.reconnecting) {
        store.dispatch(reconnectStopped());
      }
      return;
    }

    if (!restart) {
      if (now >= nextReconnectAt) {
        reconnect(game, now);
      }
      return;
    }

    if (game.connectionLostAt === null && !game.waitingForRound) {
      store.dispatch(restartWaiting());
    }
    // A stale URL is indistinguishable from a slow login. Make one attempt
    // at the deadline even if the last check is still pending.
    if (restart.allowFallback && now >= restart.at + RESTART_FALLBACK_DELAY) {
      requestReconnect(now);
      return;
    }
    if (now < nextReconnectAt) {
      return;
    }
    nextReconnectAt = now + RECONNECT_INTERVAL;
    void checkRestart(game, now);
  }, 1000);

  return (next) => (action) => {
    // The panel's first ping reply can arrive while the server is still
    // loading. Periodic soft pings start once the server is running.
    if (
      action.type === pingSoft.type ||
      (action.type === pingSuccess.type && lastPingedAt !== undefined)
    ) {
      const now = Date.now();
      if (restart) {
        // A final shutdown ping or initial login reply is not proof the
        // new round is running. Wait for two regular server heartbeats.
        if (
          action.type === pingSoft.type &&
          now >= restart.at + RESTART_RECONNECT_DELAY
        ) {
          if (now - restart.lastSoft < CONNECTION_LOST_AFTER) {
            restart = undefined;
          } else {
            restart.lastSoft = now;
          }
        }
      }
      pendingCheck = undefined;
      nextReconnectAt = 0;
      lastPingedAt = now;
    }

    if (
      action.type === roundRestarted.type &&
      !restart &&
      !disconnectedIntentionally
    ) {
      const now = Date.now();
      // A panel may receive the restart notice before its first heartbeat.
      lastPingedAt ??= now;
      pendingCheck = undefined;
      restart = {
        at: now,
        allowFallback: true,
        lostAt: selectGame(store.getState()).connectionLostAt,
        lastSoft: -Infinity,
      };
      nextReconnectAt = 0;
    }

    if (action.type === manualReconnect.type) {
      requestReconnect(Date.now());
      return;
    }

    if (action.type === intentionalDisconnect.type) {
      // A final heartbeat may still arrive. The next login creates a fresh panel.
      pendingCheck = undefined;
      restart = undefined;
      disconnectedIntentionally = true;
      return next(reconnectStopped());
    }

    return next(action);
  };
};
