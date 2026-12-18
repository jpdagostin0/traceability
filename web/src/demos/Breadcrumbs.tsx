import { demosHref, seriesHref } from '../shell/route';
import type { Chapter, Series } from './types';

/**
 * Where a page sits: Textbooks › Book › Chapter N: Title. Every level above
 * the current page is a link; the current one is marked `aria-current`.
 */
export function Breadcrumbs({ book, chapter }: { book: Series; chapter?: Chapter }) {
  const crumbs = [
    { label: 'Textbooks', href: demosHref() },
    { label: book.title, href: seriesHref(book.id) },
    ...(chapter ? [{ label: `Chapter ${chapter.meta.order}`, title: chapter.meta.title, href: demosHref(chapter) }] : []),
  ];
  return (
    <nav className="demos-crumbs" aria-label="Breadcrumb" data-testid="demo-crumbs">
      <ol>
        {crumbs.map((crumb, i) =>
          i === crumbs.length - 1 ? (
            <li key={crumb.href} aria-current="page">
              {crumb.label}
              {'title' in crumb && <span className="demos-crumb-title">: {crumb.title}</span>}
            </li>
          ) : (
            <li key={crumb.href}>
              <a href={crumb.href}>{crumb.label}</a>
            </li>
          ),
        )}
      </ol>
    </nav>
  );
}
