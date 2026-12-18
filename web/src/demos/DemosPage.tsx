import type { ReactNode } from 'react';
import type { ChapterRef } from '../shell/route';
import { demosHref } from '../shell/route';
import { BookPage } from './BookPage';
import { findChapter, findSeries } from './catalog';
import { Gallery } from './Gallery';
import { Reader } from './Reader';
import './demos.css';

function Missing({ children }: { children: ReactNode }) {
  return (
    <div className="demos-gallery">
      <div className="alert alert-warning small" role="alert">
        {children} <a href={demosHref()}>See all textbooks</a>.
      </div>
    </div>
  );
}

/** The Textbooks tab: the home, a book's landing page, or the chapter `chapter` names. */
export function DemosPage({ series: seriesId, chapter: ref }: { series: string | null; chapter: ChapterRef | null }) {
  const book = seriesId ? findSeries(seriesId) : null;
  const chapter = ref ? findChapter(ref.series, ref.slug) : null;
  let page: ReactNode;
  if (chapter) page = <Reader chapter={chapter} />;
  else if (ref)
    page = (
      <Missing>
        There is no chapter <code>{`${ref.series}/${ref.slug}`}</code>.
      </Missing>
    );
  else if (book) page = <BookPage key={book.id} book={book} />;
  else if (seriesId)
    page = (
      <Missing>
        There is no book <code>{seriesId}</code>.
      </Missing>
    );
  else page = <Gallery />;
  return (
    <main className="demos" data-testid="demos-page">
      {page}
    </main>
  );
}
