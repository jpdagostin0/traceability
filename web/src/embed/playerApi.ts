// The embed's postMessage player API: what a host page may ask an embed to
// do, and what the embed tells it. Version 1; see docs/ERD.md section 12.
import type { CameraView, EngineState } from "../engine/types";
import type { EmbedTheme } from "./options";

/** Every message either way carries `traceability: playerApiVersion`. */
export const playerApiVersion = 1;

/** Camera presets `setCamera` takes. */
const cameraViews: readonly CameraView[] = [
  "reset",
  "fit",
  "front",
  "back",
  "left",
  "right",
  "top",
  "bottom",
  "iso",
];
const themes: readonly EmbedTheme[] = ["auto", "dark", "light"];

/** A command from the host page; `id` (optional) comes back in the reply. */
export type PlayerCommand =
  | { command: "play" | "pause" | "start" | "getState" }
  | { command: "seek"; time: number }
  | { command: "setTheme"; theme: EmbedTheme }
  | { command: "setCamera"; view: CameraView }
  | { command: "setParam"; name: string; value: number | boolean | string };

/** Names of the events the embed posts. */
export type PlayerEventName =
  | "ready"
  | "play"
  | "pause"
  | "timeupdate"
  | "ended"
  | "paramchange"
  | "resize"
  | "error";

/** What `getState` answers and `ready` carries. */
export interface PlayerState {
  time: number;
  duration: number | null;
  playing: boolean;
  /** Whether the 3D view was started (click-to-start embeds start with a poster). */
  started: boolean;
  /** The view's status: `idle` before it was started. */
  status: EngineState["status"];
  title: string | null;
  theme: "dark" | "light";
}

/** A message the embed posts: a reply to a command, or an event. */
export type PlayerMessage =
  | {
      traceability: number;
      type: "reply";
      id: unknown;
      ok: true;
      result?: unknown;
    }
  | {
      traceability: number;
      type: "reply";
      id: unknown;
      ok: false;
      error: string;
    }
  | {
      traceability: number;
      type: "event";
      event: PlayerEventName;
      data: unknown;
    };

/** What the API drives: the embed's engine and page. */
export interface PlayerTarget {
  state(): PlayerState;
  /** Starts the 3D view of a click-to-start embed; `play` plays once it shows. */
  start(play: boolean): void;
  play(): void;
  pause(): void;
  seek(time: number): void;
  setTheme(theme: EmbedTheme): void;
  setCamera(view: CameraView): void;
  /** Sets a script parameter; undefined while the embed has none to set. */
  setParam?: (name: string, value: number | boolean | string) => boolean;
}

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === "object" && value !== null;

/**
 * Reads a host message: null for messages that are not for this API (other
 * scripts post to frames too), else the command or why it is malformed.
 */
export function parseCommand(
  data: unknown
): { id: unknown; command: PlayerCommand | null; error?: string } | null {
  if (
    !isRecord(data) ||
    data.traceability === undefined ||
    data.type === "reply" ||
    data.type === "event"
  )
    return null;
  const id = data.id;
  if (data.traceability !== playerApiVersion)
    return {
      id,
      command: null,
      error: `unsupported version ${String(data.traceability)}`,
    };
  const bad = (error: string) => ({ id, command: null, error });
  switch (data.command) {
    case "play":
    case "pause":
    case "start":
    case "getState":
      return { id, command: { command: data.command } };
    case "seek":
      return typeof data.time === "number" && Number.isFinite(data.time)
        ? { id, command: { command: "seek", time: data.time } }
        : bad("seek needs a finite time");
    case "setTheme":
      return themes.includes(data.theme as EmbedTheme)
        ? {
            id,
            command: { command: "setTheme", theme: data.theme as EmbedTheme },
          }
        : bad("theme must be auto, dark or light");
    case "setCamera":
      return cameraViews.includes(data.view as CameraView)
        ? {
            id,
            command: { command: "setCamera", view: data.view as CameraView },
          }
        : bad(`view must be one of ${cameraViews.join(", ")}`);
    case "setParam": {
      const value = data.value;
      const valid =
        typeof data.name === "string" &&
        (typeof value === "number" ||
          typeof value === "boolean" ||
          typeof value === "string");
      return valid
        ? {
            id,
            command: {
              command: "setParam",
              name: data.name as string,
              value: value as number | boolean | string,
            },
          }
        : bad("setParam needs a name and a value");
    }
    default:
      return bad(`unknown command ${String(data.command)}`);
  }
}

/**
 * Runs a host message against `target`: the messages to post back (the
 * reply, then `paramchange` for a parameter set), none when the message is
 * not for the API.
 */
export function handleMessage(
  target: PlayerTarget,
  data: unknown
): PlayerMessage[] {
  const parsed = parseCommand(data);
  if (!parsed) return [];
  const reply = runCommand(target, parsed);
  const command = parsed.command;
  if (reply.type === "reply" && reply.ok && command?.command === "setParam") {
    return [
      reply,
      eventMessage("paramchange", { name: command.name, value: command.value }),
    ];
  }
  return [reply];
}

function runCommand(
  target: PlayerTarget,
  parsed: NonNullable<ReturnType<typeof parseCommand>>
): PlayerMessage {
  const { id, command } = parsed;
  const fail = (error: string): PlayerMessage => ({
    traceability: playerApiVersion,
    type: "reply",
    id,
    ok: false,
    error,
  });
  const ok = (result?: unknown): PlayerMessage => ({
    traceability: playerApiVersion,
    type: "reply",
    id,
    ok: true,
    ...(result === undefined ? {} : { result }),
  });
  if (!command) return fail(parsed.error ?? "bad message");
  switch (command.command) {
    case "play":
      if (target.state().started) target.play();
      else target.start(true);
      return ok();
    case "start":
      target.start(false);
      return ok();
    case "pause":
      target.pause();
      return ok();
    case "seek":
      target.seek(command.time);
      return ok();
    case "setTheme":
      target.setTheme(command.theme);
      return ok();
    case "setCamera":
      target.setCamera(command.view);
      return ok();
    case "setParam":
      if (!target.setParam) return fail("unsupported");
      return target.setParam(command.name, command.value)
        ? ok()
        : fail(`no parameter ${command.name}`);
    case "getState":
      return ok(target.state());
  }
}

/** An event message. */
export const eventMessage = (
  event: PlayerEventName,
  data: unknown
): PlayerMessage => ({
  traceability: playerApiVersion,
  type: "event",
  event,
  data,
});

/** Milliseconds between `timeupdate` events while the time moves. */
export const timeUpdateInterval = 250;

/**
 * Turns successive player states into events: `play` and `pause` on
 * changes, `ended` when playback stops at the end, `timeupdate` at most
 * every `timeUpdateInterval` ms (and once when the time settles).
 */
export class EventTracker {
  private last: PlayerState | null = null;
  private lastTimeEvent = -Infinity;
  private pendingTime = false;

  /** The events `next` (seen at `now` ms) causes. */
  update(next: PlayerState, now: number): PlayerMessage[] {
    const last = this.last;
    this.last = next;
    if (!last) return [];
    const events: PlayerMessage[] = [];
    if (next.time !== last.time) this.pendingTime = true;
    if (
      this.pendingTime &&
      (now - this.lastTimeEvent >= timeUpdateInterval || !next.playing)
    ) {
      events.push(
        eventMessage("timeupdate", { time: next.time, duration: next.duration })
      );
      this.lastTimeEvent = now;
      this.pendingTime = false;
    }
    if (next.playing !== last.playing) {
      events.push(
        eventMessage(next.playing ? "play" : "pause", { time: next.time })
      );
      if (!next.playing && next.duration !== null && next.time >= next.duration)
        events.push(eventMessage("ended", { time: next.time }));
    }
    return events;
  }

  /** A `timeupdate` still owed for a time change inside the interval, once it has passed. */
  flush(now: number): PlayerMessage[] {
    if (
      !this.pendingTime ||
      !this.last ||
      now - this.lastTimeEvent < timeUpdateInterval
    )
      return [];
    this.lastTimeEvent = now;
    this.pendingTime = false;
    return [
      eventMessage("timeupdate", {
        time: this.last.time,
        duration: this.last.duration,
      }),
    ];
  }
}
