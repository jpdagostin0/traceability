import { useCallback, useState } from 'react';
import { createRemoveUpdate, getLeaves, updateTree, type MosaicNode, type MosaicPath } from 'react-mosaic-component';
import { storageKeys } from './defaults';

/** A workspace tile; the ids are stored in saved layouts, so they never change. */
export type PanelId = 'latex' | 'lua' | 'typeset' | 'viewport' | 'console' | 'files' | 'timeline';

/** Every tile, in the order the Windows menu lists them. */
export const panelIds: PanelId[] = ['latex', 'lua', 'typeset', 'viewport', 'console', 'files', 'timeline'];

/** The tile arrangement, as react-mosaic stores it; it holds the shown tiles only. */
export type Layout = MosaicNode<PanelId>;

/** Sources on the left, what they produce on the right; the other tiles start hidden. */
export const defaultLayout: Layout = {
  type: 'split',
  direction: 'row',
  splitPercentages: [44, 56],
  children: [
    { type: 'split', direction: 'column', splitPercentages: [55, 45], children: ['latex', 'lua'] },
    { type: 'split', direction: 'column', splitPercentages: [50, 50], children: ['typeset', 'viewport'] },
  ],
};

/**
 * Version of the stored layout. Version 1 was the bare tree, and tiles it
 * lacked were added back on load; version 2 wraps the tree, and a tile it
 * lacks is hidden. Version 1 trees are read as they are, so their missing
 * tiles stay hidden too.
 */
const layoutVersion = 2;

interface StoredLayout {
  version: typeof layoutVersion;
  layout: Layout;
}

type Side = 'above' | 'below' | 'left' | 'right';

/** Where a shown tile goes: beside the first of these anchors that is shown, taking `share` percent. */
const placements: Record<PanelId, { anchor: PanelId; side: Side; share: number }[]> = {
  latex: [
    { anchor: 'lua', side: 'above', share: 55 },
    { anchor: 'typeset', side: 'left', share: 44 },
    { anchor: 'viewport', side: 'left', share: 44 },
  ],
  lua: [
    { anchor: 'latex', side: 'below', share: 45 },
    { anchor: 'viewport', side: 'left', share: 44 },
    { anchor: 'typeset', side: 'left', share: 44 },
  ],
  typeset: [
    { anchor: 'viewport', side: 'above', share: 50 },
    { anchor: 'latex', side: 'right', share: 56 },
    { anchor: 'lua', side: 'right', share: 56 },
  ],
  viewport: [
    { anchor: 'typeset', side: 'below', share: 50 },
    { anchor: 'lua', side: 'right', share: 56 },
    { anchor: 'latex', side: 'right', share: 56 },
  ],
  console: [
    { anchor: 'files', side: 'above', share: 50 },
    { anchor: 'lua', side: 'below', share: 30 },
    { anchor: 'latex', side: 'below', share: 30 },
  ],
  files: [
    { anchor: 'console', side: 'below', share: 50 },
    { anchor: 'lua', side: 'below', share: 30 },
    { anchor: 'latex', side: 'below', share: 30 },
  ],
  timeline: [
    { anchor: 'viewport', side: 'below', share: 30 },
    { anchor: 'typeset', side: 'below', share: 30 },
  ],
};

function leaves(layout: unknown): string[] | null {
  try {
    return getLeaves(layout as Layout).map(String);
  } catch {
    return null;
  }
}

/** Whether `layout` is a tree of known tiles, each at most once. */
function isLayout(layout: unknown): layout is Layout {
  const ids = leaves(layout);
  return !!ids && ids.length > 0 && new Set(ids).size === ids.length && ids.every((id) => (panelIds as string[]).includes(id));
}

/** The tiles `layout` shows. */
export function shownPanels(layout: Layout): PanelId[] {
  return getLeaves(layout);
}

/** A stored layout of either version; null when it is unusable. */
export function migrate(stored: unknown): Layout | null {
  const tree = stored && typeof stored === 'object' && 'version' in stored ? (stored as Partial<StoredLayout>).layout : stored;
  return isLayout(tree) ? tree : null;
}

function pathTo(layout: Layout, id: PanelId, path: MosaicPath = []): MosaicPath | null {
  if (layout === id) return path;
  if (typeof layout !== 'object' || !('children' in layout)) return null;
  for (const [i, child] of layout.children.entries()) {
    const found = pathTo(child, id, [...path, i]);
    if (found) return found;
  }
  return null;
}

/** `layout` without the tile `id`; null when it would leave no tile. */
export function hidePanel(layout: Layout, id: PanelId): Layout | null {
  const path = pathTo(layout, id);
  if (!path) return layout;
  if (path.length === 0) return null;
  return updateTree(layout, [createRemoveUpdate(layout, path)]);
}

/** Splits the leaf `anchor` so `id` sits on `side` of it with `share` percent. */
function insertBeside(layout: Layout, anchor: PanelId, id: PanelId, side: Side, share: number): Layout {
  if (layout === anchor) {
    const first = side === 'above' || side === 'left';
    return {
      type: 'split',
      direction: side === 'above' || side === 'below' ? 'column' : 'row',
      splitPercentages: first ? [share, 100 - share] : [100 - share, share],
      children: first ? [id, anchor] : [anchor, id],
    };
  }
  if (typeof layout !== 'object' || !('children' in layout)) return layout;
  return { ...layout, children: layout.children.map((child) => insertBeside(child, anchor, id, side, share)) };
}

/** `layout` with the tile `id` shown beside its usual neighbour, or along the bottom when none is shown. */
export function showPanel(layout: Layout | null, id: PanelId): Layout {
  if (!layout) return id;
  const shown = shownPanels(layout);
  if (shown.includes(id)) return layout;
  const place = placements[id].find((p) => shown.includes(p.anchor));
  if (place) return insertBeside(layout, place.anchor, id, place.side, place.share);
  return { type: 'split', direction: 'column', splitPercentages: [75, 25], children: [layout, id] };
}

function load(): Layout {
  try {
    return migrate(JSON.parse(localStorage.getItem(storageKeys.layout) ?? 'null')) ?? defaultLayout;
  } catch {
    return defaultLayout;
  }
}

function save(layout: Layout | null) {
  try {
    if (layout && isLayout(layout)) {
      const stored: StoredLayout = { version: layoutVersion, layout };
      localStorage.setItem(storageKeys.layout, JSON.stringify(stored));
    }
  } catch {
    // Not persisting the layout is harmless.
  }
}

/** The mosaic layout, persisted after each finished drag or resize and each shown or hidden tile. */
export function useLayout() {
  const [layout, setLayout] = useState<Layout>(load);
  const change = useCallback((next: Layout | null) => {
    if (next) setLayout(next);
  }, []);
  const reset = useCallback(() => {
    setLayout(defaultLayout);
    localStorage.removeItem(storageKeys.layout);
  }, []);
  const toggle = useCallback((id: PanelId) => {
    setLayout((current) => {
      const next = shownPanels(current).includes(id) ? hidePanel(current, id) : showPanel(current, id);
      // The last tile stays: an empty workspace has no way back but the menu.
      if (!next) return current;
      save(next);
      return next;
    });
  }, []);
  return { layout, change, release: save, reset, toggle };
}
