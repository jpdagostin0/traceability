import { useSyncExternalStore } from 'react';

/** A page of the app; `target` names a docs entry to scroll to. */
export type Route = { page: 'playground' } | { page: 'docs'; target: string | null };

function parse(hash: string): Route {
  const path = hash.replace(/^#\/?/, '');
  if (path === 'docs' || path.startsWith('docs/')) {
    const target = decodeURIComponent(path.slice('docs/'.length));
    return { page: 'docs', target: target || null };
  }
  return { page: 'playground' };
}

function subscribe(listener: () => void) {
  window.addEventListener('hashchange', listener);
  return () => window.removeEventListener('hashchange', listener);
}

const getHash = () => window.location.hash;

let cache: { hash: string; route: Route } | null = null;

/** The page addressed by the location hash: `#/` is the playground, `#/docs/<id>` a docs entry. */
export function useRoute(): Route {
  const hash = useSyncExternalStore(subscribe, getHash);
  if (cache?.hash !== hash) cache = { hash, route: parse(hash) };
  return cache.route;
}

/** The hash link to the docs, or to the docs entry `target`. */
export function docsHref(target?: string): string {
  return target ? `#/docs/${encodeURIComponent(target)}` : '#/docs';
}
