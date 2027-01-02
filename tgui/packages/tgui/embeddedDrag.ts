/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { embeddedPanelLayout, type WindowBounds } from './windowWorkArea';

const GEOMETRY_READ_TIMEOUT = 1000;

export const geometryOrFallback = <T>(request: Promise<T>, fallback: T) => {
  let timeout: ReturnType<typeof setTimeout> | undefined;
  return Promise.race([
    request.catch(() => fallback),
    new Promise<T>((resolve) => {
      timeout = setTimeout(() => resolve(fallback), GEOMETRY_READ_TIMEOUT);
    }),
  ]).finally(() => clearTimeout(timeout));
};

export const readWindowBounds = async (
  id: string,
  sizeKey: 'outer-size' | 'size' = 'outer-size',
): Promise<WindowBounds | undefined> => {
  const { pos, [sizeKey]: size } =
    (await geometryOrFallback(Byond.winget(id, ['pos', sizeKey]), undefined)) ??
    {};
  if (
    Number.isFinite(pos?.x) &&
    Number.isFinite(pos?.y) &&
    size?.x > 0 &&
    size?.y > 0
  ) {
    return { pos: [pos.x, pos.y], size: [size.x, size.y] };
  }
};

export type EmbeddedHosts = {
  dock: string;
  popup: string;
  float: string;
};

// When maximized, BYOND reports the restored position in pos.
export const readGameBounds = async (): Promise<WindowBounds | undefined> => {
  const {
    'is-minimized': minimized,
    'outer-pos': outer,
    'inner-pos': inner,
    'inner-size': size,
  } = (await geometryOrFallback(
    Byond.winget('mainwindow', [
      'outer-pos',
      'inner-pos',
      'inner-size',
      'is-minimized',
    ]),
    undefined,
  )) ?? {};
  if (
    minimized === true ||
    minimized === 'true' ||
    !(size?.x > 0 && size?.y > 0)
  ) {
    return;
  }
  const left = outer?.x + inner?.x;
  const top = outer?.y + inner?.y;
  if (!Number.isFinite(left) || !Number.isFinite(top)) return;
  return { pos: [left, top], size: [size.x, size.y] };
};

// Embedded panels use game-relative coordinates and never save desktop geometry.
let embeddedDrag: AbortController | undefined;

export const syncEmbeddedPopup = async (
  hosts: EmbeddedHosts,
  previous: WindowBounds,
  isCurrent: () => boolean,
) => {
  const drag = embeddedDrag;
  if (drag && !drag.signal.aborted) return;
  const game = await readGameBounds();
  if (!game || !isCurrent() || drag !== embeddedDrag) return;
  if (
    game.pos[0] === previous.pos[0] &&
    game.pos[1] === previous.pos[1] &&
    game.size[0] === previous.size[0] &&
    game.size[1] === previous.size[1]
  ) {
    return;
  }
  const panel = await readWindowBounds(hosts.dock, 'size');
  if (!panel || !isCurrent() || drag !== embeddedDrag) return;
  Byond.winset(hosts.popup, embeddedPanelLayout(panel, game).popup);
  return game;
};

export const startEmbeddedDrag = async (
  event: React.PointerEvent<HTMLDivElement> | PointerEvent,
  target?: EmbeddedHosts | 'fixed-size',
) => {
  if (event.button !== 0 || !event.isPrimary) return;
  event.preventDefault();
  const { currentTarget: zone, pointerId, screenX, screenY } = event;
  if (!(zone instanceof HTMLElement)) return;
  zone.setPointerCapture(pointerId);
  embeddedDrag?.abort();
  const drag = new AbortController();
  embeddedDrag = drag;
  const ratio = window.devicePixelRatio || 1;

  // A quick drag can finish before BYOND replies. Keep its last position.
  let latest: PointerEvent | undefined;
  let apply: ((pointer: PointerEvent) => void) | undefined;
  const track = (pointer: PointerEvent) => {
    if (pointer.pointerId !== pointerId) return;
    if (pointer.type !== 'pointermove') drag.abort();
    latest = pointer.type === 'lostpointercapture' ? undefined : pointer;
    if (latest) apply?.(latest);
  };
  const options = { signal: drag.signal };
  zone.addEventListener('pointermove', track, options);
  zone.addEventListener('pointerup', track, options);
  zone.addEventListener('lostpointercapture', track, options);

  const hosts = target === 'fixed-size' ? undefined : target;
  const dock = hosts?.dock ?? Byond.windowId;
  const [panel, game] = await Promise.all([
    readWindowBounds(dock, 'size'),
    readGameBounds(),
  ]);
  if (!game || !panel) return;

  let previous = panel.pos.join(',');
  apply = (pointer) => {
    if (drag !== embeddedDrag || !zone.isConnected) return;
    const delta: [number, number] = [
      pointer.screenX - screenX,
      pointer.screenY - screenY,
    ];
    const next = embeddedPanelLayout(panel, game, delta, ratio);
    if (next.dock.pos !== previous) {
      previous = next.dock.pos;
      if (target === 'fixed-size') next.dock.anchor2 = next.dock.anchor1;
      Byond.winset(dock, next.dock);
      if (hosts) Byond.winset(hosts.popup, { pos: next.popup.pos });
    }
    // Reparenting mid-drag can break pointer capture.
    if (hosts && pointer.type === 'pointerup') {
      Byond.winset(hosts.popup, next.popup);
      Byond.command(`.winset "${dock}.is-visible=true ? ${hosts.float}"`);
    }
  };
  if (latest) apply(latest);
};
