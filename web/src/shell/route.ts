import { useSyncExternalStore } from 'react';
import { parseEmbedOptions, type EmbedOptions } from '../embed/options';

/**
 * A page of the app; `target` names a docs entry to scroll to. On the demos
 * page, `chapter` is the chapter being read, else the gallery shows. The
 * embed page shows only the Render view of the `?s=` share payload.
 */
export type Route =
  | { page: 'playground' }
  | { page: 'docs'; target: string | null }
  | { page: 'demos'; chapter: ChapterRef | null }
  | { page: 'embed'; options: EmbedOptions };

/** A demo chapter by its folder: `demos/<series>/<slug>/`. */
export interface ChapterRef {
  series: string;
  slug: string;
}

/** The route a location hash addresses. */
export function parseRoute(hash: string): Route {
  const path = hash.replace(/^#\/?/, '');
  if (path === 'docs' || path.startsWith('docs/')) {
    const target = decodeURIComponent(path.slice('docs/'.length));
    return { page: 'docs', target: target || null };
  }
  // `#/demos` was the page's first address; old links still open it.
  if (/^(textbooks|demos)(\/|$)/.test(path)) {
    const [series, slug] = path.split('/').slice(1).map(decodeURIComponent);
    return { page: 'demos', chapter: series && slug ? { series, slug } : null };
  }
  const embed = /^embed\/?(?:\?(.*))?$/.exec(path);
  if (embed) return { page: 'embed', options: parseEmbedOptions(embed[1] ?? '') };
  return { page: 'playground' };
}

function subscribe(listener: () => void) {
  window.addEventListener('hashchange', listener);
  return () => window.removeEventListener('hashchange', listener);
}

const getHash = () => window.location.hash;

let cache: { hash: string; route: Route } | null = null;

/**
 * The page addressed by the location hash: `#/` is the playground,
 * `#/docs/<id>` a docs entry, `#/textbooks` the textbook gallery,
 * `#/textbooks/<series>/<slug>` a chapter and `#/embed?<options>` the embed.
 */
export function useRoute(): Route {
  const hash = useSyncExternalStore(subscribe, getHash);
  if (cache?.hash !== hash) cache = { hash, route: parseRoute(hash) };
  return cache.route;
}

/** The hash link to the docs, or to the docs entry `target`. */
export function docsHref(target?: string): string {
  return target ? `#/docs/${encodeURIComponent(target)}` : '#/docs';
}

/** The hash link to the textbook gallery, or to `chapter`. */
export function demosHref(chapter?: ChapterRef): string {
  return chapter ? `#/textbooks/${encodeURIComponent(chapter.series)}/${encodeURIComponent(chapter.slug)}` : '#/textbooks';
}
