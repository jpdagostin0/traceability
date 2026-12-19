import { describe, expect, it } from 'vitest';
import { sectionAt } from './sections';

describe('sectionAt', () => {
  const sections = [
    { time: 5, name: 'Rings' },
    { time: 60, name: 'Graph' },
  ];

  it('finds the section started last', () => {
    expect(sectionAt(sections, 0)).toBeNull();
    expect(sectionAt(sections, 5)?.name).toBe('Rings');
    expect(sectionAt(sections, 59.9)?.name).toBe('Rings');
    expect(sectionAt(sections, 600)?.name).toBe('Graph');
    expect(sectionAt([], 3)).toBeNull();
  });
});
