import { demosHref } from '../shell/route';
import { ChapterPicture } from './ChapterPicture';
import { adaptation, type Chapter } from './types';

/** A chapter card: thumbnail, number, level, title, summary and the source it adapts. */
export function ChapterCard({ chapter, signal }: { chapter: Chapter; signal: AbortSignal }) {
  const { meta } = chapter;
  const adapted = adaptation(meta);
  return (
    <a className="demos-card" href={demosHref(chapter)} data-testid={`demo-card-${chapter.series}-${chapter.slug}`}>
      <ChapterPicture chapter={chapter} signal={signal} />
      <div className="demos-card-body">
        <div className="demos-card-kicker">
          <span>Chapter {meta.order}</span>
          <span className="demos-card-level">{meta.level}</span>
          {meta.draft && <span className="demos-badge">Draft</span>}
          {chapter.narrated && (
            <span className="demos-narrated" title="Narrated, with subtitles">
              <i className="bi bi-badge-cc" aria-hidden /> Narrated
            </span>
          )}
        </div>
        <h3 className="demos-card-title">{meta.title}</h3>
        <p className="demos-card-summary">{meta.summary}</p>
        {adapted && (
          <p className="demos-card-source">
            <i className="bi bi-youtube" aria-hidden /> Adapted from 3Blue1Brown · {adapted.sources.map((s) => s.file).join(', ')}
          </p>
        )}
      </div>
    </a>
  );
}
