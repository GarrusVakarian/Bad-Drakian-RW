/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { useSelector } from '../panelStore';
import { selectGame } from './selectors';

export const useGame = () => {
  return useSelector(selectGame);
};
