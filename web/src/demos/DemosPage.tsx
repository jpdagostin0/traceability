import type { ChapterRef } from '../shell/route';
import { demosHref } from '../shell/route';
import { findChapter } from './catalog';
import { Gallery } from './Gallery';
import { Reader } from './Reader';
import './demos.css';

/** The Demos tab: the gallery, or the chapter `chapter` names. */
export function DemosPage({ chapter: ref }: { chapter: ChapterRef | null }) {
  const chapter = ref ? findChapter(ref.series, ref.slug) : null;
  return (
    <main className="demos" data-testid="demos-page">
      {chapter ? (
        <Reader chapter={chapter} />
      ) : ref ? (
        <div className="demos-gallery">
          <div className="alert alert-warning small" role="alert">
            There is no chapter <code>{`${ref.series}/${ref.slug}`}</code>. <a href={demosHref()}>See all textbooks</a>.
          </div>
        </div>
      ) : (
        <Gallery />
      )}
    </main>
  );
}
