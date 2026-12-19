import { readFileSync } from "node:fs";
import { describe, expect, it, vi } from "vitest";
import {
  EventTracker,
  handleMessage,
  parseCommand,
  playerApiVersion,
  timeUpdateInterval,
  type PlayerState,
  type PlayerTarget,
} from "./playerApi";

const state = (patch: Partial<PlayerState> = {}): PlayerState => ({
  time: 0,
  duration: 8,
  playing: false,
  started: true,
  status: "ready",
  title: "Breathing torus",
  theme: "dark",
  narrated: false,
  captions: true,
  voice: true,
  ...patch,
});

function target(
  patch: Partial<PlayerTarget> = {},
  current = state()
): PlayerTarget {
  return {
    state: () => current,
    start: vi.fn(),
    play: vi.fn(),
    pause: vi.fn(),
    seek: vi.fn(),
    setTheme: vi.fn(),
    setCamera: vi.fn(),
    setCaptions: vi.fn(),
    setVoice: vi.fn(),
    ...patch,
  };
}

const v = playerApiVersion;

describe("parseCommand", () => {
  it("ignores messages that are not for the API, including its own", () => {
    expect(parseCommand("hello")).toBeNull();
    expect(parseCommand({ command: "play" })).toBeNull();
    expect(
      parseCommand({ traceability: v, type: "event", event: "play" })
    ).toBeNull();
    expect(
      parseCommand({ traceability: v, type: "reply", id: 1, ok: true })
    ).toBeNull();
  });

  it("validates arguments and versions", () => {
    expect(
      parseCommand({ traceability: v, id: 3, command: "seek", time: 2.5 })
    ).toEqual({ id: 3, version: v, command: { command: "seek", time: 2.5 } });
    expect(
      parseCommand({ traceability: v, command: "seek", time: "soon" })?.error
    ).toMatch(/finite/);
    expect(
      parseCommand({ traceability: v, command: "setTheme", theme: "solarized" })
        ?.error
    ).toMatch(/theme/);
    expect(
      parseCommand({ traceability: v, command: "setCamera", view: "top" })
        ?.command
    ).toEqual({ command: "setCamera", view: "top" });
    expect(
      parseCommand({ traceability: v, command: "setCamera", view: "under" })
        ?.error
    ).toMatch(/view/);
    expect(
      parseCommand({
        traceability: v,
        command: "setParam",
        name: "r",
        value: 2,
      })?.command
    ).toEqual({ command: "setParam", name: "r", value: 2 });
    expect(
      parseCommand({ traceability: v, command: "explode" })?.error
    ).toMatch(/unknown command/);
    expect(parseCommand({ traceability: 99, command: "play" })?.error).toMatch(
      /version/
    );
    expect(
      parseCommand({ traceability: v, command: "setCaptions", on: false })
        ?.command
    ).toEqual({ command: "setCaptions", on: false });
    expect(
      parseCommand({ traceability: v, command: "setCaptions", on: "no" })?.error
    ).toMatch(/setCaptions/);
    expect(
      parseCommand({ traceability: v, command: "setVoice", speaker: 12, speed: 9 })
        ?.command
    ).toEqual({ command: "setVoice", voice: { speaker: 12 } });
    expect(
      parseCommand({ traceability: v, command: "setVoice", speaker: 904 })?.error
    ).toMatch(/setVoice/);
  });

  it("still takes version 1 commands and answers in version 1", () => {
    const t = target();
    expect(
      handleMessage(t, { traceability: 1, id: 2, command: "pause" })
    ).toEqual([{ traceability: 1, type: "reply", id: 2, ok: true }]);
    expect(t.pause).toHaveBeenCalled();
  });
});

describe("handleMessage", () => {
  it("drives the target and replies with the id", () => {
    const t = target();
    expect(
      handleMessage(t, { traceability: v, id: "a", command: "seek", time: 3 })
    ).toEqual([{ traceability: v, type: "reply", id: "a", ok: true }]);
    expect(t.seek).toHaveBeenCalledWith(3);
    handleMessage(t, { traceability: v, command: "pause" });
    handleMessage(t, { traceability: v, command: "setTheme", theme: "light" });
    handleMessage(t, { traceability: v, command: "setCamera", view: "iso" });
    expect(t.pause).toHaveBeenCalled();
    expect(t.setTheme).toHaveBeenCalledWith("light");
    expect(t.setCamera).toHaveBeenCalledWith("iso");
    handleMessage(t, { traceability: v, command: "setCaptions", on: false });
    handleMessage(t, { traceability: v, command: "setVoice", muted: true });
    expect(t.setCaptions).toHaveBeenCalledWith(false);
    expect(t.setVoice).toHaveBeenCalledWith({ muted: true });
    expect(
      handleMessage(t, { traceability: v, id: 7, command: "getState" })
    ).toEqual([
      { traceability: v, type: "reply", id: 7, ok: true, result: state() },
    ]);
  });

  it("starts a click-to-start embed on play instead of playing a view that is not there", () => {
    const idle = target({}, state({ started: false, status: "idle" }));
    handleMessage(idle, { traceability: v, command: "play" });
    expect(idle.start).toHaveBeenCalledWith(true);
    expect(idle.play).not.toHaveBeenCalled();
    const running = target();
    handleMessage(running, { traceability: v, command: "play" });
    expect(running.play).toHaveBeenCalled();
    handleMessage(idle, { traceability: v, command: "start" });
    expect(idle.start).toHaveBeenLastCalledWith(false);
  });

  it("answers setParam with unsupported until the embed has parameters, then reports the change", () => {
    expect(
      handleMessage(target(), {
        traceability: v,
        id: 1,
        command: "setParam",
        name: "r",
        value: 1,
      })
    ).toEqual([
      {
        traceability: v,
        type: "reply",
        id: 1,
        ok: false,
        error: "unsupported",
      },
    ]);
    const withParams = target({ setParam: (name) => name === "r" });
    expect(
      handleMessage(withParams, {
        traceability: v,
        id: 2,
        command: "setParam",
        name: "r",
        value: 1.5,
      })
    ).toEqual([
      { traceability: v, type: "reply", id: 2, ok: true },
      {
        traceability: v,
        type: "event",
        event: "paramchange",
        data: { name: "r", value: 1.5 },
      },
    ]);
    expect(
      handleMessage(withParams, {
        traceability: v,
        id: 3,
        command: "setParam",
        name: "q",
        value: 1,
      })[0]
    ).toMatchObject({ ok: false, error: "no parameter q" });
  });

  it("replies with errors to malformed commands", () => {
    expect(
      handleMessage(target(), { traceability: v, id: 9, command: "seek" })
    ).toEqual([
      {
        traceability: v,
        type: "reply",
        id: 9,
        ok: false,
        error: "seek needs a finite time",
      },
    ]);
  });
});

describe("EventTracker", () => {
  const events = (messages: { type: string; event?: string }[]) =>
    messages.map((m) => m.event);

  it("reports play, pause and ended on changes", () => {
    const tracker = new EventTracker();
    expect(tracker.update(state(), 0)).toEqual([]);
    expect(events(tracker.update(state({ playing: true }), 10))).toEqual([
      "play",
    ]);
    expect(
      events(tracker.update(state({ playing: false, time: 8 }), 20))
    ).toEqual(["timeupdate", "pause", "ended"]);
  });

  it("throttles timeupdate while playing and flushes the last time", () => {
    const tracker = new EventTracker();
    tracker.update(state({ playing: true }), 0);
    expect(
      events(tracker.update(state({ playing: true, time: 0.1 }), 16))
    ).toEqual(["timeupdate"]);
    expect(tracker.update(state({ playing: true, time: 0.2 }), 32)).toEqual([]);
    expect(tracker.flush(100)).toEqual([]);
    expect(tracker.flush(16 + timeUpdateInterval)).toEqual([
      {
        traceability: v,
        type: "event",
        event: "timeupdate",
        data: { time: 0.2, duration: 8 },
      },
    ]);
    expect(tracker.flush(1000)).toEqual([]);
  });

  it("reports a seek while paused at once", () => {
    const tracker = new EventTracker();
    tracker.update(state(), 0);
    expect(events(tracker.update(state({ time: 3 }), 5))).toEqual([
      "timeupdate",
    ]);
    expect(events(tracker.update(state({ time: 4 }), 6))).toEqual([
      "timeupdate",
    ]);
  });
});

describe("embed.js", () => {
  const source = readFileSync(
    new URL("../../public/embed.js", import.meta.url),
    "utf8"
  );

  it("speaks this version of the API and every command", () => {
    expect(source).toContain(`var VERSION = ${playerApiVersion};`);
    for (const command of [
      "play",
      "pause",
      "seek",
      "setTheme",
      "setCamera",
      "setParam",
      "setCaptions",
      "setVoice",
      "getState",
    ])
      expect(source).toContain(`send('${command}'`);
  });

  it("stays plain ES2017 without imports", () => {
    expect(source).not.toMatch(/^\s*(import|export)\s/m);
    // Optional chaining and nullish coalescing are ES2020.
    expect(source).not.toMatch(/\?\.|\?\?/);
  });
});
