import { useEffect, useMemo, useRef, useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState, ScriptInfo } from '../engine/types';
import { narrationSettings, voiceChoice } from '../narration/settings';
import { sharedVoice } from '../narration/voice';
import { parseNarration } from '../narration/vtt';
import type { RenderProgress } from './render';
import { defaultFps, evenSize, fileName, frameCount, validate, type VideoSettings, type VideoSize } from './settings';
import { sizeKey, VideoFields, type VideoForm } from './VideoFields';

type Phase =
  | { kind: 'form' }
  | { kind: 'rendering'; progress: RenderProgress | null }
  | { kind: 'done'; name: string; bytes: number; seconds: number; subtitles: string | null; note: string | null }
  | { kind: 'failed'; message: string };

const defaultSize = { width: 1920, height: 1080 };

const selectNarration = (s: EngineState) => s.narration;

/** The encoder and muxer load with the first dialog, not with the page. */
const loadRender = () => import('./render');

/** The viewport tile's size in device pixels, or 1920 x 1080 when it is not on screen. */
function viewportSize(): VideoSize {
  const host = document.querySelector('.pl-viewport-host');
  const rect = host?.getBoundingClientRect();
  if (!rect || rect.width < 2 || rect.height < 2) return defaultSize;
  return evenSize(rect.width * devicePixelRatio, rect.height * devicePixelRatio);
}

function toSettings(form: VideoForm, info: ScriptInfo, viewport: VideoSize): VideoSettings {
  const [width, height] = form.size.split('x').map(Number);
  return {
    start: form.whole ? 0 : Number(form.start),
    end: form.whole ? info.duration : Number(form.end),
    fps: Number(form.fps),
    size: form.size === 'viewport' ? viewport : { width, height },
    format: form.format,
    quality: form.quality,
    annotations: form.annotations,
  };
}

function formatBytes(bytes: number): string {
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(0)} KB`;
  return `${(bytes / 1024 / 1024).toFixed(1)} MB`;
}

function formatDuration(ms: number): string {
  const seconds = Math.max(0, Math.round(ms / 1000));
  return seconds < 60 ? `${seconds} s` : `${Math.floor(seconds / 60)} min ${seconds % 60} s`;
}

function save(blob: Blob, name: string) {
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = name;
  link.click();
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
}

function Progress({ progress }: { progress: RenderProgress | null }) {
  if (progress?.voice) {
    const { done, total } = progress.voice;
    return (
      <div className="video-progress">
        <div className="progress" role="progressbar" aria-label="Voice progress" aria-valuenow={Math.round((100 * done) / Math.max(1, total))} aria-valuemin={0} aria-valuemax={100}>
          <div className="progress-bar" style={{ width: `${(100 * done) / Math.max(1, total)}%` }} />
        </div>
        <div className="video-progress-text" data-testid="video-progress">
          <span>
            Voice: cue {done} / {total}
          </span>
        </div>
      </div>
    );
  }
  const done = progress?.done ?? 0;
  const frames = progress?.frames ?? 1;
  const percent = (done / frames) * 100;
  const left = progress && done > 0 ? (progress.elapsed / done) * (frames - done) : null;
  return (
    <div className="video-progress">
      <div
        className="progress"
        role="progressbar"
        aria-label="Render progress"
        aria-valuenow={Math.round(percent)}
        aria-valuemin={0}
        aria-valuemax={100}
      >
        <div className="progress-bar" style={{ width: `${percent}%` }} />
      </div>
      <div className="video-progress-text" data-testid="video-progress">
        <span>
          Frame {done} / {progress?.frames ?? '…'}
        </span>
        <span>{left === null ? 'Starting…' : `${formatDuration(left)} left`}</span>
      </div>
    </div>
  );
}

/** Settings, progress and result of rendering the timeline to a video file. */
export function VideoDialog({ info, onClose }: { info: ScriptInfo; onClose(): void }) {
  const engine = useEngine();
  const dialog = useRef<HTMLDialogElement>(null);
  const abort = useRef<AbortController | null>(null);
  const viewport = useMemo(viewportSize, []);
  const [form, setForm] = useState<VideoForm>(() => ({
    whole: true,
    start: '0',
    end: String(info.duration),
    fps: String(defaultFps),
    size: sizeKey(defaultSize),
    format: 'mp4',
    quality: 'high',
    annotations: true,
  }));
  const [encodable, setEncodable] = useState<VideoSettings['format'][] | null>(null);
  const [phase, setPhase] = useState<Phase>({ kind: 'form' });
  const narrationSource = useEngineState(selectNarration);
  const cues = useMemo(() => (narrationSource === null ? [] : parseNarration(narrationSource).cues), [narrationSource]);
  const [narrate, setNarrate] = useState(true);
  const narrated = cues.length > 0 && narrate;
  const settings = toSettings(form, info, viewport);
  const problem = validate(settings, info.duration);
  const frames = frameCount(settings.start, settings.end, settings.fps);

  useEffect(() => {
    if (dialog.current && !dialog.current.open) dialog.current.showModal();
    return () => abort.current?.abort();
  }, []);

  const { width, height } = settings.size;
  const { quality } = settings;
  useEffect(() => {
    let current = true;
    setEncodable(null);
    void loadRender()
      .then(({ encodableFormats }) => encodableFormats({ width, height }, quality))
      .then((list) => {
        if (!current) return;
        setEncodable(list);
        setForm((form) => (list.length > 0 && !list.includes(form.format) ? { ...form, format: list[0] } : form));
      })
      .catch(() => current && setEncodable([]));
    return () => {
      current = false;
    };
  }, [width, height, quality]);

  const unsupported = encodable !== null && !encodable.includes(form.format);
  const rendering = phase.kind === 'rendering';

  const start = async () => {
    const controller = new AbortController();
    abort.current = controller;
    setPhase({ kind: 'rendering', progress: null });
    const started = performance.now();
    try {
      const { renderVideo } = await loadRender();
      const voice = sharedVoice();
      const { speed } = narrationSettings.get();
      const choice = voiceChoice(narrationSettings.get());
      const result = await renderVideo(engine, settings, {
        signal: controller.signal,
        onProgress: (progress) => setPhase({ kind: 'rendering', progress }),
        narration: narrated ? { cues, speed, speak: (texts, rate, signal) => voice.speak(texts, choice, rate, signal) } : undefined,
      });
      const name = fileName(info.title, settings.format);
      save(result.video, name);
      setPhase({
        kind: 'done',
        name,
        bytes: result.video.size,
        seconds: (performance.now() - started) / 1000,
        subtitles: result.subtitles,
        note: result.note,
      });
    } catch (error) {
      if (controller.signal.aborted) setPhase({ kind: 'form' });
      else setPhase({ kind: 'failed', message: error instanceof Error ? error.message : String(error) });
    } finally {
      abort.current = null;
    }
  };

  return (
    <dialog
      ref={dialog}
      className="video-dialog"
      aria-labelledby="video-dialog-title"
      onCancel={(e) => {
        // Escape closes the form, but never drops a render half way.
        e.preventDefault();
        if (!rendering) onClose();
      }}
      onClose={() => {
        // The browser may close a modal anyway after repeated Escapes.
        abort.current?.abort();
        onClose();
      }}
    >
      <form
        onSubmit={(e) => {
          e.preventDefault();
          if (!rendering && !problem && !unsupported) void start();
        }}
      >
        <h2 className="video-dialog-title" id="video-dialog-title">
          <i className="bi bi-film" aria-hidden /> Render video
        </h2>

        {phase.kind === 'rendering' ? (
          <Progress progress={phase.progress} />
        ) : (
          <>
            <VideoFields form={form} onChange={(patch) => setForm({ ...form, ...patch })} duration={info.duration} viewport={viewport} encodable={encodable} />
            {cues.length > 0 && (
              <div className="form-check video-narration">
                <input
                  className="form-check-input"
                  type="checkbox"
                  id="video-narration"
                  checked={narrate}
                  onChange={() => setNarrate(!narrate)}
                  data-testid="video-narration"
                />
                <label className="form-check-label" htmlFor="video-narration">
                  Narration: voice and subtitles (the scene holds where the voice needs longer)
                </label>
              </div>
            )}
          </>
        )}

        <div className="video-summary" data-testid="video-summary">
          {problem ??
            (encodable !== null && encodable.length === 0
              ? 'This browser cannot encode video (no WebCodecs encoder for H.264 or VP9).'
              : narrated
                ? `${(frames / settings.fps).toFixed(2)} s of scene and its narration at ${settings.size.width} × ${settings.size.height}`
                : `${frames} frames, ${(frames / settings.fps).toFixed(2)} s at ${settings.size.width} × ${settings.size.height}`)}
        </div>
        {phase.kind === 'done' && (
          <div className="alert alert-success video-alert" role="status">
            Saved {phase.name} ({formatBytes(phase.bytes)} in {phase.seconds.toFixed(1)} s)
            {phase.note && <> {phase.note}</>}
            {phase.subtitles && (
              <>
                {' '}
                <button
                  type="button"
                  className="btn btn-link btn-sm p-0 align-baseline"
                  onClick={() => save(new Blob([phase.subtitles!], { type: 'text/vtt' }), phase.name.replace(/\.[a-z0-9]+$/, '.vtt'))}
                  data-testid="video-subtitles"
                >
                  Save the subtitles (.vtt)
                </button>
              </>
            )}
          </div>
        )}
        {phase.kind === 'failed' && (
          <div className="alert alert-danger video-alert" role="alert">
            {phase.message}
          </div>
        )}

        <div className="video-actions">
          {rendering ? (
            <button type="button" className="btn btn-sm btn-outline-danger" onClick={() => abort.current?.abort()}>
              Cancel
            </button>
          ) : (
            <>
              <button type="button" className="btn btn-sm btn-outline-secondary" onClick={onClose}>
                Close
              </button>
              <button type="submit" className="btn btn-sm btn-primary" disabled={!!problem || unsupported || encodable?.length === 0}>
                <i className="bi bi-record-circle" aria-hidden /> Render
              </button>
            </>
          )}
        </div>
      </form>
    </dialog>
  );
}
