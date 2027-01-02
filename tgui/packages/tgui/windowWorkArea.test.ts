import { describe, expect, test } from 'bun:test';

import {
  embeddedPanelPlacement,
  embeddedPanelLayout,
  fitWindowToWorkArea,
  popupWindowSize,
  readWorkArea,
  type WindowBounds,
} from './windowWorkArea';

describe('embedded panel placement', () => {
  test('avoids the lobby on either side and keeps unobstructed panels centered', () => {
    const place = (left: number) =>
      embeddedPanelPlacement(1920, 520, 400, left, 346);
    expect(place(787)).toEqual({ left: 1133, width: 520 });
    expect(place(1090)).toEqual({ left: 570, width: 520 });
    expect(place(20)).toEqual({ left: 700, width: 520 });
  });

  test('shrinks to fit when possible and stays inside a narrow game window', () => {
    expect(embeddedPanelPlacement(1280, 520, 400, 467, 346)).toEqual({
      left: 813,
      width: 467,
    });
    expect(embeddedPanelPlacement(960, 520, 400, 315, 346)).toEqual({
      left: 560,
      width: 400,
    });
    expect(embeddedPanelPlacement(960, 520, 400, 307, 346)).toEqual({
      left: 560,
      width: 400,
    });
  });
});

describe('embedded panel dragging', () => {
  const panel: WindowBounds = { pos: [1133, 215], size: [520, 650] };
  const embeddedPanelPosition = (
    bounds: WindowBounds,
    size: WindowBounds['size'],
    delta?: WindowBounds['pos'],
    ratio?: number,
  ) => embeddedPanelLayout(bounds, { pos: [0, 0], size }, delta, ratio).dock;

  test('projects the dragged dock onto the game monitor, including negative coordinates', () => {
    const game: WindowBounds = { pos: [-1920, 50], size: [1920, 1080] };
    const moved = embeddedPanelLayout(panel, game, [-81, 40], 1.25);
    expect(moved.dock.pos).toBe('1032,265');
    expect(moved.popup).toEqual({ pos: '-888,315', size: '520x650' });
  });

  test('fits the popup above chat after moving and shrinking the game', () => {
    const game: WindowBounds = { pos: [200, 80], size: [480, 600] };
    expect(embeddedPanelLayout(panel, game).popup).toEqual({
      pos: '200,80',
      size: '480x565',
    });
  });

  test('moves relative to the lobby placement at the current display scale', () => {
    expect(
      embeddedPanelPosition(panel, [1920, 1080], [-81, 40], 1.25).pos,
    ).toBe('1032,265');
  });

  test('keeps the ballot inside the game and above the chat input', () => {
    expect(embeddedPanelPosition(panel, [1920, 1080], [900, 900], 1).pos).toBe(
      '1400,395',
    );
    expect(
      embeddedPanelPosition(panel, [1920, 1080], [-2000, -500], 1).pos,
    ).toBe('0,0');
  });

  test('anchors both corners above chat when the game resizes', () => {
    const game: [number, number] = [1280, 1050];
    const size: WindowBounds['size'] = [650, 813];
    expect(embeddedPanelPosition({ pos: [315, 202], size }, game)).toEqual({
      pos: '315,202',
      anchor1: '25,20',
      anchor2: '75,100',
    });
    expect(embeddedPanelPosition({ pos: [630, 0], size }, game)).toEqual({
      pos: '630,0',
      anchor1: '49,0',
      anchor2: '100,80',
    });
  });

  test('keeps the title bar reachable if the game shrinks below the panel size', () => {
    expect(embeddedPanelPosition(panel, [480, 600], [10, 10], 1).pos).toBe(
      '0,0',
    );
  });
});

describe('popup work area', () => {
  test('recovers stretched and fullscreen legacy popups and preserves manual sizes', () => {
    const restoredSize = (size: WindowBounds['size'], version?: number) =>
      popupWindowSize(
        {
          popupBoundsVersion: version,
          popupBounds: { pos: [12, 11], size },
          size: [900, 520],
        },
        [760, 520],
        [16, 39],
        {
          origin: [0, 0],
          size: [1540, 860],
        },
      ).size;
    expect(restoredSize([1470, 420])).toEqual([776, 559]);
    expect(restoredSize([1540, 860])).toEqual([776, 559]);
    expect(restoredSize([832, 612])).toEqual([832, 612]);
    expect(restoredSize([1470, 420], 1)).toEqual([1470, 420]);
    expect(restoredSize([1540, 860], 1)).toEqual([1540, 860]);
  });

  test('uses the next draft height until a player resizes the popup', () => {
    const oldBounds: WindowBounds = { pos: [23, 31], size: [776, 559] };
    const restore = (automatic: boolean) =>
      popupWindowSize(
        {
          popupBounds: oldBounds,
          popupBoundsVersion: 1,
          popupAutomaticSize: automatic,
          size: [760, 520],
        },
        [760, 425],
        [16, 39],
        { origin: [0, 0], size: [1540, 860] },
      );
    expect(restore(true)).toEqual({ size: [776, 464], automatic: true });
    expect(restore(false)).toEqual({ size: [776, 559], automatic: false });
  });

  test('preserves valid bounds on a secondary monitor with a negative origin', () => {
    const saved: WindowBounds = { pos: [-1450, -130], size: [800, 600] };
    expect(
      fitWindowToWorkArea(saved, { origin: [-1920, -160], size: [1920, 1040] }),
    ).toEqual(saved);
  });

  test('shrinks an oversized outer window and moves an offscreen origin', () => {
    expect(
      fitWindowToWorkArea(
        { pos: [2600, -200], size: [1500, 900] },
        { origin: [40, 24], size: [1240, 776] },
      ),
    ).toEqual({ pos: [40, 24], size: [1240, 776] });
  });

  test('moves an offscreen window without changing a size that fits', () => {
    expect(
      fitWindowToWorkArea(
        { pos: [2600, 900], size: [600, 500] },
        { origin: [0, 0], size: [1280, 800] },
      ),
    ).toEqual({ pos: [680, 300], size: [600, 500] });
  });

  test('converts browser dimensions in the current monitor scale', () => {
    const screen = {
      availLeft: -1280,
      availTop: 24,
      availWidth: 1280,
      availHeight: 696,
    };
    expect(readWorkArea(screen, 1.5, [-1000, 40], [-1500, 60])).toEqual({
      origin: [-1920, 36],
      size: [1920, 1044],
    });
  });

  test('limits size without guessing an unavailable work-area origin', () => {
    const screen = { availWidth: 900, availHeight: 800 };
    expect(
      fitWindowToWorkArea(
        { pos: [-1600, -200], size: [1200, 600] },
        readWorkArea(screen, 1, [-1600, -200], [-1600, -200]),
      ),
    ).toEqual({ pos: [-1600, -200], size: [900, 600] });
  });
});
