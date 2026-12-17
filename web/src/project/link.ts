/** The query parameter holding a share payload. */
export const shareParam = 's';

/** The link that opens `payload`: this page, its hash route kept. */
export function shareUrl(payload: string, location: Location = window.location): string {
  return `${location.origin}${location.pathname}?${shareParam}=${payload}${location.hash}`;
}

/** The share payload of the current URL, if any. */
export function sharedPayload(location: Location = window.location): string | null {
  return new URLSearchParams(location.search).get(shareParam);
}

/** Removes the share payload from the address bar, so a reload opens local work. */
export function forgetSharedPayload() {
  const url = new URL(window.location.href);
  url.searchParams.delete(shareParam);
  history.replaceState(history.state, '', url);
}
