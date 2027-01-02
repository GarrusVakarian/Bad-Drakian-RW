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
  useRef,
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
  type EmbeddedHosts,
  readGameBounds,
  readWindowBounds,
  recallWindowGeometry,
  resizeStartHandler,
  setWindowKey,
  startEmbeddedDrag,
  syncEmbeddedPopup,
  watchPopupWorkArea,
} from '../drag';
import { createLogger } from '../logging';
import {
  embeddedPanelHeight,
  embeddedPanelLayout,
  embeddedPanelPlacement,
  type WindowBounds,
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
  embeddedHosts: EmbeddedHosts;
  embeddedRefresh: number;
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
    embeddedHosts,
    embeddedRefresh,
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
  const lastPlacement = useRef<
    | {
        game: WindowBounds;
        width?: number;
        height?: number;
        scale?: BooleanLike;
        besideWindow?: string;
      }
    | undefined
  >(undefined);

  useEffect(() => {
    if (!embedded || suspended || !isReadyToRender) return;
    let active = true;
    const previous = lastPlacement.current;
    if (
      previous &&
      embeddedHosts &&
      previous.width === width &&
      previous.height === height &&
      previous.scale === scale &&
      previous.besideWindow === besideWindow
    ) {
      syncEmbeddedPopup(embeddedHosts, previous.game, () => active).then(
        (game) => {
          if (active && game) previous.game = game;
        },
      );
    } else {
      Byond.winset(Byond.windowId, { 'is-visible': true });
      Promise.all([
        readGameBounds(),
        besideWindow ? readWindowBounds(besideWindow) : undefined,
      ]).then(([game, anchor]) => {
        if (!active || !game) return;
        const dock = embeddedHosts?.dock ?? Byond.windowId;
        const [gameWidth, gameHeight] = game.size;
        const ratio = scale ? window.devicePixelRatio || 1 : 1;
        let panelWidth = Math.min(
          gameWidth,
          Math.round((width || DEFAULT_SIZE[0]) * ratio),
        );
        const availableHeight = embeddedPanelHeight(gameHeight);
        const panelHeight = Math.min(
          availableHeight,
          Math.round((height || DEFAULT_SIZE[1]) * ratio),
        );
        let left = Math.floor((gameWidth - panelWidth) / 2);
        if (anchor) {
          const placement = embeddedPanelPlacement(
            gameWidth,
            panelWidth,
            Math.round(DEFAULT_SIZE[0] * ratio),
            anchor.pos[0] - game.pos[0],
            anchor.size[0],
          );
          left = placement.left;
          panelWidth = placement.width;
        }
        const top = Math.min(
          Math.floor((gameHeight - panelHeight) / 2),
          availableHeight - panelHeight,
        );
        const placement = embeddedPanelLayout(
          { pos: [left, top], size: [panelWidth, panelHeight] },
          game,
        );
        Byond.winset(dock, { ...placement.dock, size: placement.popup.size });
        if (embeddedHosts) {
          Byond.winset(embeddedHosts.popup, placement.popup);
          if (!previous) {
            Byond.command(
              `.winset "input.focus=true ? ${dock}.is-visible=true : ${embeddedHosts.float}"`,
            );
          }
          lastPlacement.current = { game, width, height, scale, besideWindow };
        }
      });
    }
    return () => {
      active = false;
    };
  }, [
    embedded,
    suspended,
    isReadyToRender,
    embeddedHosts,
    embeddedRefresh,
    width,
    height,
    scale,
    besideWindow,
  ]);

  const waitForGeometry = waitsForWindowGeometry(config.interface?.name);
  const gallerySession = waitForGeometry ? windowSession : undefined;
  const galleryKey = waitForGeometry ? config.window.key : undefined;

  useEffect(() => {
    if (!embedded && !suspended && isReadyToRender) {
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
            ? {
                onPointerDown: (event) =>
                  startEmbeddedDrag(event, embeddedHosts),
              }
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
