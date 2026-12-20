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

  const reconnect = (game, now) => {
    if (game.connectionLostAt === null) {
      store.dispatch(
        connectionLost({
          at: now,
          reconnecting: true,
        }),
      );
    }
    Byond.command('.reconnect');
  };

  // A positive URL can mean Dream Seeker is still downloading resources.
  // Never guess that such a connection has died, even if later checks fail.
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
      (game.connectionLostAt !== null &&
        checkedAt >= game.connectionLostAt + RECONNECT_TIMEOUT)
    ) {
      return;
    }
    if (url === null || url === '') {
      restart.allowFallback = false;
      nextReconnectAt = checkedAt + RECONNECT_INTERVAL;
      reconnect(game, checkedAt);
    } else if (url) {
      restart.allowFallback = false;
    } else {
      inconclusive(checkedAt);
    }
  };

  const inconclusive = (now) => {
    restart.failures++;
    if (
      !restart.allowFallback ||
      restart.failures < 2 ||
      now < restart.at + RESTART_FALLBACK_DELAY
    ) {
      return;
    }
    restart.allowFallback = false;
    nextReconnectAt = now + RECONNECT_INTERVAL;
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
      // Check for a stalled request on the existing tick. If the panel was
      // suspended through the whole interval, get fresh evidence instead.
      if (pendingCheck && now >= pendingCheck.expires - 5000) {
        pendingCheck = undefined;
        inconclusive(now);
      }
      return;
    }

    nextReconnectAt = now + RECONNECT_INTERVAL;
    if (!restart) {
      reconnect(game, now);
      return;
    }

    if (connectionLostAt === null && !game.waitingForRound) {
      store.dispatch(restartWaiting());
    }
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
        restart.failures = 0;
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

    if (action.type === roundRestarted.type) {
      const now = Date.now();
      // A panel may receive the restart notice before its first heartbeat.
      lastPingedAt ??= now;
      pendingCheck = undefined;
      restart = {
        at: now,
        allowFallback: true,
        failures: 0,
        lastSoft: -Infinity,
      };
      nextReconnectAt = 0;
    }

    if (action.type === manualReconnect.type) {
      pendingCheck = undefined;
      if (restart) restart.allowFallback = false;
      nextReconnectAt = Date.now() + RECONNECT_INTERVAL;
      Byond.command('.reconnect');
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
