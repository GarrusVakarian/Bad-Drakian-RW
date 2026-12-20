import {
  type CSSProperties,
  Fragment,
  type ReactNode,
  useEffect,
  useRef,
} from 'react';

import {
  FONT_BODY,
  INK_FAINT,
  INK_SOFT,
  pageStyle,
  PARCHMENT_SHADOW,
  SEAL_AMBER,
  SERIF,
  tocLinkStyle,
} from './parchment';

export const RAIL_PINNED = '__pinned__';
export const RAIL_ALL = '__all__';

export type RailNode = {
  key: string;
  label: string;
  count: number;
  title?: string;
  heading?: string;
};

export const recipeGroupHeaderStyle: CSSProperties = {
  fontFamily: SERIF,
  fontSize: FONT_BODY,
  fontWeight: 'bold',
  color: SEAL_AMBER,
  borderBottom: `1px solid ${INK_FAINT}`,
  padding: '2px 4px',
  margin: '8px 0 2px 0',
};

export const recipeEmptyStyle: CSSProperties = {
  color: INK_SOFT,
  textAlign: 'center',
  padding: '16px 0',
};

const RailRow = (props: {
  node: RailNode;
  active: boolean;
  onSelect: (key: string) => void;
}) => {
  const { node, active, onSelect } = props;
  return (
    <button
      type="button"
      className="toc-link"
      style={{
        ...tocLinkStyle(active),
        display: 'flex',
        fontSize: FONT_BODY,
        padding: '4px 8px',
      }}
      aria-pressed={active}
      title={node.title}
      onClick={() => onSelect(node.key)}
    >
      <span style={{ flex: 1 }}>{node.label}</span>
      <span style={{ color: INK_FAINT, marginLeft: '6px' }}>{node.count}</span>
    </button>
  );
};

export const RecipeRail = (props: {
  nodes: RailNode[];
  selected: string | null;
  onSelect: (key: string) => void;
}) => {
  const { nodes, selected, onSelect } = props;
  return (
    <>
      {nodes.map((node) => (
        <Fragment key={node.key}>
          {node.heading && (
            <div style={recipeGroupHeaderStyle}>{node.heading}</div>
          )}
          <RailRow
            node={node}
            active={node.key === selected}
            onSelect={onSelect}
          />
        </Fragment>
      ))}
    </>
  );
};

export const RecipeRailLayout = (props: {
  header: ReactNode;
  rail: ReactNode;
  scrollKey?: string;
  children: ReactNode;
}) => {
  const listRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (listRef.current) {
      listRef.current.scrollTop = 0;
    }
  }, [props.scrollKey]);

  return (
    <div
      style={{
        ...pageStyle,
        height: '100%',
        boxSizing: 'border-box',
        padding: '8px 12px',
        display: 'flex',
        flexDirection: 'column',
      }}
    >
      <div
        style={{
          flexShrink: 0,
          display: 'flex',
          alignItems: 'center',
          gap: '8px',
          marginBottom: '8px',
        }}
      >
        {props.header}
      </div>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: '10px' }}>
        <div
          style={{
            flex: '0 1 180px',
            minWidth: '110px',
            overflowY: 'auto',
            borderRight: `1px solid ${PARCHMENT_SHADOW}`,
            paddingRight: '6px',
          }}
        >
          {props.rail}
        </div>
        <div
          ref={listRef}
          tabIndex={0}
          style={{ flex: 1, minWidth: 0, overflowY: 'auto' }}
        >
          {props.children}
        </div>
      </div>
    </div>
  );
};
