/** The query parameter holding a share payload. */
const shareParam = 's';
/** The query parameter holding the theme a link opens in (`dark`, `light` or a theme id). */
const themeParam = 'theme';

/**
 * The link that opens `payload` (null: no project) on this page with the hash
 * route `hash` (by default the current one) and, if given, the theme `theme`.
 */
export function shareUrl(payload: string | null, location: Location = window.location, hash: string = location.hash, theme?: string): string {
  const params = new URLSearchParams();
  if (payload !== null) params.set(shareParam, payload);
  if (theme) params.set(themeParam, theme);
  const query = params.toString();
  return `${location.origin}${location.pathname}${query ? `?${query}` : ''}${hash}`;
}

/** The share payload of the current URL, if any. */
export function sharedPayload(location: Location = window.location): string | null {
  return new URLSearchParams(location.search).get(shareParam);
}

/** The theme the current URL asks for, if any; shown without becoming the stored choice. */
export function sharedTheme(location: Location = window.location): string | null {
  return new URLSearchParams(location.search).get(themeParam);
}

/** Removes the share payload and its theme from the address bar, so a reload opens local work. */
export function forgetSharedPayload() {
  const url = new URL(window.location.href);
  url.searchParams.delete(shareParam);
  url.searchParams.delete(themeParam);
  history.replaceState(history.state, '', url);
}
