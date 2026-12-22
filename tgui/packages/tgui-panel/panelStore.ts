// BD chat keeps its persisted history, reconnect and stat-panel middleware.
// The main TGUI windows use the new Jotai backend independently.
import { loadStyleSheet } from 'common/assets';
import {
  applyMiddleware,
  createStore,
  type Middleware,
  type Reducer,
  type Store,
} from 'common/redux';
import { handleLoadAssets } from 'tgui/events/handlers/assets';
import { createStackAugmentor } from 'tgui/stack';

let globalStore: Store;

export function setGlobalStore(store: Store) {
  globalStore = store;
}

export const useDispatch = () => globalStore.dispatch;
export const useSelector = (selector: (state: any) => any) =>
  selector(globalStore?.getState());

const panelEvents: Middleware = () => (next) => (action: any) => {
  switch (action.type) {
    case 'update':
      return globalStore.dispatch({ type: 'backend/update', payload: action.payload });
    case 'asset/stylesheet':
      return loadStyleSheet(action.payload);
    case 'asset/mappings':
      return handleLoadAssets(action.payload);
    default:
      return next(action);
  }
};

export function configureStore(options: {
  reducer: Reducer;
  middleware: { pre: Middleware[] };
}) {
  window.__augmentStack__ = createStackAugmentor();
  return createStore(
    options.reducer,
    applyMiddleware(...options.middleware.pre, panelEvents),
  );
}
