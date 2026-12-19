import { demosHref } from '../shell/route';
import { Breadcrumbs } from './Breadcrumbs';
import { chaptersOf } from './catalog';
import { ChapterCard } from './ChapterCard';
import { usePageSignal } from './ChapterPicture';
import { license, type Series } from './types';

const external = { target: '_blank', rel: 'noopener noreferrer' } as const;

/** `#/textbooks/<series>`: a book's title, intro, a way in and every chapter. */
export function BookPage({ book }: { book: Series }) {
  const signal = usePageSignal();
  const inBook = chaptersOf(book.id);
  const first = inBook[0];

  return (
    <div className="demos-gallery" data-testid={`book-${book.id}`}>
      <header className="demos-intro">
        <Breadcrumbs book={book} />
        <h1>{book.title}</h1>
        <p>{book.intro}</p>
        <div className="demos-book-actions">
          {first && (
            <a className="btn btn-primary" href={demosHref(first)} data-testid="book-start">
              <i className="bi bi-book" aria-hidden /> Start reading
            </a>
          )}
          <span className="demos-book-count">{inBook.length === 1 ? '1 chapter' : `${inBook.length} chapters`}</span>
          {book.playlist && (
            <a className="demos-series-link" href={book.playlist} {...external}>
              <i className="bi bi-youtube" aria-hidden /> Videos
            </a>
          )}
        </div>
      </header>
      <section className="demos-series" aria-label="Chapters">
        {inBook.length > 0 ? (
          <div className="demos-cards">{signal && inBook.map((chapter) => <ChapterCard key={chapter.slug} chapter={chapter} signal={signal} />)}</div>
        ) : (
          <p className="demos-empty">Chapters are on their way.</p>
        )}
      </section>
      <footer className="demos-license" data-testid="book-attribution">
        {book.credit ? (
          <>
            Adapted from {book.credit} by Grant Sanderson, with scene code from{' '}
            <a href="https://github.com/3b1b/videos" {...external}>
              3b1b/videos
            </a>{' '}
            (
            <a href={license.url} {...external}>
              {license.name}
            </a>
            ). Text and scenes rewritten for Traceability; every chapter names the video and files it adapts.
          </>
        ) : (
          <>
            Written for Traceability (
            <a href={license.url} {...external}>
              {license.name}
            </a>
            ).
          </>
        )}
      </footer>
    </div>
  );
}
