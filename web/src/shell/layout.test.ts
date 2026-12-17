import { getLeaves } from 'react-mosaic-component';
import { describe, expect, it } from 'vitest';
import { defaultLayout, hidePanel, migrate, showPanel, type Layout } from './layout';

const sixTiles: Layout = {
  type: 'split',
  direction: 'row',
  splitPercentages: [44, 56],
  children: [
    { type: 'split', direction: 'column', splitPercentages: [36, 34, 13, 17], children: ['latex', 'lua', 'console', 'files'] },
    { type: 'split', direction: 'column', splitPercentages: [50, 50], children: ['typeset', 'viewport'] },
  ],
};

const sorted = (layout: Layout | null) => (layout ? getLeaves(layout).sort() : []);

describe('layout', () => {
  it('shows the four core tiles by default', () => {
    expect(sorted(defaultLayout)).toEqual(['latex', 'lua', 'typeset', 'viewport']);
  });

  it('reads version 1 trees as they are, without adding tiles back', () => {
    expect(migrate(sixTiles)).toEqual(sixTiles);
    expect(migrate(defaultLayout)).toEqual(defaultLayout);
  });

  it('reads version 2 layouts', () => {
    expect(migrate({ version: 2, layout: defaultLayout })).toEqual(defaultLayout);
  });

  it('rejects unknown, duplicated or empty layouts', () => {
    expect(migrate({ type: 'split', direction: 'row', children: ['lua', 'lua'] })).toBeNull();
    expect(migrate({ type: 'split', direction: 'row', children: ['lua', 'chat'] })).toBeNull();
    expect(migrate({ version: 2 })).toBeNull();
    expect(migrate('nonsense')).toBeNull();
    expect(migrate(null)).toBeNull();
  });

  it('hides a tile and collapses its split', () => {
    const hidden = hidePanel(sixTiles, 'console')!;
    expect(sorted(hidden)).toEqual(['files', 'latex', 'lua', 'typeset', 'viewport']);
    const right = hidePanel(defaultLayout, 'typeset')!;
    expect((right as { children: Layout[] }).children[1]).toBe('viewport');
    expect(hidePanel('lua', 'lua')).toBeNull();
  });

  it('shows a tile beside its usual neighbour', () => {
    const shown = showPanel(defaultLayout, 'console');
    const left = (shown as { children: Layout[] }).children[0] as { children: Layout[] };
    expect(left.children[1]).toEqual({ type: 'split', direction: 'column', splitPercentages: [70, 30], children: ['lua', 'console'] });
    const files = showPanel(shown, 'files');
    expect(JSON.stringify(files)).toContain('["console","files"]');
    expect(showPanel(defaultLayout, 'lua')).toBe(defaultLayout);
  });

  it('round-trips hiding and showing a core tile', () => {
    const back = showPanel(hidePanel(defaultLayout, 'latex'), 'latex');
    expect(sorted(back)).toEqual(sorted(defaultLayout));
    expect(JSON.stringify(back)).toContain('["latex","lua"]');
  });

  it('puts a tile without a shown neighbour along the bottom', () => {
    expect(showPanel('latex', 'timeline')).toMatchObject({ direction: 'column', children: ['latex', 'timeline'] });
    expect(showPanel(null, 'lua')).toBe('lua');
  });
});
