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

/** `value` escaped for HTML or XML text. */
export const escapeText = (value: string) =>
  value.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

/** The frame's accessible name when the scene has no title. */
export const fallbackFrameTitle = "Traceability 3D scene";

/**
 * The HTML that embeds `src` in a `width` x `height` frame named `title`
 * (screen readers announce it; the scene's description travels inside).
 */
export function embedSnippet(
  src: string,
  width: number,
  height: number,
  title: string | null = null
): string {
  return `<iframe src="${escapeAttribute(src)}" title="${escapeAttribute(
    title?.trim() || fallbackFrameTitle
  )}" width="${width}" height="${height}" style="border:0" allow="fullscreen" loading="lazy"></iframe>`;
}

/**
 * How to use an embed made with `options`, in sentences: for PreTeXt's
 * `<instructions>` and the help a reader gets.
 */
export function embedInstructions(options: {
  interactive: boolean;
  controls: boolean;
  launch: "click" | "auto";
}): string[] {
  const lines: string[] = [];
  if (options.launch === "click")
    lines.push("Press the play button on the preview to load the 3D view.");
  if (options.interactive)
    lines.push(
      "Drag to turn the camera, right-drag to pan and scroll to zoom. With the view focused (Tab), the arrow keys turn the camera, Shift with the arrows pans, plus and minus zoom, Home resets the camera and 1 to 7 pick front, side, top, isometric, back, left and bottom views."
    );
  lines.push(
    options.controls
      ? "Space plays or pauses, comma and period step one frame, and the square brackets seek one second; the bar below the view plays and scrubs the timeline."
      : "Space plays or pauses, comma and period step one frame, and the square brackets seek one second."
  );
  return lines;
}

/** The `<script>` tag for embed.js (web/public/embed.js), served next to the app. */
export function hostScriptTag(location: Location = window.location): string {
  return `<script src="${escapeAttribute(
    new URL("embed.js", location.href).href
  )}" defer></script>`;
}
