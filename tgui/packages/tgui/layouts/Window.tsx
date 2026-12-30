/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import {
  type ComponentProps,
  type PropsWithChildren,
  type ReactNode,
  useEffect,
  useLayoutEffect,
  useState,
} from 'react';
import type { Box } from 'tgui-core/components';
import { UI_DISABLED, UI_INTERACTIVE } from 'tgui-core/constants';
import { type BooleanLike, classes } from 'tgui-core/react';
import { decodeHtmlEntities } from 'tgui-core/string';

import {
  backendSuspendStart,
  backendWindowGeometryReady,
  globalStore,
  selectBackend,
  useBackend,
  waitsForWindowGeometry,
} from '../backend';
import { useDebug } from '../debug/hooks';
import {
  dragStartHandler,
  readWindowBounds,
  recallWindowGeometry,
  resizeStartHandler,
  setWindowKey,
  startEmbeddedDrag,
  watchPopupWorkArea,
} from '../drag';
import { createLogger } from '../logging';
import {
  embeddedPanelHeight,
  embeddedPanelPlacement,
  embeddedPanelPosition,
} from '../windowWorkArea';
import { Layout } from './Layout';
import { TitleBar } from './TitleBar';

const logger = createLogger('Window');
const DEFAULT_SIZE: [number, number] = [400, 600];

type Props = Partial<{
  buttons: ReactNode;
  canClose: BooleanLike;
  fitWorkArea: boolean;
  /** Window to avoid when fitting a native popup or placing an embedded panel. */
  besideWindow: string;
  height: number;
  onBeforeClose: () => void;
  theme: string;
  title: string;
  width: number;
}> &
  PropsWithChildren;

export const Window = (props: Props) => {
  const {
    canClose = true,
    fitWorkArea,
    besideWindow,
    theme,
    title,
    children,
    buttons,
    width,
    height,
    onBeforeClose,
  } = props;

  const { config, suspended, windowSession } = useBackend();
  const { debugLayout = false } = useDebug();
  const [isReadyToRender, setIsReadyToRender] = useState(false);

  // We need to set the window to be invisible before we can set its geometry
  // Otherwise, we get a flicker effect when the window is first rendered
  useLayoutEffect(() => {
    Byond.winset(Byond.windowId, {
      'is-visible': false,
    });
    setIsReadyToRender(true);
  }, []);

  const { scale, embedded } = config.window;
  const waitForGeometry = waitsForWindowGeometry(config.interface?.name);
  const gallerySession = waitForGeometry ? windowSession : undefined;
  const galleryKey = waitForGeometry ? config.window.key : undefined;

  useEffect(() => {
    if (!suspended && isReadyToRender) {
      if (embedded) {
        // Skin controls use coordinates relative to the game, not the desktop.
        Byond.winset(Byond.windowId, { 'is-visible': true });
        let mounted = true;
        const gameSize = Byond.winget('mainwindow', 'inner-size');
        Promise.all([
          gameSize.catch(() => undefined),
          besideWindow ? readWindowBounds(besideWindow) : undefined,
          besideWindow
            ? Byond.winget(Byond.windowId, 'pos').catch(() => undefined)
            : undefined,
        ]).then(([bounds, anchor, panelPos]) => {
          if (!mounted || !(bounds?.x > 0 && bounds?.y > 0)) {
            return;
          }
          const ratio = scale ? window.devicePixelRatio || 1 : 1;
          let panelWidth = Math.min(
            bounds.x,
            Math.round((width || DEFAULT_SIZE[0]) * ratio),
          );
          const availableHeight = embeddedPanelHeight(bounds.y);
          const panelHeight = Math.min(
            availableHeight,
            Math.round((height || DEFAULT_SIZE[1]) * ratio),
          );
          let left = Math.floor((bounds.x - panelWidth) / 2);
          if (anchor && Number.isFinite(panelPos?.x)) {
            // Maximized windows report their restored pos. Use the browser's actual screen position.
            const gameLeft =
              Math.round(window.screenLeft * (window.devicePixelRatio || 1)) -
              panelPos.x;
            const placement = embeddedPanelPlacement(
              bounds.x,
              panelWidth,
              Math.round(DEFAULT_SIZE[0] * ratio),
              anchor.pos[0] - gameLeft,
              anchor.size[0],
            );
            left = placement.left;
            panelWidth = placement.width;
          }
          const top = Math.min(
            Math.floor((bounds.y - panelHeight) / 2),
            availableHeight - panelHeight,
          );
          Byond.winset(Byond.windowId, {
            size: `${panelWidth}x${panelHeight}`,
            ...embeddedPanelPosition(
              { pos: [left, top], size: [panelWidth, panelHeight] },
              [bounds.x, bounds.y],
            ),
          });
        });
        return () => {
          mounted = false;
        };
      }
      Byond.winset(Byond.windowId, {
        'can-close': Boolean(canClose),
      });
      logger.log('mounting');
      const options = {
        ...config.window,
        size: DEFAULT_SIZE,
      };
      if (width && height) {
        options.size = [width, height];
      }
      if (config.window?.key) {
        setWindowKey(config.window.key);
      }
      let active = true;
      let stopWatchingWorkArea: (() => void) | undefined;
      let revealTimer: ReturnType<typeof setTimeout> | undefined;
      const isCurrent = () => {
        const current = selectBackend(globalStore.getState());
        return (
          active &&
          !current.suspended &&
          !current.suspending &&
          current.windowSession === windowSession &&
          current.config.window?.key === config.window?.key &&
          current.config.interface?.name === config.interface?.name
        );
      };
      const geometry = recallWindowGeometry(options, {
        fitWorkArea,
        besideWindow,
        isCurrent,
        useFallback: waitForGeometry,
      });
      if (waitForGeometry) {
        geometry
          .catch((error) =>
            logger.log('Window geometry could not be restored', error),
          )
          .then((opening) => {
            if (isCurrent()) {
              revealTimer = setTimeout(() => {
                if (isCurrent()) {
                  globalStore.dispatch(backendWindowGeometryReady());
                  if (fitWorkArea) {
                    stopWatchingWorkArea = watchPopupWorkArea(
                      isCurrent,
                      opening,
                    );
                  }
                }
              });
            }
          });
      } else {
        Byond.winset(Byond.windowId, {
          'is-visible': true,
        });
        logger.log('set to visible');
      }

      return () => {
        active = false;
        clearTimeout(revealTimer);
        stopWatchingWorkArea?.();
        logger.log('unmounting');
      };
    }
  }, [
    isReadyToRender,
    width,
    height,
    scale,
    embedded,
    waitForGeometry,
    gallerySession,
    galleryKey,
    fitWorkArea,
    besideWindow,
  ]);

  const dispatch = globalStore.dispatch;
  const fancy = config.window?.fancy;

  // Determine when to show dimmer
  const showDimmer =
    config.user &&
    (config.user.observer
      ? config.status < UI_DISABLED
      : config.status < UI_INTERACTIVE);
  return suspended ? null : (
    <Layout className="Window" theme={theme || config.window?.theme}>
      <TitleBar
        title={title || decodeHtmlEntities(config.title)}
        status={config.status}
        fancy={fancy}
        dragHandlers={
          embedded
            ? { onPointerDown: startEmbeddedDrag }
            : { onMouseDown: dragStartHandler }
        }
        onClose={() => {
          logger.log('pressed close');
          onBeforeClose?.();
          dispatch(backendSuspendStart());
        }}
        canClose={canClose}
      >
        {buttons}
      </TitleBar>
      <div className={classes(['Window__rest', debugLayout && 'debug-layout'])}>
        {!suspended && children}
        {showDimmer && <div className="Window__dimmer" />}
      </div>
      {fancy && !embedded && (
        <>
          <div
            className="Window__resizeHandle__e"
            onMouseDown={resizeStartHandler(1, 0) as any}
          />
          <div
            className="Window__resizeHandle__s"
            onMouseDown={resizeStartHandler(0, 1) as any}
          />
          <div
            className="Window__resizeHandle__se"
            onMouseDown={resizeStartHandler(1, 1) as any}
          />
        </>
      )}
    </Layout>
  );
};

type ContentProps = Partial<{
  className: string;
  fitted: boolean;
  scrollable: boolean;
  vertical: boolean;
}> &
  ComponentProps<typeof Box> &
  Pick<ComponentProps<'div'>, 'onKeyDownCapture'> &
  PropsWithChildren;

const WindowContent = (props: ContentProps) => {
  const { className, fitted, children, ...rest } = props;

  return (
    <Layout.Content
      className={classes(['Window__content', className])}
      {...rest}
    >
      {(fitted && children) || (
        <div className="Window__contentPadding">{children}</div>
      )}
    </Layout.Content>
  );
};

Window.Content = WindowContent;
