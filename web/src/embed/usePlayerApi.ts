import { useEffect, useRef } from "react";
import type { Engine, EngineState } from "../engine/types";
import { narrationSettings } from "../narration/settings";
import { getColorMode, setTheme } from "../theme/colorMode";
import { themeForMode } from "../theme/themes";
import type { EmbedTheme } from "./options";
import {
  EventTracker,
  eventMessage,
  handleMessage,
  timeUpdateInterval,
  type PlayerMessage,
  type PlayerState,
  type PlayerTarget,
} from "./playerApi";

/** What the API needs from the embed page besides the engine. */
export interface PlayerPage {
  started: boolean;
  start(play: boolean): void;
  /** The project's script has loaded (or failed to): `ready` is due. */
  loaded: boolean;
  setParam?: PlayerTarget["setParam"];
}

/** The theme `auto` stands for in an embed: the visitor's system preference. */
const systemMode = () =>
  matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark";

function playerState(state: EngineState, started: boolean): PlayerState {
  return {
    time: state.time,
    duration: state.info?.duration ?? null,
    playing: state.playing,
    started,
    status: state.status,
    title:
      state.info && state.info.title !== "Untitled" ? state.info.title : null,
    theme: getColorMode(),
    narrated: state.narration !== null,
    captions: narrationSettings.get().subtitles,
    voice: !narrationSettings.get().muted,
  };
}

/**
 * Answers the host page's postMessage commands and posts the player's
 * events to it (`playerApi.ts`). Only messages from `window.parent` count;
 * outside a frame this does nothing. Any origin may embed and drive a
 * public scene, so replies and events go to `*`.
 */
export function usePlayerApi(engine: Engine, page: PlayerPage) {
  const latest = useRef(page);
  latest.current = page;
  const framed = window.parent !== window;

  useEffect(() => {
    if (!framed) return;
    const post = (message: PlayerMessage) =>
      window.parent.postMessage(message, "*");
    const target: PlayerTarget = {
      state: () => playerState(engine.getState(), latest.current.started),
      start: (play) => latest.current.start(play),
      play: () => engine.play(),
      pause: () => engine.pause(),
      seek: (time) => engine.seek(time),
      setTheme: (theme: EmbedTheme) =>
        setTheme(
          themeForMode(theme === "auto" ? systemMode() : theme).id,
          false
        ),
      setCamera: (view) => engine.setCameraView(view),
      get setParam() {
        return latest.current.setParam;
      },
      setCaptions: (on) => narrationSettings.preset({ subtitles: on }),
      setVoice: ({ muted, speaker, speed }) =>
        narrationSettings.preset({
          ...(muted === undefined ? {} : { muted }),
          ...(speaker === undefined ? {} : { speaker }),
          ...(speed === undefined ? {} : { speed }),
        }),
    };
    const onMessage = (event: MessageEvent) => {
      if (event.source === window.parent)
        handleMessage(target, event.data).forEach(post);
    };
    window.addEventListener("message", onMessage);

    const tracker = new EventTracker();
    let problem = engine.getState().problem;
    let status = engine.getState().status;
    const onChange = () => {
      const state = engine.getState();
      for (const message of tracker.update(target.state(), performance.now()))
        post(message);
      if (state.problem && state.problem !== problem)
        post(
          eventMessage("error", {
            message: state.problem.message,
            line: state.problem.line,
          })
        );
      if (
        state.status !== status &&
        (state.status === "unsupported" || state.status === "failed")
      ) {
        post(
          eventMessage("error", {
            message: state.statusMessage,
            status: state.status,
          })
        );
      }
      problem = state.problem;
      status = state.status;
    };
    tracker.update(target.state(), performance.now());
    const unsubscribe = engine.subscribe(onChange);
    const flush = window.setInterval(
      () => tracker.flush(performance.now()).forEach(post),
      timeUpdateInterval
    );

    // The document's size, for hosts that size the frame to its content.
    const root = document.documentElement;
    const resize = new ResizeObserver(() =>
      post(
        eventMessage("resize", {
          width: root.scrollWidth,
          height: root.scrollHeight,
        })
      )
    );
    resize.observe(root);
    return () => {
      window.removeEventListener("message", onMessage);
      unsubscribe();
      window.clearInterval(flush);
      resize.disconnect();
    };
  }, [engine, framed]);

  // `ready` once the project's script has loaded, with the state then.
  useEffect(() => {
    if (!framed || !page.loaded) return;
    window.parent.postMessage(
      eventMessage(
        "ready",
        playerState(engine.getState(), latest.current.started)
      ),
      "*"
    );
  }, [engine, framed, page.loaded]);
}
