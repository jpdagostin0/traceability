import { useEffect, useState } from 'react';
import type { Engine } from '../engine/types';
import { showWhenReady } from '../project/open';
import type { SharedProject } from '../project/types';
import { setTheme, useColorMode } from '../theme/colorMode';
import { themeForMode } from '../theme/themes';
import type { EmbedOptions } from './options';

/**
 * Plays `project` in `engine` as `options` say: theme and loop follow the
 * options as they change; the start time and autoplay apply once, when the
 * project loads. The project lives in the engine only.
 */
export function useEmbedPlayer(engine: Engine, project: SharedProject | null, options: EmbedOptions) {
  const [initial] = useState(options);
  const mode = useColorMode();

  // The viewer's own theme choice stays stored as it was.
  useEffect(() => {
    if (options.theme !== 'auto') setTheme(themeForMode(options.theme).id, false);
  }, [options.theme]);

  useEffect(() => {
    engine.setDark(mode === 'dark');
  }, [engine, mode]);

  useEffect(() => {
    engine.setLoop(options.loop);
  }, [engine, options.loop]);

  useEffect(() => {
    if (!project) return;
    let live = true;
    engine.setSource(project.lua);
    engine.setFiles(project.files);
    engine.setAnnotations(project.annotations);
    void showWhenReady(engine, { time: initial.start, camera: project.camera }).then(() => {
      if (live && initial.autoplay) engine.play();
    });
    return () => {
      live = false;
    };
  }, [engine, project, initial]);
}
