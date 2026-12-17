import { getLeaves } from 'react-mosaic-component';
import { describe, expect, it } from 'vitest';
import { defaultLayout, migrate, panelIds, type Layout } from './layout';

const fourTiles: Layout = {
  type: 'split',
  direction: 'row',
  children: [
    { type: 'split', direction: 'column', children: ['latex', 'lua'] },
    { type: 'split', direction: 'column', children: ['typeset', 'viewport'] },
  ],
};

describe('layout migration', () => {
  it('keeps a complete layout', () => {
    expect(migrate(defaultLayout)).toEqual(defaultLayout);
  });

  it('adds the Files and Console tiles under the Lua editor', () => {
    const migrated = migrate(fourTiles)!;
    expect(getLeaves(migrated).sort()).toEqual([...panelIds].sort());
    const left = (migrated as { children: Layout[] }).children[0] as { children: Layout[] };
    expect(left.children[1]).toMatchObject({ children: [{ children: ['lua', 'console'] }, 'files'] });
  });

  it('adds only the Console to a layout that has Files', () => {
    const withFiles = migrate(fourTiles)!;
    const stripped = JSON.parse(JSON.stringify(withFiles).replace('{"type":"split","direction":"column","splitPercentages":[75,25],"children":["lua","console"]}', '"lua"'));
    expect(getLeaves(migrate(stripped)!).sort()).toEqual([...panelIds].sort());
  });

  it('rejects unknown or duplicated tiles', () => {
    expect(migrate({ type: 'split', direction: 'row', children: ['lua', 'lua'] })).toBeNull();
    expect(migrate('nonsense')).toBeNull();
    expect(migrate(null)).toBeNull();
  });
});
