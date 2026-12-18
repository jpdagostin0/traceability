import { shareUrl } from "../project/link";
import { embedHash, type EmbedOptions } from "./options";

/** Frame shapes the Share menu offers, as width : height. */
export const aspects = {
  "16:9": [16, 9],
  "4:3": [4, 3],
  "1:1": [1, 1],
} as const satisfies Record<string, readonly [number, number]>;

export type Aspect = keyof typeof aspects;

/** The height of a frame `width` pixels wide with `aspect`. */
export function aspectHeight(width: number, aspect: Aspect): number {
  const [w, h] = aspects[aspect];
  return Math.round((width * h) / w);
}

/** The page showing `payload` as an embed: the share link's `?s=` payload with the embed route. */
export function embedUrl(
  payload: string,
  options: EmbedOptions,
  location: Location = window.location
): string {
  return shareUrl(payload, { location, hash: embedHash(options) });
}

/** `value` escaped for a double-quoted HTML or XML attribute. */
export const escapeAttribute = (value: string) =>
  value.replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;");

/** The HTML that embeds `src` in a `width` x `height` frame. */
export function embedSnippet(
  src: string,
  width: number,
  height: number
): string {
  return `<iframe src="${escapeAttribute(
    src
  )}" width="${width}" height="${height}" style="border:0" allow="fullscreen" loading="lazy"></iframe>`;
}

/** The `<script>` tag for embed.js (web/public/embed.js), served next to the app. */
export function hostScriptTag(location: Location = window.location): string {
  return `<script src="${escapeAttribute(
    new URL("embed.js", location.href).href
  )}" defer></script>`;
}
