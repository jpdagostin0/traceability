import { useEffect, useState } from 'react';
import { chapters, series } from './catalog';
import { ChapterCard } from './ChapterCard';
import { license } from './types';

/** `#/textbooks`: every series in order with its chapter cards. */
export function Gallery() {
  // Thumbnails still queued when the gallery closes are not rendered.
  const [signal, setSignal] = useState<AbortSignal | null>(null);
  useEffect(() => {
    const controller = new AbortController();
    setSignal(controller.signal);
    return () => controller.abort();
  }, []);

  return (
    <div className="demos-gallery">
      <header className="demos-intro">
        <h1>Textbooks</h1>
        <p>
          Textbook chapters with live scenes, adapted from{' '}
          <a href="https://www.3blue1brown.com/" target="_blank" rel="noopener noreferrer">
            3Blue1Brown
          </a>
          's videos. Read a chapter next to its running scene, click a figure to jump there, or open the chapter in the
          Playground to change it.
        </p>
      </header>
      {series.map((s) => {
        const inSeries = chapters.filter((c) => c.series === s.id);
        return (
          <section key={s.id} className="demos-series" id={`demos-${s.id}`} aria-labelledby={`demos-${s.id}-title`}>
            <div className="demos-series-head">
              <h2 id={`demos-${s.id}-title`}>{s.title}</h2>
              {s.playlist && (
                <a className="demos-series-link" href={s.playlist} target="_blank" rel="noopener noreferrer">
                  <i className="bi bi-youtube" aria-hidden /> Videos
                </a>
              )}
            </div>
            <p className="demos-series-description">{s.description}</p>
            {inSeries.length > 0 ? (
              <div className="demos-cards">
                {signal && inSeries.map((chapter) => <ChapterCard key={chapter.slug} chapter={chapter} signal={signal} />)}
              </div>
            ) : (
              <p className="demos-empty">Chapters are on their way.</p>
            )}
          </section>
        );
      })}
      <footer className="demos-license">
        The chapters adapt 3Blue1Brown's videos by Grant Sanderson and the scene code in{' '}
        <a href="https://github.com/3b1b/videos" target="_blank" rel="noopener noreferrer">
          3b1b/videos
        </a>
        , and are licensed{' '}
        <a href={license.url} target="_blank" rel="noopener noreferrer">
          {license.name}
        </a>
        ; the app's code is MIT.
      </footer>
    </div>
  );
}
