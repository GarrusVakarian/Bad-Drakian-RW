import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  mock,
  spyOn,
} from 'bun:test';

import {
  applyMiddleware,
  combineReducers,
  createStore,
} from '../../common/redux';
import { pingSoft, pingSuccess } from '../ping/actions';
import {
  intentionalDisconnect,
  manualReconnect,
  roundRestarted,
} from './actions';
import {
  CONNECTION_LOST_AFTER,
  RECONNECT_INTERVAL,
  RECONNECT_TIMEOUT,
  RESTART_RECONNECT_DELAY,
} from './constants';
import { gameMiddleware } from './middleware';
import { gameReducer } from './reducer';

describe('automatic reconnects', () => {
  let now;
  let tick;
  let store;
  let command;
  let previousByond;
  let winget;

  beforeEach(() => {
    now = 1000000;
    spyOn(Date, 'now').mockImplementation(() => now);
    spyOn(globalThis, 'setInterval').mockImplementation((callback) => {
      tick = callback;
      return 0;
    });
    previousByond = globalThis.Byond;
    command = mock(() => {});
    winget = mock(async () => null);
    globalThis.Byond = { command, winget };
    store = createStore(
      combineReducers({ game: gameReducer }),
      applyMiddleware(gameMiddleware),
    );
    store.dispatch(pingSoft({ afk: false }));
  });

  afterEach(() => {
    mock.restore();
    globalThis.Byond = previousByond;
  });

  const advance = (milliseconds) => {
    now += milliseconds;
    tick();
  };

  it('does not start retrying from the initial panel ping during startup', () => {
    store = createStore(
      combineReducers({ game: gameReducer }),
      applyMiddleware(gameMiddleware),
    );
    store.dispatch(pingSuccess({ id: 0, sentAt: now }));
    advance(CONNECTION_LOST_AFTER + RECONNECT_INTERVAL);
    expect(command).not.toHaveBeenCalled();

    store.dispatch(pingSoft({ afk: false }));
    advance(CONNECTION_LOST_AFTER);
    expect(command).toHaveBeenCalledWith('.reconnect');
  });

  it('retries an unexpected disconnect every 15 seconds for 10 minutes', async () => {
    advance(CONNECTION_LOST_AFTER - 1);
    expect(command).not.toHaveBeenCalled();
    advance(1);
    expect(command).toHaveBeenCalledWith('.reconnect');
    expect(store.getState().game.reconnecting).toBe(true);

    advance(RECONNECT_INTERVAL - 1);
    expect(command).toHaveBeenCalledTimes(1);
    advance(1);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);

    for (
      let elapsed = 2 * RECONNECT_INTERVAL;
      elapsed < RECONNECT_TIMEOUT;
      elapsed += RECONNECT_INTERVAL
    ) {
      advance(RECONNECT_INTERVAL);
      await Promise.resolve();
    }
    expect(command).toHaveBeenCalledTimes(40);
    advance(RECONNECT_INTERVAL);
    advance(RECONNECT_INTERVAL);
    expect(command).toHaveBeenCalledTimes(40);
    expect(store.getState().game.reconnecting).toBe(false);
  });

  it('gives a normal restart time to reconnect before retrying', async () => {
    store.dispatch(roundRestarted());
    advance(CONNECTION_LOST_AFTER);
    expect(command).not.toHaveBeenCalled();
    advance(RESTART_RECONNECT_DELAY - CONNECTION_LOST_AFTER - 1);
    store.dispatch(pingSoft({ afk: false }));
    advance(1);
    expect(command).not.toHaveBeenCalled();
    advance(CONNECTION_LOST_AFTER - 1);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(1);
  });

  it('lets a native reconnect finish loading through the retry deadline', async () => {
    winget.mockResolvedValue('127.0.0.1:35492');
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY);
    await Promise.resolve();
    await Promise.resolve();
    expect(winget).toHaveBeenCalledWith(null, 'url');
    expect(command).not.toHaveBeenCalled();

    store.dispatch(pingSoft({ afk: false }));
    advance(RECONNECT_INTERVAL);
    expect(command).not.toHaveBeenCalled();
    expect(store.getState().game.reconnecting).toBe(false);
  });

  it('forces one retry at two minutes, then waits for a real disconnect', async () => {
    winget.mockResolvedValue('127.0.0.1:35492');
    store.dispatch(roundRestarted());
    advance(60000);
    await Promise.resolve();
    advance(59999);
    await Promise.resolve();
    expect(command).not.toHaveBeenCalled();
    advance(1);
    expect(command).toHaveBeenCalledTimes(1);
    expect(command).toHaveBeenCalledWith('.reconnect');
    store.dispatch(roundRestarted());
    for (let i = 0; i < 80; i++) {
      advance(RECONNECT_INTERVAL);
      await Promise.resolve();
    }
    expect(command).toHaveBeenCalledTimes(1);
    expect(store.getState().game.connectionLostAt).toBeNull();
    winget.mockResolvedValue('');
    advance(RECONNECT_INTERVAL);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    expect(store.getState().game.connectionLostAt).toBe(now);
  });

  it('does not assume a failed connection status check means the client disconnected', async () => {
    winget.mockRejectedValueOnce(new Error('status unavailable'));
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY);
    await Promise.resolve();
    await Promise.resolve();
    expect(command).not.toHaveBeenCalled();

    advance(RECONNECT_INTERVAL);
    await Promise.resolve();
    expect(command).toHaveBeenCalledWith('.reconnect');
  });

  it('retries a round-end shutdown after the grace period, even without an initial heartbeat', async () => {
    store = createStore(
      combineReducers({ game: gameReducer }),
      applyMiddleware(gameMiddleware),
    );
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY - 1);
    expect(command).not.toHaveBeenCalled();
    advance(1);
    await Promise.resolve();
    await Promise.resolve();
    expect(command).toHaveBeenCalledWith('.reconnect');
    advance(RECONNECT_INTERVAL);
    await Promise.resolve();
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
  });

  it('keeps waiting while heartbeats are arriving, even if the player is AFK', () => {
    for (let i = 0; i < 10; i++) {
      store.dispatch(pingSoft({ afk: true }));
      advance(RECONNECT_INTERVAL);
    }
    expect(command).not.toHaveBeenCalled();

    advance(CONNECTION_LOST_AFTER);
    expect(command).toHaveBeenCalledTimes(1);
  });

  it('skips retries on an intentional disconnect even after a final heartbeat', () => {
    store.dispatch(intentionalDisconnect());
    store.dispatch(pingSoft({ afk: true }));
    advance(CONNECTION_LOST_AFTER);
    advance(RECONNECT_INTERVAL);
    expect(store.getState().game.connectionLostAt).toBeTruthy();
    expect(store.getState().game.reconnecting).toBe(false);
    expect(command).not.toHaveBeenCalled();
  });

  it('stops pending retries when an intentional disconnect arrives', () => {
    advance(CONNECTION_LOST_AFTER);
    expect(command).toHaveBeenCalledTimes(1);
    store.dispatch(intentionalDisconnect());
    advance(RECONNECT_INTERVAL);
    expect(store.getState().game.reconnecting).toBe(false);
    expect(command).toHaveBeenCalledTimes(1);
  });

  it('limits a silent unexpected outage to attempts at 45 and 120 seconds', async () => {
    winget.mockResolvedValue('server:1234');
    advance(45000);
    expect(store.getState().game.waitingForRound).toBe(false);
    expect(command).toHaveBeenCalledTimes(1);
    advance(15000);
    await Promise.resolve();
    advance(59999);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(1);
    advance(1);
    expect(command).toHaveBeenCalledTimes(2);
    advance(15000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    winget.mockResolvedValue('');
    advance(15000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(3);
  });

  it('resets the silence clock but never rearms a spent fallback on a lone reply', async () => {
    winget.mockResolvedValue('server:0');
    advance(45000);
    advance(55000);
    store.dispatch(pingSuccess({ id: 1, sentAt: now }));
    tick();
    advance(119999);
    await Promise.resolve();
    expect(store.getState().game.waitingForRound).toBe(false);
    expect(store.getState().game.reconnecting).toBe(true);
    expect(command).toHaveBeenCalledTimes(1);
    advance(1);
    expect(command).toHaveBeenCalledTimes(2);
    store.dispatch(pingSoft({ afk: false }));
    tick();
    advance(120000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    advance(305000);
    expect(store.getState().game.reconnecting).toBe(false);
  });

  it('spaces the extra attempt after a delayed confirmed disconnect', async () => {
    advance(45000);
    advance(70000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    winget.mockResolvedValue('server:1234');
    advance(5000);
    expect(command).toHaveBeenCalledTimes(2);
    advance(10000);
    expect(command).toHaveBeenCalledTimes(3);
  });

  it('invalidates an unexpected outage check on manual reconnect', async () => {
    advance(45000);
    advance(15000);
    store.dispatch(manualReconnect());
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    winget.mockResolvedValue('server:1234');
    advance(60000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
  });

  it('cancels an in-flight outage check and honors a late restart notice', async () => {
    advance(45000);
    advance(15000);
    expect(winget).toHaveBeenCalledTimes(1);
    advance(1000);
    store.dispatch(roundRestarted());
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(1);
    winget.mockResolvedValue('server:1234');
    advance(59999);
    expect(winget).toHaveBeenCalledTimes(1);
    advance(1);
    await Promise.resolve();
    expect(winget).toHaveBeenCalledTimes(2);
    advance(59999);
    expect(command).toHaveBeenCalledTimes(1);
    advance(1);
    expect(command).toHaveBeenCalledTimes(2);
    advance(464000);
    expect(store.getState().game.reconnecting).toBe(false);
  });

  it('preserves manual suppression and the outage cutoff through a late notice', async () => {
    winget.mockResolvedValue('server:1234');
    advance(45000);
    store.dispatch(manualReconnect());
    store.dispatch(pingSuccess({ id: 1, sentAt: now }));
    tick();
    store.dispatch(roundRestarted());
    advance(120000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    advance(480000);
    expect(store.getState().game.reconnecting).toBe(false);
    expect(store.getState().game.connectionLostAt).toBe(
      now - RECONNECT_TIMEOUT,
    );
  });

  it('stops on a recovered connection and starts fresh on the next loss', () => {
    advance(CONNECTION_LOST_AFTER);
    expect(command).toHaveBeenCalledTimes(1);
    store.dispatch(pingSoft({ afk: false }));
    advance(3000);
    store.dispatch(pingSoft({ afk: false }));
    tick();
    expect(store.getState().game.connectionLostAt).toBeNull();
    expect(store.getState().game.reconnecting).toBe(false);
    advance(RECONNECT_INTERVAL);
    expect(command).toHaveBeenCalledTimes(1);
    advance(CONNECTION_LOST_AFTER - RECONNECT_INTERVAL);
    expect(command).toHaveBeenCalledTimes(2);
  });

  for (const mode of ['local', 'missing', 'failed', 'hung']) {
    it(
      'forces one retry for ' + mode + ' URL checks during a long restart',
      async () => {
        winget.mockImplementation(() => {
          if (mode === 'local') return Promise.resolve('127.0.0.1:0');
          if (mode === 'hung') return new Promise(() => {});
          if (mode === 'failed') return Promise.reject(new Error('no status'));
          return Promise.resolve(undefined);
        });
        store.dispatch(roundRestarted());
        for (let i = 1; i <= 900; i++) {
          advance(1000);
          await Promise.resolve();
          if (i === 59) {
            expect(store.getState().game.waitingForRound).toBe(false);
          }
          if (i === 60) {
            expect(store.getState().game.waitingForRound).toBe(true);
          }
          if (i === 119) expect(command).not.toHaveBeenCalled();
          if (i === 120) expect(command).toHaveBeenCalledTimes(1);
        }
        expect(command).toHaveBeenCalledTimes(1);
        expect(store.getState().game.waitingForRound).toBe(true);
      },
    );
  }

  it('does not add a forced attempt to a manual or confirmed retry', async () => {
    for (const manual of [true, false]) {
      command.mockClear();
      winget.mockResolvedValue('127.0.0.1:35492');
      if (!manual) winget.mockResolvedValueOnce('');
      store.dispatch(roundRestarted());
      advance(60000);
      await Promise.resolve();
      if (manual) store.dispatch(manualReconnect());
      expect(command).toHaveBeenCalledTimes(1);
      for (let i = 0; i < 12; i++) {
        advance(RECONNECT_INTERVAL);
        await Promise.resolve();
      }
      expect(command).toHaveBeenCalledTimes(1);
      store.dispatch(pingSoft({ afk: true }));
      advance(3000);
      store.dispatch(pingSoft({ afk: true }));
      tick();
    }
  });

  for (const [event, action, expected] of [
    ['heartbeat', pingSoft({ afk: false }), 0],
    ['manual retry', manualReconnect(), 1],
    ['kick', intentionalDisconnect(), 0],
  ]) {
    it('ignores a late loss report after a ' + event, async () => {
      let resolve;
      winget.mockImplementation(
        () =>
          new Promise((done) => {
            resolve = done;
          }),
      );
      store.dispatch(roundRestarted());
      advance(RESTART_RECONNECT_DELAY);
      store.dispatch(action);
      expect(command).toHaveBeenCalledTimes(expected);
      resolve('');
      await Promise.resolve();
      advance(1000);
      expect(command).toHaveBeenCalledTimes(expected);
    });
  }

  it('keeps the ten-minute cutoff for confirmed restart outages', async () => {
    winget.mockResolvedValue('');
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY);
    await Promise.resolve();
    for (let i = 0; i < 60; i++) {
      advance(RECONNECT_INTERVAL);
      await Promise.resolve();
    }
    expect(command).toHaveBeenCalledTimes(40);
    expect(store.getState().game.reconnecting).toBe(false);
  });

  it('keeps the original retry cutoff across isolated login replies', async () => {
    winget.mockResolvedValue('');
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(1);
    advance(RECONNECT_TIMEOUT - 30000);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    store.dispatch(pingSuccess({ id: 1, sentAt: now }));
    tick();
    advance(CONNECTION_LOST_AFTER);
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(2);
    expect(store.getState().game.reconnecting).toBe(false);
    expect(store.getState().game.connectionLostAt).not.toBeNull();
  });

  it('keeps checking the URL after a single late shutdown heartbeat', async () => {
    winget.mockResolvedValue('127.0.0.1:35492');
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY - 1);
    store.dispatch(pingSoft({ afk: false }));
    advance(CONNECTION_LOST_AFTER);
    await Promise.resolve();
    expect(winget).toHaveBeenCalledTimes(1);
    expect(command).not.toHaveBeenCalled();
  });

  it('returns to ordinary outage detection after regular heartbeats resume', async () => {
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY);
    await Promise.resolve();
    store.dispatch(pingSuccess({ id: 1, sentAt: now }));
    for (let i = 0; i < 2; i++) {
      advance(3000);
      store.dispatch(pingSoft({ afk: false }));
    }
    tick();
    expect(store.getState().game.connectionLostAt).toBeNull();
    advance(CONNECTION_LOST_AFTER);
    expect(command).toHaveBeenCalledTimes(2);
    expect(winget).toHaveBeenCalledTimes(1);
  });

  it('ignores an outstanding URL reply across the forced retry', async () => {
    let resolve;
    winget.mockImplementation(
      () =>
        new Promise((done) => {
          resolve = done;
        }),
    );
    store.dispatch(roundRestarted());
    advance(119000);
    advance(1000);
    expect(command).toHaveBeenCalledTimes(1);
    resolve('');
    await Promise.resolve();
    expect(command).toHaveBeenCalledTimes(1);
    expect(store.getState().game.connectionLostAt).toBeNull();
  });

  it('respects recovery and intentional disconnects before the deadline', () => {
    store.dispatch(roundRestarted());
    advance(115000);
    store.dispatch(pingSoft({ afk: true }));
    advance(3000);
    store.dispatch(pingSoft({ afk: true }));
    advance(2000);
    expect(command).not.toHaveBeenCalled();
    expect(store.getState().game.waitingForRound).toBe(false);
    store.dispatch(roundRestarted());
    store.dispatch(intentionalDisconnect());
    advance(180000);
    expect(command).not.toHaveBeenCalled();
  });

  it('allows a new forced retry only after the next round starts', () => {
    for (let round = 1; round <= 2; round++) {
      store.dispatch(roundRestarted());
      advance(120000);
      expect(command).toHaveBeenCalledTimes(round);
      store.dispatch(pingSoft({ afk: false }));
      advance(3000);
      store.dispatch(pingSoft({ afk: false }));
      tick();
      expect(store.getState().game.waitingForRound).toBe(false);
    }
  });
});
