import '../viewport/viewport.css';
import './embed.css';
import { useEffect, useRef, useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { decodePayload } from '../project/codec';
import { shareUrl } from '../project/link';
import { showWhenReady } from '../project/open';
import { ProjectError, type SharedProject } from '../project/types';
import { formatSeconds } from '../shell/format';
import { useRoute } from '../shell/route';
import { Timeline } from '../shell/Timeline';
import { usePlaybackKeys } from '../shell/usePlaybackKeys';
import { RenderStatus } from '../viewport/RenderStatus';
import { setTheme, useColorMode } from '../theme/colorMode';
import { themeForMode } from '../theme/themes';
import { defaultEmbedOptions } from './options';

const selectPlaying = (s: EngineState) => s.playing;
const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;

/** The decoded `?s=` project, or why there is none. */
function useSharedProject(payload: string | null): { project: SharedProject | null; error: string | null } {
  const [state, setState] = useState<{ project: SharedProject | null; error: string | null }>({ project: null, error: null });
  useEffect(() => {
    if (payload === null) {
      setState({ project: null, error: 'This embed holds no project: copy its code again from Share > Embed.' });
      return;
    }
    let live = true;
    decodePayload(payload).then(
      (project) => live && setState({ project, error: null }),
      (error: unknown) => live && setState({ project: null, error: error instanceof ProjectError ? error.message : 'The project could not be opened.' }),
    );
    return () => {
      live = false;
    };
  }, [payload]);
  return state;
}

/** "Open in Traceability": the full playground with this project, in a new tab. */
function OpenLink({ href }: { href: string }) {
  return (
    <a className="embed-open" href={href} target="_blank" rel="noopener noreferrer" title="Open in Traceability" data-testid="embed-open">
      <i className="bi bi-box-arrow-up-right" aria-hidden />
      <span className="embed-open-label">Open in Traceability</span>
    </a>
  );
}

/** Play, time and scrubber over the bottom of the render. */
function EmbedControls({ openHref }: { openHref: string }) {
  const engine = useEngine();
  const playing = useEngineState(selectPlaying);
  const info = useEngineState(selectInfo);
  const time = useEngineState(selectTime);
  const label = playing ? 'Pause' : 'Play';
  return (
    <div className="embed-controls" data-testid="embed-controls">
      <button
        type="button"
        className="btn btn-play"
        onClick={() => (playing ? engine.pause() : engine.play())}
        disabled={!info}
        title={label}
        aria-label={label}
        data-testid="embed-play"
      >
        <i className={`bi ${playing ? 'bi-pause-fill' : 'bi-play-fill'}`} aria-hidden />
      </button>
      <span className="readout readout-clock" title="Current time / duration">
        <span className="readout-value">{formatSeconds(time)}</span>
        <span className="readout-muted embed-duration"> / {info ? formatSeconds(info.duration) : '–'}</span>
      </span>
      <Timeline curve={false} />
      <OpenLink href={openHref} />
    </div>
  );
}

/**
 * `?s=<payload>#/embed?<options>`: the project's Render view filling the
 * page, for iframes on other sites. The project lives in the engine only;
 * the editors, files and saved work are never loaded or written.
 */
export function EmbedPage({ payload }: { payload: string | null }) {
  const engine = useEngine();
  const route = useRoute();
  const options = route.page === 'embed' ? route.options : defaultEmbedOptions;
  // Start time and autoplay apply once, when the project loads.
  const [initial] = useState(options);
  const mode = useColorMode();
  const playing = useEngineState(selectPlaying);
  const { project, error } = useSharedProject(payload);
  const host = useRef<HTMLDivElement>(null);
  usePlaybackKeys(options.controls);

  useEffect(() => engine.mount(host.current!), [engine]);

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

  const openHref = payload === null ? `${window.location.origin}${window.location.pathname}#/` : shareUrl(payload, window.location, '#/');

  return (
    <div className={`embed${playing ? ' is-playing' : ''}`} data-testid="embed">
      <div className="pl-viewport embed-view">
        <div ref={host} className={`embed-host${options.interactive ? '' : ' is-static'}`} data-testid="embed-render" />
        {error ? (
          <div className="pl-viewport-status">
            <div className="alert alert-danger small mb-0" role="alert">
              {error}
            </div>
          </div>
        ) : (
          <RenderStatus problems action={<OpenLink href={openHref} />} />
        )}
      </div>
      {options.controls ? (
        <EmbedControls openHref={openHref} />
      ) : (
        <div className="embed-corner">
          <OpenLink href={openHref} />
        </div>
      )}
    </div>
  );
}
