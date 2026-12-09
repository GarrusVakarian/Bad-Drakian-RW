/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { createAction } from 'common/redux';

export const connectionLost = createAction('game/connectionLost');
export const connectionRestored = createAction('game/connectionRestored');
export const intentionalDisconnect = createAction('game/intentionalDisconnect');
export const reconnectStopped = createAction('game/reconnectStopped');
