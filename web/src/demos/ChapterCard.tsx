import { useEffect, useRef, useState, type RefObject } from 'react';
import { useEngine } from '../engine/react';
import { demosHref } from '../shell/route';
import { useColorMode } from '../theme/colorMode';
import { thumbnail } from './thumbnails';
import type { Chapter } from './types';

type Picture = { kind: 'loading' } | { kind: 'ready'; url: string } | { kind: 'none' };

/** Whether `ref` has come near the viewport; stays true once it has. */
function useSeen(ref: RefObject<HTMLElement | null>): boolean {
  const [seen, setSeen] = useState(false);
  useEffect(() => {
    if (seen) return;
    const observer = new IntersectionObserver((entries) => entries.some((e) => e.isIntersecting) && setSeen(true), { rootMargin: '200px' });
    observer.observe(ref.current!);
    return () => observer.disconnect();
  }, [ref, seen]);
  return seen;
}

/** The chapter's thumbnail once its card is visible (a poster without WebGPU); `none` when the scene fails. */
function usePicture(chapter: Chapter, seen: boolean, signal: AbortSignal): Picture {
  const engine = useEngine();
  const dark = useColorMode() === 'dark';
  const [picture, setPicture] = useState<Picture>({ kind: 'loading' });
  useEffect(() => {
    if (!seen) return;
    let live = true;
    setPicture({ kind: 'loading' });
    thumbnail(engine, chapter, dark, signal).then(
      (url) => live && setPicture({ kind: 'ready', url }),
      () => live && setPicture({ kind: 'none' }),
    );
    return () => {
      live = false;
    };
  }, [engine, chapter, dark, seen, signal]);
  return picture;
}

/** A gallery card: thumbnail, number, title, summary and the source it adapts. */
export function ChapterCard({ chapter, signal }: { chapter: Chapter; signal: AbortSignal }) {
  const ref = useRef<HTMLAnchorElement>(null);
  const seen = useSeen(ref);
  const picture = usePicture(chapter, seen, signal);
  const { meta } = chapter;

  return (
    <a ref={ref} className="demos-card" href={demosHref(chapter)} data-testid={`demo-card-${chapter.series}-${chapter.slug}`}>
      <div className="demos-card-picture" data-state={picture.kind}>
        {picture.kind === 'ready' ? (
          <img src={picture.url} alt="" draggable={false} />
        ) : (
          <span className="demos-card-placeholder" aria-hidden>
            {picture.kind === 'loading' ? <span className="spinner-border spinner-border-sm" /> : meta.order}
          </span>
        )}
      </div>
      <div className="demos-card-body">
        <div className="demos-card-kicker">
          <span>Chapter {meta.order}</span>
          <span className="demos-card-level">{meta.level}</span>
          {meta.draft && <span className="demos-badge">Draft</span>}
        </div>
        <h3 className="demos-card-title">{meta.title}</h3>
        <p className="demos-card-summary">{meta.summary}</p>
        <p className="demos-card-source">
          <i className="bi bi-youtube" aria-hidden /> Adapted from 3Blue1Brown · {meta.sources.map((s) => s.file).join(', ')}
        </p>
      </div>
    </a>
  );
}
