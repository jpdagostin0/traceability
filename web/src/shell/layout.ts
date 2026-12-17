import { useCallback, useState } from 'react';
import { getLeaves, type MosaicNode } from 'react-mosaic-component';
import { storageKeys } from './defaults';

/** A workspace tile; the ids are stored in saved layouts, so they never change. */
export type PanelId = 'latex' | 'lua' | 'typeset' | 'viewport' | 'console' | 'files';

/** Every tile, each of which a complete layout holds once. */
export const panelIds: PanelId[] = ['latex', 'lua', 'typeset', 'viewport', 'console', 'files'];

/** The tile arrangement, as react-mosaic stores it. */
export type Layout = MosaicNode<PanelId>;

/** Sources on the left, what they produce on the right. */
export const defaultLayout: Layout = {
  type: 'split',
  direction: 'row',
  splitPercentages: [44, 56],
  children: [
    {
      type: 'split',
      direction: 'column',
      splitPercentages: [36, 34, 13, 17],
      children: ['latex', 'lua', 'console', 'files'],
    },
    { type: 'split', direction: 'column', splitPercentages: [50, 50], children: ['typeset', 'viewport'] },
  ],
};

/** Tiles added after layouts were first saved, oldest first, with the tile each goes under. */
const additions: { id: PanelId; below: PanelId; share: number }[] = [
  { id: 'files', below: 'lua', share: 35 },
  { id: 'console', below: 'lua', share: 25 },
];

function leaves(layout: unknown): string[] | null {
  try {
    return getLeaves(layout as Layout).map(String);
  } catch {
    return null;
  }
}

/** Whether `layout` holds each of `ids` exactly once and nothing else. */
function holdsExactly(layout: unknown, ids: readonly string[]): layout is Layout {
  return leaves(layout)?.sort().join() === [...ids].sort().join();
}

/** Splits the `anchor` leaf so `id` sits below it with `share` percent of the height. */
function insertBelow(layout: Layout, anchor: PanelId, id: PanelId, share: number): Layout {
  if (layout === anchor) {
    return { type: 'split', direction: 'column', splitPercentages: [100 - share, share], children: [anchor, id] };
  }
  if (typeof layout !== 'object' || !('children' in layout)) return layout;
  return { ...layout, children: layout.children.map((child) => insertBelow(child, anchor, id, share)) };
}

/** A stored layout brought up to date by adding the tiles it predates; null when it is unusable. */
export function migrate(stored: unknown): Layout | null {
  const present = leaves(stored);
  if (!present) return null;
  const missing = additions.filter((a) => !present.includes(a.id));
  const expected = panelIds.filter((id) => !missing.some((a) => a.id === id));
  if (!holdsExactly(stored, expected)) return null;
  return missing.reduce((layout, a) => insertBelow(layout, a.below, a.id, a.share), stored);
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
    if (layout && holdsExactly(layout, panelIds)) localStorage.setItem(storageKeys.layout, JSON.stringify(layout));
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
