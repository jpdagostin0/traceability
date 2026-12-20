import { memo, useContext, useEffect, useLayoutEffect, useMemo, useRef, useState, type RefObject } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState, StillOptions, ViewSpec } from '../engine/types';
import { FigureSceneReady } from './figureScene';
import { cachedStill, requestStill, sameView, stillKey, stillSize } from './stills';
import { resolveView, type ViewKeys } from './view';

/** How long a figure waits for scene revisions or resizes to settle before rendering again. */
const settle = 250;

type Shown = { key: string; url: string; error?: undefined } | { key: string; error: string; url?: undefined };

const selectCameraKnown = (s: EngineState) => s.camera !== null;
const selectRevision = (s: EngineState) => s.sceneRevision;
const selectCameraKeys = (s: EngineState) => s.info?.camera;

/** The displayed width of `ref`, rounded to 8 px so small resizes do not ask for new stills. */
function useWidth(ref: RefObject<HTMLElement | null>): number {
  const [width, setWidth] = useState(0);
  useLayoutEffect(() => {
    const element = ref.current!;
    const measure = () => setWidth(Math.ceil(element.getBoundingClientRect().width / 8) * 8);
    measure();
    const observer = new ResizeObserver(measure);
    observer.observe(element);
    return () => observer.disconnect();
  }, [ref]);
  return width;
}

/**
 * Renders the still for the latest `spec`/`size`/`revision`, one request at a
 * time: changes arriving while a still renders are coalesced into one more
 * request once it is done.
 */
function useStill(spec: ViewSpec, size: StillOptions | null, revision: number): { shown: Shown | null; key: string | null } {
  const engine = useEngine();
  const key = size ? stillKey(spec, size, revision) : null;
  const [shown, setShown] = useState<Shown | null>(() => {
    const url = key ? cachedStill(key) : null;
    return key && url ? { key, url } : null;
  });
  const latest = useRef({ spec, size, revision, key });
  latest.current = { spec, size, revision, key };
  const busy = useRef(false);
  const alive = useRef(true);
  const hasShown = shown !== null;

  useEffect(() => {
    alive.current = true;
    return () => {
      alive.current = false;
    };
  }, []);

  useEffect(() => {
    if (!key) return;
    const url = cachedStill(key);
    if (url) {
      setShown({ key, url });
      return;
    }
    const pump = () => {
      const { spec, size, revision, key } = latest.current;
      if (busy.current || !size || !key) return;
      busy.current = true;
      requestStill(engine, spec, size, revision)
        .then(
          (url): Shown => ({ key, url }),
          (error: unknown): Shown => ({ key, error: error instanceof Error ? error.message : String(error) }),
        )
        .then((result) => {
          busy.current = false;
          if (!alive.current) return;
          setShown(result);
          if (latest.current.key !== key) pump();
        });
    };
    const timer = window.setTimeout(pump, hasShown ? settle : 0);
    return () => window.clearTimeout(timer);
    // `hasShown` only picks the delay; it must not trigger a request by itself.
  }, [engine, key]);

  return { shown, key };
}

/**
 * A `\pview` figure: a still of the scene rendered by the engine, which
 * jumps the playhead and the camera to that view when clicked.
 */
export const PView = memo(function PView({ keys: source }: { keys: string }) {
  const engine = useEngine();
  const cameraKnown = useEngineState(selectCameraKnown);
  const revision = useEngineState(selectRevision);
  const keys = useMemo(() => JSON.parse(source) as ViewKeys, [source]);
  const cameraKeys = useEngineState(selectCameraKeys);
  const sceneReady = useContext(FigureSceneReady);
  // Missing camera keys follow the script's camera keyframes, else take the
  // camera the view had when the figure's scene was shown, not every later
  // move.
  const spec = useMemo(
    () => resolveView(keys, engine.getState().camera, engine.keyframedCamera),
    [keys, engine, cameraKnown, cameraKeys, sceneReady],
  );
  const box = useRef<HTMLDivElement>(null);
  const width = useWidth(box);
  // Nothing is rendered before the figure's scene is on the engine.
  const size = width > 0 && sceneReady ? stillSize(width) : null;
  const { shown, key } = useStill(spec, size, revision);
  const current = shown?.key === key;
  const standIn = shown?.url !== undefined && key !== null && (current || sameView(shown.key, key));
  const state = !current ? 'loading' : shown?.error !== undefined ? 'error' : 'ready';

  return (
    <div
      ref={box}
      className="tex-pview-box"
      style={{ width: `${keys.width * 100}%` }}
      data-state={state}
      data-view={JSON.stringify(spec)}
      data-width={keys.width}
      role="button"
      tabIndex={0}
      title="Show this view"
      aria-label={`Show the scene at t = ${spec.time} s`}
      onClick={() => engine.showView(spec)}
      onKeyDown={(event) => {
        if (event.key !== 'Enter' && event.key !== ' ') return;
        event.preventDefault();
        engine.showView(spec);
      }}
    >
      {standIn && <img className={`tex-pview-image${current ? '' : ' is-stale'}`} src={shown.url} alt="" draggable={false} />}
      {shown?.error !== undefined && current && (
        <div className="tex-pview-error" role="note">
          <i className="bi bi-exclamation-triangle" aria-hidden />
          <span>The view could not be rendered: {shown.error}</span>
        </div>
      )}
      {!standIn && state !== 'error' && (
        <div className="tex-pview-placeholder" aria-hidden>
          <span className="spinner-border spinner-border-sm" />
        </div>
      )}
    </div>
  );
});
