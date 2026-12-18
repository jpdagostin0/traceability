import { useEffect, useState } from "react";
import type { Engine, ParamValue, SceneParams } from "../engine/types";
import { showWhenReady } from "../project/open";
import type { SharedProject } from "../project/types";
import { setTheme, useColorMode } from "../theme/colorMode";
import { themeForMode } from "../theme/themes";
import type { EmbedOptions } from "./options";

/** What a host page can do with the embed's scene parameters. */
export interface EmbedParams {
  /** Sets a scene parameter, as the embed's Parameters panel does. */
  setParam(name: string, value: ParamValue): void;
  /** The scene's parameters and their current values. */
  getParams(): SceneParams;
}

/**
 * Plays `project` in `engine` as `options` say: theme and loop follow the
 * options as they change; the start time, autoplay and the project's
 * parameter values apply once, when the project loads and the view has
 * started. The project lives in the engine only. `shown` turns true once
 * the view shows the start time.
 */
export function useEmbedPlayer(
  engine: Engine,
  project: SharedProject | null,
  options: EmbedOptions
): EmbedParams & { shown: boolean } {
  const [initial] = useState(options);
  const [shown, setShown] = useState(false);
  const mode = useColorMode();

  // The viewer's own theme choice stays stored as it was.
  useEffect(() => {
    if (options.theme !== "auto")
      setTheme(themeForMode(options.theme).id, false);
  }, [options.theme]);

  useEffect(() => {
    engine.setDark(mode === "dark");
  }, [engine, mode]);

  useEffect(() => {
    engine.setLoop(options.loop);
  }, [engine, options.loop]);

  useEffect(() => {
    if (!project) return;
    let live = true;
    engine.setParams(project.params);
    engine.setSource(project.lua);
    engine.setFiles(project.files);
    engine.setAnnotations(project.annotations);
    void showWhenReady(engine, {
      time: initial.start,
      camera: project.camera,
    }).then(() => {
      if (!live) return;
      setShown(true);
      if (initial.autoplay) engine.play();
    });
    return () => {
      live = false;
    };
  }, [engine, project, initial]);

  return {
    shown,
    setParam: (name, value) => engine.setParam(name, value),
    getParams: () => engine.getParams(),
  };
}
