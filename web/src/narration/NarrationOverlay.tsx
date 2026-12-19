// Narrated views: the hidden transcript the browser can translate, the
// subtitle read from it, and the voice and subtitle controls.
import './narration.css';
import { useEffect, useId, useRef, useState, useSyncExternalStore, type RefObject } from 'react';
import { useEngine } from '../engine/react';
import { usePopover } from '../shell/usePopover';
import { overlayStack } from './overlayStack';
import { canReshape } from './pitch';
import { narrationFor, type NarrationView } from './session';
import { curatedSpeakers, narrationSettings, speakerCount, useNarrationSettings } from './settings';
import type { NarrationCue } from './vtt';

/** The shared engine's narration: cues, what speaks and the voice's state. */
export function useNarration(): NarrationView {
  const session = narrationFor(useEngine());
  return useSyncExternalStore(session.subscribe, session.getView, session.getView);
}

/** Every cue as its own element, in the page but visually hidden, so the browser's translator sees it. */
function Transcript({ cues, root }: { cues: NarrationCue[]; root: RefObject<HTMLDivElement | null> }) {
  return (
    <div className="narration-transcript" lang="en" ref={root} data-testid="narration-transcript" aria-hidden>
      {cues.map((cue, i) => (
        <p key={i} data-start={cue.start} data-end={cue.end}>
          {cue.text}
        </p>
      ))}
    </div>
  );
}

/** The text of the transcript's cue `index` as the page shows it now (translated or not); null when gone. */
function useCueText(root: RefObject<HTMLDivElement | null>, index: number | null, shown: boolean): string | null {
  const [, setVersion] = useState(0);
  // `shown`: the transcript mounts when the overlay shows, so observe it again then.
  useEffect(() => {
    const element = root.current;
    if (!element) return;
    const changed = () => setVersion((v) => v + 1);
    changed();
    const observer = new MutationObserver(changed);
    observer.observe(element, { subtree: true, childList: true, characterData: true });
    return () => observer.disconnect();
  }, [root, shown]);
  if (index === null) return null;
  return root.current?.children[index]?.textContent?.trim() || null;
}

/**
 * The subtitle over a narrated render, and the transcript it reads from.
 * Shows the cue being spoken (or, without a voice, the one the playhead is
 * in). Renders nothing for scenes without narration.
 */
export function NarrationOverlay() {
  const { cues, narrator, voice } = useNarration();
  const { subtitles, muted } = useNarrationSettings();
  const transcript = useRef<HTMLDivElement>(null);
  const [id] = useState(() => Symbol('narration overlay'));
  useEffect(() => overlayStack.push(id), [id]);
  // Another overlay (a reader page over the hidden playground) shows the narration.
  const shown = useSyncExternalStore(overlayStack.subscribe, overlayStack.top, overlayStack.top) === id && cues.length > 0;
  const text = useCueText(transcript, narrator.active, shown);
  if (!shown) return null;
  const loading = !muted && narrator.waiting && voice.state === 'loading';
  const percent = loading && voice.total > 0 ? Math.round((100 * voice.loaded) / voice.total) : null;
  return (
    <>
      <Transcript cues={cues} root={transcript} />
      <div className="narration-overlay" translate="no" data-testid="narration-overlay">
        {loading && (
          <div className="narration-status" role="status">
            <span className="spinner-border spinner-border-sm" aria-hidden /> Loading the voice{percent !== null && ` ${percent}%`}
          </div>
        )}
        {subtitles && text && (
          <p className="narration-subtitle" data-testid="narration-subtitle" data-cue={narrator.active ?? undefined}>
            <span>{text}</span>
          </p>
        )}
      </div>
    </>
  );
}

/** The CC toggle and the voice menu for a narrated scene's control bar; nothing without narration. */
export function NarrationControls({ placement = 'above' }: { placement?: 'above' | 'below' }) {
  const { cues } = useNarration();
  const settings = useNarrationSettings();
  if (cues.length === 0) return null;
  const cc = settings.subtitles ? 'Hide subtitles (C)' : 'Show subtitles (C)';
  return (
    <>
      <button
        type="button"
        className={`btn btn-icon${settings.subtitles ? ' active' : ''}`}
        onClick={() => narrationSettings.set({ subtitles: !settings.subtitles })}
        title={cc}
        aria-label="Subtitles"
        aria-pressed={settings.subtitles}
        data-testid="narration-cc"
      >
        <i className={`bi ${settings.subtitles ? 'bi-badge-cc-fill' : 'bi-badge-cc'}`} aria-hidden />
      </button>
      <VoiceMenu placement={placement} />
    </>
  );
}

/** Voice on/off, speaker and speed, with the voice's credit. */
function VoiceMenu({ placement }: { placement: 'above' | 'below' }) {
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  const settings = useNarrationSettings();
  const { voice } = useNarration();
  const id = useId();
  const curated = curatedSpeakers.some((s) => s.id === settings.speaker);
  const reshapable = canReshape(settings.speaker);
  const [more, setMore] = useState(!curated);
  const label = settings.muted ? 'Voice (off)' : 'Voice';
  const backend = voice.state === 'ready' ? (voice.backend === 'webgpu' ? 'on the GPU' : 'on the CPU') : null;
  return (
    <div className="narration-menu" ref={root}>
      <button
        type="button"
        className="btn btn-icon"
        onClick={() => setOpen(!open)}
        title={label}
        aria-label={label}
        aria-expanded={open}
        aria-controls={open ? id : undefined}
        data-testid="narration-voice"
      >
        <i className={`bi ${settings.muted ? 'bi-volume-mute' : 'bi-volume-up'}`} aria-hidden />
      </button>
      {open && (
        <div id={id} className={`narration-panel is-${placement}`} role="dialog" aria-label="Voice" data-testid="narration-panel">
          <label className="narration-row">
            <input
              type="checkbox"
              className="form-check-input"
              checked={!settings.muted}
              onChange={(e) => narrationSettings.set({ muted: !e.target.checked })}
              data-testid="narration-voice-on"
            />
            Read the narration aloud
          </label>
          <label className="narration-row">
            <span className="narration-label">Voice</span>
            <select
              className="form-select form-select-sm"
              value={more ? 'more' : settings.speaker}
              onChange={(e) => {
                if (e.target.value === 'more') setMore(true);
                else {
                  setMore(false);
                  narrationSettings.set({ speaker: Number(e.target.value) });
                }
              }}
              data-testid="narration-speaker"
            >
              {curatedSpeakers.map((s) => (
                <option key={s.id} value={s.id}>
                  {s.name} ({s.id})
                </option>
              ))}
              <option value="more">More voices…</option>
            </select>
          </label>
          {more && (
            <label className="narration-row">
              <span className="narration-label">Speaker</span>
              <input
                type="number"
                className="form-control form-control-sm"
                min={0}
                max={speakerCount - 1}
                value={settings.speaker}
                onChange={(e) => {
                  const speaker = Math.round(Number(e.target.value));
                  if (Number.isFinite(speaker) && speaker >= 0 && speaker < speakerCount) narrationSettings.set({ speaker });
                }}
                data-testid="narration-speaker-id"
              />
              <span className="narration-hint">0–{speakerCount - 1}</span>
            </label>
          )}
          <label className="narration-row" title={reshapable ? undefined : 'Only the curated voices are calibrated for it.'}>
            <input
              type="checkbox"
              className="form-check-input"
              checked={settings.grantPitch && reshapable}
              disabled={!reshapable}
              onChange={(e) => narrationSettings.set({ grantPitch: e.target.checked })}
              data-testid="narration-grant-pitch"
            />
            Grant-like pitch
          </label>
          <label className="narration-row">
            <span className="narration-label">Speed</span>
            <input
              type="range"
              className="form-range"
              min={0.75}
              max={1.5}
              step={0.05}
              value={settings.speed}
              onChange={(e) => narrationSettings.set({ speed: Number(e.target.value) })}
              data-testid="narration-speed"
            />
            <span className="narration-hint">{settings.speed.toFixed(2)}×</span>
          </label>
          <p className="narration-credit">
            Voice:{' '}
            <a href="https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/libritts_r" target="_blank" rel="noopener noreferrer">
              Piper libritts_r
            </a>{' '}
            (
            <a href="https://creativecommons.org/licenses/by/4.0/" target="_blank" rel="noopener noreferrer">
              CC BY 4.0
            </a>
            ), synthesised in your browser{backend && ` ${backend}`}
            {settings.grantPitch && reshapable && (
              <>
                , pitch reshaped with the{' '}
                <a href="https://github.com/mmorise/World" target="_blank" rel="noopener noreferrer">
                  WORLD
                </a>{' '}
                vocoder (
                <a href={`${import.meta.env.BASE_URL}licenses/world.txt`} target="_blank" rel="noopener noreferrer">
                  modified BSD
                </a>
                )
              </>
            )}
            .
            {voice.state === 'failed' && <span className="narration-error"> The voice could not load: {voice.message}</span>}
          </p>
        </div>
      )}
    </div>
  );
}
