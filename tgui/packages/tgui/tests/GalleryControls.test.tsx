import { expect, it, mock } from 'bun:test';
import { act } from 'react';
import { createRoot } from 'react-dom/client';

import { useMediaStatus } from '../interfaces/CharacterGallery/useMediaStatus';
import type { GalleryEffects } from '../interfaces/ExamineGallery/effects';
import { createGallerySession } from '../interfaces/ExamineGallery/gallerySession';
import { dealMainDelay } from '../interfaces/ExamineGallery/pictureChange';
import { useOpeningDeal } from '../interfaces/ExamineGallery/useOpeningDeal';

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true });

it('shows loading while a replacement Gallery image has no dimensions', () => {
  const container = document.createElement('div');
  const root = createRoot(container);
  const Fixture = ({ url }: { url: string }) => {
    const media = useMediaStatus(url, true);
    return (
      <button type="button" onClick={() => media.handleLoad(400, 600)}>
        {media.loading ? 'Loading' : media.size?.join(' x ')}
      </button>
    );
  };

  try {
    act(() => root.render(<Fixture url="before.png" />));
    act(() => container.querySelector('button')!.click());
    expect(container.textContent).toBe('400 x 600');
    act(() => root.render(<Fixture url="after.png" />));
    expect(container.textContent).toBe('Loading');
  } finally {
    act(() => root.unmount());
  }
});

it('cancels queued deal sounds when opening effects are canceled', async () => {
  const session = createGallerySession();
  const effects: GalleryEffects = {
    plain: false,
    backdrop: true,
    deal: true,
    sounds: true,
    tilt: true,
    flicker: true,
    eggs: false,
    volume: 1,
  };
  const count = 4;
  const sounds = {
    playChange: mock(),
    playDealtThumbnail: mock(),
    playDealtPicture: mock(),
  };
  const Fixture = () => {
    const opening = useOpeningDeal({
      effects,
      session,
      selected: 0,
      count,
      reading: false,
      sounds,
    });
    return (
      <button type="button" onClick={opening.cancel}>
        Cancel
      </button>
    );
  };

  const container = document.createElement('div');
  const root = createRoot(container);
  // Track the same mock sounds across the initial render and cancellation.
  try {
    act(() => root.render(<Fixture />));
    act(() => container.querySelector('button')!.click());
    await Bun.sleep(dealMainDelay(count) + 20);
    expect(sounds.playDealtThumbnail).not.toHaveBeenCalled();
    expect(sounds.playDealtPicture).not.toHaveBeenCalled();
  } finally {
    act(() => root.unmount());
  }
});
