/** The query parameter holding a share payload. */
const shareParam = 's';
/** The query parameter holding the theme a link opens in (`dark`, `light` or a theme id). */
const themeParam = 'theme';
/** The query parameter holding the time in seconds a link opens at, over the payload's own. */
const startParam = 't';

/** What a link carries besides the payload. */
export interface LinkOptions {
  /** The page the link is built on; the current one by default. */
  location?: Location;
  /** The hash route it opens; by default the current one. */
  hash?: string;
  /** The theme it opens in. */
  theme?: string;
  /** Seconds into the timeline it opens at. */
  start?: number;
}

/** `seconds` as written into links: at most three decimals. */
export function formatStart(seconds: number): string {
  return String(Math.round(seconds * 1000) / 1000);
}

/** The link that opens `payload` (null: no project) on this page, with `options`. */
export function shareUrl(payload: string | null, options: LinkOptions = {}): string {
  const location = options.location ?? window.location;
  const params = new URLSearchParams();
  if (payload !== null) params.set(shareParam, payload);
  if (options.start !== undefined) params.set(startParam, formatStart(options.start));
  if (options.theme) params.set(themeParam, options.theme);
  const query = params.toString();
  return `${location.origin}${location.pathname}${query ? `?${query}` : ''}${options.hash ?? location.hash}`;
}

/** The share payload of the current URL, if any. */
export function sharedPayload(location: Location = window.location): string | null {
  return new URLSearchParams(location.search).get(shareParam);
}

/** The theme the current URL asks for, if any; shown without becoming the stored choice. */
export function sharedTheme(location: Location = window.location): string | null {
  return new URLSearchParams(location.search).get(themeParam);
}

/** The time the current URL opens at, if it sets a valid one. */
export function sharedStart(location: Location = window.location): number | null {
  const value = new URLSearchParams(location.search).get(startParam);
  const seconds = value === null || value.trim() === '' ? NaN : Number(value);
  return Number.isFinite(seconds) && seconds >= 0 ? seconds : null;
}

/** Removes the share payload, its theme and time from the address bar, so a reload opens local work. */
export function forgetSharedPayload() {
  const url = new URL(window.location.href);
  for (const param of [shareParam, themeParam, startParam]) url.searchParams.delete(param);
  history.replaceState(history.state, '', url);
}
