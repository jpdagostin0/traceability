import { useCallback, useState } from 'react';
import { getLeaves, type MosaicNode } from 'react-mosaic-component';
import { storageKeys } from './defaults';

export type TileId = 'latex' | 'lua' | 'typeset' | 'viewport';

export const tileIds: TileId[] = ['latex', 'lua', 'typeset', 'viewport'];

export type Layout = MosaicNode<TileId>;

/** Sources on the left, what they produce on the right. */
export const defaultLayout: Layout = {
  type: 'split',
  direction: 'row',
  splitPercentages: [44, 56],
  children: [
    { type: 'split', direction: 'column', splitPercentages: [45, 55], children: ['latex', 'lua'] },
    { type: 'split', direction: 'column', splitPercentages: [50, 50], children: ['typeset', 'viewport'] },
  ],
};

/** A stored layout is only used if it still holds every tile exactly once. */
function isComplete(layout: unknown): layout is Layout {
  try {
    const leaves = getLeaves(layout as Layout).map(String).sort();
    return leaves.join() === [...tileIds].sort().join();
  } catch {
    return false;
  }
}

function load(): Layout {
  try {
    const stored = JSON.parse(localStorage.getItem(storageKeys.layout) ?? 'null');
    return isComplete(stored) ? stored : defaultLayout;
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
