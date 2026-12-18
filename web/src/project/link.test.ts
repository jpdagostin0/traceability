import { describe, expect, it } from 'vitest';
import { parseRoute } from '../shell/route';
import { themeById } from '../theme/themes';
import { sharedPayload, sharedStart, sharedTheme, shareUrl } from './link';

const at = (href: string) => new URL(href) as unknown as Location;

describe('share links', () => {
  it('carry the payload, the route and the theme', () => {
    const url = shareUrl('AbC_-9', { location: at('https://tr.example.dev/app/?x=1#/docs'), hash: '#/', theme: 'light' });
    expect(url).toBe('https://tr.example.dev/app/?s=AbC_-9&theme=light#/');
    const opened = at(url);
    expect(sharedPayload(opened)).toBe('AbC_-9');
    expect(sharedTheme(opened)).toBe('light');
    expect(parseRoute(opened.hash)).toEqual({ page: 'playground' });
    expect(themeById(sharedTheme(opened))?.mode).toBe('light');
  });

  it('keep the current route and leave out what is not given', () => {
    const here = at('https://tr.example.dev/#/textbooks');
    expect(shareUrl('AbC', { location: here })).toBe('https://tr.example.dev/?s=AbC#/textbooks');
    expect(sharedTheme(at(shareUrl('AbC', { location: here })))).toBeNull();
    expect(sharedStart(at(shareUrl('AbC', { location: here })))).toBeNull();
  });

  it('carry a start time', () => {
    const url = shareUrl('AbC', { location: at('https://tr.example.dev/#/'), start: 2.3456, theme: 'dark' });
    expect(url).toBe('https://tr.example.dev/?s=AbC&t=2.346&theme=dark#/');
    expect(sharedStart(at(url))).toBe(2.346);
    expect(sharedStart(at(shareUrl('AbC', { location: at('https://tr.example.dev/#/'), start: 0 })))).toBe(0);
    for (const bad of ['?t=', '?t=-1', '?t=abc', '?t=Infinity']) expect(sharedStart(at(`https://tr.example.dev/${bad}`))).toBeNull();
  });

  it('open the app without a project in a theme', () => {
    const url = shareUrl(null, { location: at('https://tr.example.dev/?s=old#/embed'), hash: '#/', theme: 'dark' });
    expect(url).toBe('https://tr.example.dev/?theme=dark#/');
    expect(sharedPayload(at(url))).toBeNull();
    expect(themeById(sharedTheme(at(url)))?.mode).toBe('dark');
  });
});
