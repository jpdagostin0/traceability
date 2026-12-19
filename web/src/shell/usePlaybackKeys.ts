import { useEffect } from 'react';
import { useEngine } from '../engine/react';
import { narrationSettings } from '../narration/settings';

/** Keys typed here belong to someone else: editors, form fields, buttons and links. */
function ownedByTarget(target: EventTarget | null, key: string): boolean {
  if (!(target instanceof Element)) return false;
  if (target.closest('input, textarea, select, [contenteditable=""], [contenteditable="true"], .cm-editor')) return true;
  return key === ' ' && target.closest('button, a[href], [role="button"]') !== null;
}

/**
 * Space toggles playback; the arrow keys step one frame and Home/End jump
 * to the ends of the timeline; C toggles a narrated scene's subtitles. Inactive while `enabled` is false.
 */
export function usePlaybackKeys(enabled: boolean) {
  const engine = useEngine();

  useEffect(() => {
    if (!enabled) return;
    const keydown = (event: KeyboardEvent) => {
      if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return;
      if (ownedByTarget(event.target, event.key)) return;
      const { info, time, playing } = engine.getState();
      if (!info) return;
      const step = 1 / (info.fps > 0 ? info.fps : 30);
      const seek = (t: number) => {
        if (playing) engine.pause();
        engine.seek(Math.min(Math.max(t, 0), info.duration));
      };
      switch (event.key) {
        case ' ':
          if (event.repeat) break;
          if (playing) engine.pause();
          else engine.play();
          break;
        case 'ArrowLeft':
          seek(time - step);
          break;
        case 'ArrowRight':
          seek(time + step);
          break;
        case 'Home':
          seek(0);
          break;
        case 'End':
          seek(info.duration);
          break;
        case 'c':
        case 'C':
          if (engine.getState().narration === null) return;
          narrationSettings.set({ subtitles: !narrationSettings.get().subtitles });
          break;
        default:
          return;
      }
      event.preventDefault();
    };
    window.addEventListener('keydown', keydown);
    return () => window.removeEventListener('keydown', keydown);
  }, [engine, enabled]);
}
