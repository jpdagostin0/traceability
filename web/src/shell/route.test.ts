import { describe, expect, it } from 'vitest';
import { defaultEmbedOptions } from '../embed/options';
import { demosHref, parseRoute } from './route';

describe('parseRoute', () => {
  it('reads the playground, docs and demos routes', () => {
    expect(parseRoute('')).toEqual({ page: 'playground' });
    expect(parseRoute('#/')).toEqual({ page: 'playground' });
    expect(parseRoute('#/docs/Pass')).toEqual({ page: 'docs', target: 'Pass' });
    expect(parseRoute('#/demos')).toEqual({ page: 'demos', chapter: null });
    expect(parseRoute('#/demos/linear-algebra')).toEqual({ page: 'demos', chapter: null });
    expect(parseRoute('#/demos/linear-algebra/03-linear-transformations')).toEqual({
      page: 'demos',
      chapter: { series: 'linear-algebra', slug: '03-linear-transformations' },
    });
  });

  it('reads the textbooks routes', () => {
    expect(parseRoute('#/textbooks')).toEqual({ page: 'demos', chapter: null });
    expect(parseRoute('#/textbooks/calculus/02-derivative')).toEqual({
      page: 'demos',
      chapter: { series: 'calculus', slug: '02-derivative' },
    });
    expect(parseRoute('#/textbooksx')).toEqual({ page: 'playground' });
  });

  it('reads the embed route and its options', () => {
    expect(parseRoute('#/embed')).toEqual({ page: 'embed', options: defaultEmbedOptions });
    expect(parseRoute('#/embed/')).toEqual({ page: 'embed', options: defaultEmbedOptions });
    expect(parseRoute('#/embed?autoplay=0&loop=off&controls=false&t=2.5&theme=light&interactive=0&start=auto')).toEqual({
      page: 'embed',
      options: { autoplay: false, loop: false, controls: false, start: 2.5, theme: 'light', interactive: false, launch: 'auto' },
    });
    expect(parseRoute('#/embedded')).toEqual({ page: 'playground' });
  });

  it('round-trips chapter links', () => {
    const chapter = { series: 'calculus', slug: '01-the-essence' };
    expect(parseRoute(demosHref(chapter))).toEqual({ page: 'demos', chapter });
    expect(parseRoute(demosHref())).toEqual({ page: 'demos', chapter: null });
  });
});
