import "../viewport/viewport.css";
import "./embed.css";
import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { useEngine, useEngineState } from "../engine/react";
import type { EngineState } from "../engine/types";
import { shareUrl } from "../project/link";
import { useRoute } from "../shell/route";
import { usePlaybackKeys } from "../shell/usePlaybackKeys";
import { useColorMode } from "../theme/colorMode";
import { NarrationOverlay } from "../narration/NarrationOverlay";
import { narrationSettings } from "../narration/settings";
import { ParamsPanel } from "../viewport/ParamsPanel";
import { RenderRegion, useSceneText } from "../viewport/access/RenderRegion";
import { RenderStatus } from "../viewport/RenderStatus";
import { EmbedControls, OpenLink } from "./EmbedControls";
import { EmbedPoster } from "./EmbedPoster";
import { defaultEmbedOptions } from "./options";
import { useSharedProject } from "./sharedProject";
import { useEmbedPlayer } from "./useEmbedPlayer";
import { usePlayerApi } from "./usePlayerApi";
import { usePoster } from "./usePoster";

const selectPlaying = (s: EngineState) => s.playing;
const selectStatus = (s: EngineState) => s.status;
const selectStatusMessage = (s: EngineState) => s.statusMessage;
const selectLoaded = (s: EngineState) => s.info !== null || s.problem !== null;

/**
 * `?s=<payload>#/embed?<options>`: the project's Render view filling the
 * page, for iframes on other sites. The project lives in the engine only;
 * the editors, files and saved work are never loaded or written. With
 * `start=click` (the default) a poster of the start time stands in until
 * its play button loads the 3D view; without WebGPU the poster stays, with
 * the reason under it.
 */
export function EmbedPage({ payload }: { payload: string | null }) {
  const engine = useEngine();
  const route = useRoute();
  const options = route.page === "embed" ? route.options : defaultEmbedOptions;
  const mode = useColorMode();
  const playing = useEngineState(selectPlaying);
  const status = useEngineState(selectStatus);
  const statusMessage = useEngineState(selectStatusMessage);
  const { title, description } = useSceneText({
    description: options.description,
  });
  const loaded = useEngineState(selectLoaded);
  const { project, error } = useSharedProject(payload);
  const host = useRef<HTMLDivElement>(null);
  const view = useRef<HTMLDivElement>(null);
  const [started, setStarted] = useState(options.launch === "auto");
  const [playWhenShown, setPlayWhenShown] = useState(false);
  usePlaybackKeys(options.controls && started);
  // The page's own subtitle choice, not stored: the viewer's toggles are.
  useEffect(() => {
    if (!options.captions) narrationSettings.preset({ subtitles: false });
  }, [options.captions]);
  const { shown, setParam, getParams } = useEmbedPlayer(
    engine,
    project,
    options
  );

  const blocked = status === "unsupported" || status === "failed";
  const posterUrl = usePoster(
    engine,
    project,
    options.start,
    mode,
    view,
    !started || blocked
  );

  useEffect(() => engine.mount(host.current!), [engine]);

  /** Loads the 3D view; `play` plays once it shows the start time (autoplay does anyway). */
  const start = useCallback(
    (play: boolean) => {
      engine.startView();
      setStarted(true);
      if (play) setPlayWhenShown(true);
    },
    [engine]
  );

  // A host page drives the player through postMessage (and embed.js).
  usePlayerApi(engine, {
    started,
    start,
    loaded: project !== null && loaded,
    setParam: (name, value) => {
      if (!getParams().specs.some((spec) => spec.name === name)) return false;
      setParam(name, value);
      return true;
    },
  });

  useEffect(() => {
    if (!shown || !playWhenShown) return;
    setPlayWhenShown(false);
    engine.play();
  }, [engine, shown, playWhenShown]);

  // The full app opens in the theme the embed shows.
  const openHref = shareUrl(payload, { hash: "#/", theme: mode });
  const posterInstead = blocked && posterUrl !== null;

  let overlay: ReactNode;
  if (error) {
    overlay = (
      <div className="pl-viewport-status">
        <div className="alert alert-danger small mb-0" role="alert">
          {error}
        </div>
      </div>
    );
  } else if (posterInstead) {
    const caption = (
      <>
        <span>{statusMessage}</span> <OpenLink href={openHref} />
      </>
    );
    overlay = (
      <EmbedPoster
        url={posterUrl}
        title={title}
        description={description}
        caption={caption}
      />
    );
  } else if (!started && !blocked) {
    overlay = (
      <>
        <EmbedPoster
          url={posterUrl}
          title={title}
          description={description}
          onStart={() => start(false)}
          startLabel={options.autoplay ? "Play" : "Start the 3D view"}
        />
        <RenderStatus problems />
      </>
    );
  } else {
    overlay = <RenderStatus problems action={<OpenLink href={openHref} />} />;
  }

  return (
    <main className={`embed${playing ? " is-playing" : ""}`} data-testid="embed">
      <div ref={view} className="pl-viewport embed-view">
        <RenderRegion
          hostRef={host}
          className={`embed-host${options.interactive ? "" : " is-static"}`}
          camera={options.interactive}
          description={options.description}
          testId="embed-render"
        />
        {overlay}
        {options.params && started && !blocked && <ParamsPanel />}
        {started && !blocked && <NarrationOverlay />}
      </div>
      {options.controls && started && !blocked ? (
        <EmbedControls openHref={openHref} camera={options.interactive} />
      ) : (
        !posterInstead && (
          <div className="embed-corner">
            <OpenLink href={openHref} />
          </div>
        )
      )}
    </main>
  );
}
