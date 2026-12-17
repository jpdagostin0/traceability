import { useCallback, useState } from 'react';
import { getLeaves, type MosaicNode } from 'react-mosaic-component';
import { storageKeys } from './defaults';

export type TileId = 'latex' | 'lua' | 'typeset' | 'viewport';

/** Every tile: the four with a `TileBar`, plus the Files tile. */
export type PanelId = TileId | 'files';

export const panelIds: PanelId[] = ['latex', 'lua', 'typeset', 'viewport', 'files'];

export type Layout = MosaicNode<PanelId>;

/** Sources on the left, what they produce on the right. */
export const defaultLayout: Layout = {
  type: 'split',
  direction: 'row',
  splitPercentages: [44, 56],
  children: [
    { type: 'split', direction: 'column', splitPercentages: [40, 38, 22], children: ['latex', 'lua', 'files'] },
    { type: 'split', direction: 'column', splitPercentages: [50, 50], children: ['typeset', 'viewport'] },
  ],
};

/** Whether `layout` holds each of `ids` exactly once and nothing else. */
function holdsExactly(layout: unknown, ids: readonly string[]): layout is Layout {
  try {
    const leaves = getLeaves(layout as Layout).map(String).sort();
    return leaves.join() === [...ids].sort().join();
  } catch {
    return false;
  }
}

/** A stored layout is only used if it still holds every tile exactly once. */
const isComplete = (layout: unknown): layout is Layout => holdsExactly(layout, panelIds);

/** Layouts saved before the Files tile existed get it below the Lua editor. */
function withFiles(layout: Layout): Layout {
  if (layout === 'lua') return { type: 'split', direction: 'column', splitPercentages: [65, 35], children: ['lua', 'files'] };
  if (typeof layout !== 'object' || !('children' in layout)) return layout;
  return { ...layout, children: layout.children.map(withFiles) };
}

function load(): Layout {
  try {
    const stored = JSON.parse(localStorage.getItem(storageKeys.layout) ?? 'null');
    if (isComplete(stored)) return stored;
    const tiles = panelIds.filter((id) => id !== 'files');
    return holdsExactly(stored, tiles) ? withFiles(stored) : defaultLayout;
  } catch {
    return defaultLayout;
  }
}

function save(layout: Layout | null) {
  try {
    if (layout && isComplete(layout)) localStorage.setItem(storageKeys.layout, JSON.stringify(layout));
  } catch {
    // Not persisting the layout is harmless.
  }
}

/** The mosaic layout, persisted after each finished drag or resize. */
export function useLayout() {
  const [layout, setLayout] = useState<Layout>(load);
  const change = useCallback((next: Layout | null) => {
    if (next) setLayout(next);
  }, []);
  const reset = useCallback(() => {
    setLayout(defaultLayout);
    localStorage.removeItem(storageKeys.layout);
  }, []);
  return { layout, change, release: save, reset };
}
