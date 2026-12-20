import { useCallback, useEffect, useRef, useState, type RefObject } from 'react';
import { useEngine } from '../engine/react';
import { followTarget, passageIndex, reachedStop, shouldScroll } from './follow';
import { readLayout, type Layout } from './passages';
import { readerSettings } from './readerSettings';

const reducedMotion = () => window.matchMedia?.('(prefers-reduced-motion: reduce)').matches ?? false;

/** Keys that scroll a focused pane. Space, the arrows left/right, Home and End drive playback. */
const scrollKeys = new Set(['PageUp', 'PageDown', 'ArrowUp', 'ArrowDown']);

export interface FollowVideo {
  following: boolean;
  /** Follow the video again and scroll to the current passage now. */
  resume(): void;
  /** Seek the scene to `time` and follow it (a time chip's click). */
  seek(time: number): void;
}

/**
 * Scrolls the reader's text pane `pane` with the scene: the passage for the
 * current time stays in view and is marked by `rule` (a left bar). The
 * reader's own scrolling, a text selection or an in-page link stops
 * following until `resume`. With "Pause at questions" on, playback pauses
 * where a passage ending in a question gives way to the next.
 */
export function useFollowVideo(pane: RefObject<HTMLElement | null>, rule: RefObject<HTMLElement | null>, ready: boolean): FollowVideo {
  const engine = useEngine();
  const [following, setFollowing] = useState(true);
  const followingRef = useRef(true);
  followingRef.current = following;
  const layout = useRef<Layout | null>(null);
  const dirty = useRef(true);
  const lastTarget = useRef<number | null>(null);
  const update = useRef<(force: boolean) => void>(() => {});

  useEffect(() => {
    const element = pane.current;
    if (!element || !ready) return;
    let lastTime = engine.getState().time;
    let lastInfo = engine.getState().info;
    let lastIndex = -2;
    let handledStop: number | null = null;

    const measure = () => {
      if (!dirty.current && layout.current) return layout.current;
      layout.current = readLayout(element, engine.getState().info?.sections ?? []);
      dirty.current = false;
      lastIndex = -2;
      // For tests and curious readers: where "Pause at questions" stops.
      element.dataset.stops = (layout.current?.questions ?? []).map((q) => q.stop.toFixed(2)).join(' ');
      return layout.current;
    };

    const scrollTo = (top: number, force: boolean) => {
      const current = element.scrollTop;
      if (!force && lastTarget.current !== null && !shouldScroll(lastTarget.current, top)) return;
      lastTarget.current = top;
      if (!shouldScroll(current, top, 2)) return;
      element.scrollTo({ top, behavior: reducedMotion() ? 'auto' : 'smooth' });
    };

    const head = () => element.querySelector<HTMLElement>('.demos-reader-head')?.offsetHeight ?? 0;

    const showRule = (passage: { top: number; bottom: number } | null, left: number) => {
      const bar = rule.current;
      if (!bar) return;
      if (!passage) {
        bar.hidden = true;
        return;
      }
      bar.hidden = false;
      bar.style.transform = `translate(${left}px, ${passage.top}px)`;
      bar.style.height = `${Math.max(0, passage.bottom - passage.top)}px`;
    };

    update.current = (force: boolean) => {
      const state = engine.getState();
      const current = measure();
      if (!current || !state.info) return;
      const index = passageIndex(current.passages, state.time);
      if (index !== lastIndex || force) {
        lastIndex = index;
        showRule(current.passages[index] ?? null, current.ruleLeft);
        element.dataset.passage = String(index);
      }
      if (!followingRef.current) return;
      const target = followTarget(current.passages, state.time, state.info.duration, {
        viewport: element.clientHeight,
        inset: head(),
        max: element.scrollHeight - element.clientHeight,
      });
      scrollTo(target, force);
    };

    const onState = () => {
      const state = engine.getState();
      if (state.info !== lastInfo) {
        lastInfo = state.info;
        dirty.current = true;
      }
      if (state.time === lastTime) return;
      const from = lastTime;
      lastTime = state.time;
      if (handledStop !== null && Math.abs(state.time - handledStop) > 0.5) handledStop = null;
      if (state.playing && readerSettings.get().pauseAtQuestions) {
        const stops = (measure()?.questions ?? []).map((q) => q.stop);
        const stop = reachedStop(stops, from, state.time);
        if (stop !== null && stop !== handledStop) {
          handledStop = stop;
          engine.pause();
          const question = measure()?.questions.find((q) => q.stop === stop);
          setFollowing(false);
          followingRef.current = false;
          question?.block.scrollIntoView({ behavior: reducedMotion() ? 'auto' : 'smooth', block: 'center' });
          update.current(true);
          return;
        }
      }
      update.current(false);
    };

    const stop = () => {
      if (!followingRef.current) return;
      followingRef.current = false;
      setFollowing(false);
    };
    const onKey = (event: KeyboardEvent) => {
      if (scrollKeys.has(event.key)) stop();
    };
    const onPointer = (event: PointerEvent) => {
      // The scrollbar: a press on the pane itself, right of its content.
      if (event.target === element && event.offsetX >= element.clientWidth) stop();
      if (event.target instanceof Element && event.target.closest('a[href^="#"]')) stop();
    };
    const onSelection = () => {
      const selection = document.getSelection();
      if (selection && !selection.isCollapsed && selection.anchorNode && element.contains(selection.anchorNode)) stop();
    };
    const markDirty = () => {
      dirty.current = true;
      const next = element.querySelector('.tex-page');
      if (next && next !== observedPage) {
        observedPage = next;
        sizes.observe(next);
      }
    };
    const relayout = () => {
      dirty.current = true;
      update.current(false);
    };

    element.addEventListener('wheel', stop, { passive: true });
    element.addEventListener('touchmove', stop, { passive: true });
    element.addEventListener('keydown', onKey);
    element.addEventListener('pointerdown', onPointer);
    document.addEventListener('selectionchange', onSelection);
    const mutations = new MutationObserver(markDirty);
    mutations.observe(element, { childList: true, subtree: true, attributes: true, attributeFilter: ['data-at-time', 'data-at-section', 'data-view'] });
    const sizes = new ResizeObserver(relayout);
    sizes.observe(element);
    let observedPage = element.querySelector('.tex-page');
    if (observedPage) sizes.observe(observedPage);
    const unsubscribe = engine.subscribe(onState);
    relayout();
    return () => {
      unsubscribe();
      sizes.disconnect();
      mutations.disconnect();
      element.removeEventListener('wheel', stop);
      element.removeEventListener('touchmove', stop);
      element.removeEventListener('keydown', onKey);
      element.removeEventListener('pointerdown', onPointer);
      document.removeEventListener('selectionchange', onSelection);
      update.current = () => {};
    };
  }, [engine, pane, rule, ready]);

  const resume = useCallback(() => {
    followingRef.current = true;
    setFollowing(true);
    lastTarget.current = null;
    update.current(true);
  }, []);

  const seek = useCallback(
    (time: number) => {
      followingRef.current = true;
      setFollowing(true);
      lastTarget.current = null;
      engine.seek(time);
      update.current(true);
    },
    [engine],
  );

  return { following, resume, seek };
}
