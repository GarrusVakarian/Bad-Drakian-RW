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
  let recovery;
  let pendingCheck;
  let disconnectedIntentionally = false;

  // A confirmed outage may turn into a stalled login. Keep the extra
  // attempt for unexpected outages, spaced out from the previous command.
  const requestReconnect = (now, confirmed = false) => {
    pendingCheck = undefined;
    if (recovery) {
      if (confirmed && !recovery.announced && now < recovery.fallbackAt) {
        recovery.fallbackAt = Math.max(
          recovery.fallbackAt,
          now + RECONNECT_INTERVAL,
        );
      } else {
        recovery.fallbackAt = Infinity;
      }
    }
    nextReconnectAt = now + RECONNECT_INTERVAL;
    Byond.command('.reconnect');
  };

  const reconnect = (game, now) => {
    if (game.connectionLostAt === null) {
      // A single login reply may clear the banner without completing startup.
      // Keep the original retry deadline until regular heartbeats return.
      recovery.lostAt ??= now;
      store.dispatch(
        connectionLost({ at: recovery.lostAt, reconnecting: true }),
      );
    }
    requestReconnect(now, true);
  };

  // Only confirmed disconnects may trigger repeated attempts.
  const checkConnection = async (game, now) => {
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
      (recovery.lostAt !== null &&
        checkedAt >= recovery.lostAt + RECONNECT_TIMEOUT)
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
    if (recovery && now < recovery.graceUntil) {
      return;
    }

    if (disconnectedIntentionally) {
      if (game.connectionLostAt === null) {
        store.dispatch(connectionLost({ at: now, reconnecting: false }));
      }
      return;
    }

    const connectionLostAt = recovery?.lostAt ?? game.connectionLostAt;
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

    if (!recovery) {
      recovery = {
        announced: false,
        graceUntil: now,
        fallbackAt: lastPingedAt + RESTART_FALLBACK_DELAY,
        lostAt: now,
        lastSoft: -Infinity,
      };
      reconnect(game, now);
      return;
    }

    if (game.connectionLostAt === null && !game.waitingForRound) {
      if (recovery.lostAt === null) {
        store.dispatch(restartWaiting());
      } else {
        store.dispatch(
          connectionLost({ at: recovery.lostAt, reconnecting: true }),
        );
      }
    }
    // A stale URL is indistinguishable from a slow login. Make one attempt
    // at the deadline even if the last check is still pending.
    if (now >= recovery.fallbackAt) {
      requestReconnect(now);
      return;
    }
    if (now < nextReconnectAt) {
      return;
    }
    nextReconnectAt = now + RECONNECT_INTERVAL;
    void checkConnection(game, now);
  }, 1000);

  return (next) => (action) => {
    // The panel's first ping reply can arrive while the server is still
    // loading. Periodic soft pings start once the server is running.
    if (
      action.type === pingSoft.type ||
      (action.type === pingSuccess.type && lastPingedAt !== undefined)
    ) {
      const now = Date.now();
      if (recovery) {
        if (!recovery.announced && recovery.fallbackAt !== Infinity) {
          recovery.fallbackAt = now + RESTART_FALLBACK_DELAY;
        }
        // A final shutdown ping or initial login reply is not proof the
        // new round is running. Wait for two regular server heartbeats.
        if (action.type === pingSoft.type && now >= recovery.graceUntil) {
          if (now - recovery.lastSoft < CONNECTION_LOST_AFTER) {
            recovery = undefined;
          } else {
            recovery.lastSoft = now;
          }
        }
      }
      pendingCheck = undefined;
      nextReconnectAt = 0;
      lastPingedAt = now;
    }

    if (
      action.type === roundRestarted.type &&
      !recovery?.announced &&
      !disconnectedIntentionally
    ) {
      const now = Date.now();
      // A panel may receive the restart notice before its first heartbeat.
      lastPingedAt ??= now;
      pendingCheck = undefined;
      recovery = {
        announced: true,
        graceUntil: now + RESTART_RECONNECT_DELAY,
        // A late notice supersedes an outage probe, not a spent attempt
        // or the original ten-minute deadline.
        fallbackAt:
          recovery?.fallbackAt === Infinity
            ? Infinity
            : now + RESTART_FALLBACK_DELAY,
        lostAt:
          recovery?.lostAt ?? selectGame(store.getState()).connectionLostAt,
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
      recovery = undefined;
      disconnectedIntentionally = true;
      return next(reconnectStopped());
    }

    return next(action);
  };
};
