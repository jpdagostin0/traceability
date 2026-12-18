import '../viewport/viewport.css';
import './embed.css';
import { useEffect, useRef } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { shareUrl } from '../project/link';
import { useRoute } from '../shell/route';
import { usePlaybackKeys } from '../shell/usePlaybackKeys';
import { useColorMode } from '../theme/colorMode';
import { ParamsPanel } from '../viewport/ParamsPanel';
import { RenderStatus } from '../viewport/RenderStatus';
import { EmbedControls, OpenLink } from './EmbedControls';
import { defaultEmbedOptions } from './options';
import { useSharedProject } from './sharedProject';
import { useEmbedPlayer } from './useEmbedPlayer';

const selectPlaying = (s: EngineState) => s.playing;

/**
 * `?s=<payload>#/embed?<options>`: the project's Render view filling the
 * page, for iframes on other sites. The project lives in the engine only;
 * the editors, files and saved work are never loaded or written.
 */
export function EmbedPage({ payload }: { payload: string | null }) {
  const engine = useEngine();
  const route = useRoute();
  const options = route.page === 'embed' ? route.options : defaultEmbedOptions;
  const mode = useColorMode();
  const playing = useEngineState(selectPlaying);
  const { project, error } = useSharedProject(payload);
  const host = useRef<HTMLDivElement>(null);
  usePlaybackKeys(options.controls);
  useEmbedPlayer(engine, project, options);

  useEffect(() => engine.mount(host.current!), [engine]);

  // The full app opens in the theme the embed shows.
  const openHref = shareUrl(payload, { hash: '#/', theme: mode });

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
        {options.params && <ParamsPanel />}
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
