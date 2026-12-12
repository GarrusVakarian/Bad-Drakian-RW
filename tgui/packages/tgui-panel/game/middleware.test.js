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
import { intentionalDisconnect, roundRestarted } from './actions';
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

  it('retries an unexpected disconnect every 15 seconds for 10 minutes', () => {
    advance(CONNECTION_LOST_AFTER - 1);
    expect(command).not.toHaveBeenCalled();
    advance(1);
    expect(command).toHaveBeenCalledWith('.reconnect');
    expect(store.getState().game.reconnecting).toBe(true);

    advance(RECONNECT_INTERVAL - 1);
    expect(command).toHaveBeenCalledTimes(1);
    advance(1);
    expect(command).toHaveBeenCalledTimes(2);

    for (
      let elapsed = 2 * RECONNECT_INTERVAL;
      elapsed < RECONNECT_TIMEOUT;
      elapsed += RECONNECT_INTERVAL
    ) {
      advance(RECONNECT_INTERVAL);
    }
    expect(command).toHaveBeenCalledTimes(40);
    advance(RECONNECT_INTERVAL);
    advance(RECONNECT_INTERVAL);
    expect(command).toHaveBeenCalledTimes(40);
    expect(store.getState().game.reconnecting).toBe(false);
  });

  it('gives a normal restart time to reconnect before retrying', () => {
    store.dispatch(roundRestarted());
    advance(CONNECTION_LOST_AFTER);
    expect(command).not.toHaveBeenCalled();
    advance(RESTART_RECONNECT_DELAY - CONNECTION_LOST_AFTER - 1);
    store.dispatch(pingSoft({ afk: false }));
    advance(1);
    expect(command).not.toHaveBeenCalled();
    advance(CONNECTION_LOST_AFTER - 1);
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

  it('protects a slow startup and starts retrying if the connection later closes', async () => {
    winget.mockResolvedValue('127.0.0.1:35492');
    store.dispatch(roundRestarted());
    advance(RESTART_RECONNECT_DELAY);
    await Promise.resolve();
    for (
      let elapsed = 0;
      elapsed < RECONNECT_TIMEOUT;
      elapsed += RECONNECT_INTERVAL
    ) {
      advance(RECONNECT_INTERVAL);
      await Promise.resolve();
    }
    expect(command).not.toHaveBeenCalled();
    expect(store.getState().game.connectionLostAt).toBeNull();

    winget.mockResolvedValue('');
    advance(RECONNECT_INTERVAL);
    await Promise.resolve();
    expect(command).toHaveBeenCalledWith('.reconnect');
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

  it('stops on a recovered connection and starts fresh on the next loss', () => {
    advance(CONNECTION_LOST_AFTER);
    expect(command).toHaveBeenCalledTimes(1);
    store.dispatch(pingSoft({ afk: false }));
    tick();
    expect(store.getState().game.connectionLostAt).toBeNull();
    expect(store.getState().game.reconnecting).toBe(false);
    advance(RECONNECT_INTERVAL);
    expect(command).toHaveBeenCalledTimes(1);
    advance(CONNECTION_LOST_AFTER - RECONNECT_INTERVAL);
    expect(command).toHaveBeenCalledTimes(2);
  });
});
