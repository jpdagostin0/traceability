import { demosHref, seriesHref } from '../shell/route';
import { BookCard } from './BookCard';
import { chaptersOf, series } from './catalog';
import { usePageSignal } from './ChapterPicture';
import { license } from './types';

const external = { target: '_blank', rel: 'noopener noreferrer' } as const;

/** `#/textbooks`: one card per book, then a compact list of every chapter. */
export function Gallery() {
  const signal = usePageSignal();

  return (
    <div className="demos-gallery">
      <header className="demos-intro">
        <h1>Textbooks</h1>
        <p>
          Textbook chapters with live scenes, adapted from{' '}
          <a href="https://www.3blue1brown.com/" {...external}>
            3Blue1Brown
          </a>
          's videos. Read a chapter next to its running scene, click a figure to jump there, or open the chapter in the
          Playground to change it.
        </p>
      </header>
      <section className="demos-series" aria-label="Books">
        <div className="demos-cards demos-books">{signal && series.map((book) => <BookCard key={book.id} book={book} signal={signal} />)}</div>
      </section>
      <section className="demos-series demos-index" aria-labelledby="demos-index-title">
        <div className="demos-series-head">
          <h2 id="demos-index-title">All chapters</h2>
        </div>
        <div className="demos-index-books">
          {series.map((book) => (
            <section key={book.id} aria-labelledby={`demos-index-${book.id}`}>
              <h3 id={`demos-index-${book.id}`}>
                <a href={seriesHref(book.id)}>{book.title}</a>
              </h3>
              <ol>
                {chaptersOf(book.id).map((chapter) => (
                  <li key={chapter.slug} value={chapter.meta.order}>
                    <a href={demosHref(chapter)}>{chapter.meta.title}</a>
                  </li>
                ))}
              </ol>
            </section>
          ))}
        </div>
      </section>
      <footer className="demos-license">
        Most chapters adapt 3Blue1Brown's videos by Grant Sanderson and the scene code in{' '}
        <a href="https://github.com/3b1b/videos" {...external}>
          3b1b/videos
        </a>
        , and are licensed{' '}
        <a href={license.url} {...external}>
          {license.name}
        </a>
        ; the app's code is MIT.
      </footer>
    </div>
  );
}
