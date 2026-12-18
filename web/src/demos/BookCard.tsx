import { seriesHref } from '../shell/route';
import { chaptersOf, coverChapter } from './catalog';
import { ChapterPicture } from './ChapterPicture';
import type { Series } from './types';

/** A book on the textbooks home: its cover, title, chapter count and one-line description. */
export function BookCard({ book, signal }: { book: Series; signal: AbortSignal }) {
  const cover = coverChapter(book);
  const count = chaptersOf(book.id).length;
  return (
    <a className="demos-card demos-book-card" href={seriesHref(book.id)} data-testid={`book-card-${book.id}`}>
      {cover ? <ChapterPicture chapter={cover} signal={signal} placeholder={<i className="bi bi-book" />} /> : <div className="demos-card-picture" />}
      <div className="demos-card-body">
        <div className="demos-card-kicker">
          <span>{count === 1 ? '1 chapter' : `${count} chapters`}</span>
        </div>
        <h2 className="demos-card-title">{book.title}</h2>
        <p className="demos-card-summary">{book.description}</p>
      </div>
    </a>
  );
}
