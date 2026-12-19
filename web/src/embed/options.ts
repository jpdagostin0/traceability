/** Colours of an embed: `auto` keeps the viewer's theme (stored or system), else Monokai Dark or Light. */
export type EmbedTheme = "auto" | "dark" | "light";

/**
 * How an embed starts: `click` shows a poster of the start time with a play
 * button and loads the 3D view only when it is pressed; `auto` loads the
 * view at once.
 */
export type EmbedLaunch = "click" | "auto";

/** What an embed URL (`#/embed?...`) can set; everything else comes from the share payload. */
export interface EmbedOptions {
  /** Starts playing once the scene has loaded. */
  autoplay: boolean;
  /** Wraps at the end of the timeline, whatever the script declares. */
  loop: boolean;
  /** Shows the play button, time and scrubber. */
  controls: boolean;
  /** Seconds into the timeline the embed opens at. */
  start: number;
  theme: EmbedTheme;
  /** Lets the viewer orbit and zoom the camera. */
  interactive: boolean;
  /** Shows the scene's parameters (`t.params`) as controls over the render. */
  params: boolean;
  /** Shows a narrated project's subtitles at first (URL parameter `captions`); the viewer can still toggle them. */
  captions: boolean;
  /** URL parameter `start`; `autoplay` applies once the view has started. */
  launch: EmbedLaunch;
  /**
   * URL parameter `desc`: the scene description screen readers get, when the
   * embed's author replaced the script's `t.description`; empty keeps it.
   */
  description: string;
}

export const defaultEmbedOptions: EmbedOptions = {
  autoplay: true,
  loop: true,
  controls: true,
  start: 0,
  theme: "auto",
  interactive: true,
  params: true,
  captions: true,
  launch: "click",
  description: "",
};

const embedThemes: readonly EmbedTheme[] = ["auto", "dark", "light"];
const launches: readonly EmbedLaunch[] = ["click", "auto"];

/** A flag parameter: `0`/`false`/`off`/`no` and `1`/`true`/`on`/`yes`; anything else keeps `fallback`. */
function flag(value: string | null, fallback: boolean): boolean {
  if (value === null) return fallback;
  const v = value.trim().toLowerCase();
  if (["0", "false", "off", "no"].includes(v)) return false;
  if (["1", "true", "on", "yes", ""].includes(v)) return true;
  return fallback;
}

/** Reads the query of an embed route (`autoplay=0&t=2.5&theme=light`); unknown or bad values fall back to the defaults. */
export function parseEmbedOptions(query: string): EmbedOptions {
  const params = new URLSearchParams(query);
  const d = defaultEmbedOptions;
  const start = Number(params.get("t"));
  const theme = params.get("theme") as EmbedTheme | null;
  const launch = params.get("start") as EmbedLaunch | null;
  return {
    autoplay: flag(params.get("autoplay"), d.autoplay),
    loop: flag(params.get("loop"), d.loop),
    controls: flag(params.get("controls"), d.controls),
    start: Number.isFinite(start) && start > 0 ? start : d.start,
    theme: theme && embedThemes.includes(theme) ? theme : d.theme,
    interactive: flag(params.get("interactive"), d.interactive),
    params: flag(params.get("params"), d.params),
    captions: flag(params.get("captions"), d.captions),
    launch: launch && launches.includes(launch) ? launch : d.launch,
    description: params.get("desc")?.trim() ?? d.description,
  };
}

/**
 * The embed route for `options`: the theme always (so the embed looks as it
 * did when it was made), the rest only where it differs from the defaults,
 * `#/embed?loop=0&theme=dark`.
 */
export function embedHash(options: EmbedOptions): string {
  const d = defaultEmbedOptions;
  const params = new URLSearchParams();
  for (const key of ["autoplay", "loop", "controls"] as const) {
    if (options[key] !== d[key]) params.set(key, options[key] ? "1" : "0");
  }
  if (options.start > 0)
    params.set("t", String(Math.round(options.start * 1000) / 1000));
  params.set("theme", options.theme);
  if (options.interactive !== d.interactive)
    params.set("interactive", options.interactive ? "1" : "0");
  if (options.params !== d.params)
    params.set("params", options.params ? "1" : "0");
  if (options.captions !== d.captions)
    params.set("captions", options.captions ? "1" : "0");
  if (options.launch !== d.launch) params.set("start", options.launch);
  const description = options.description.trim();
  if (description) params.set("desc", description);
  return `#/embed?${params.toString()}`;
}
