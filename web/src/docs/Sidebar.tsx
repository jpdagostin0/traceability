import { docsHref } from '../shell/route';
import { paletteTarget } from './Palette';
import type { ApiReference } from './types';

interface SidebarProps {
  references: ApiReference[];
  query: string;
  onQuery: (query: string) => void;
  active: string | null;
  onNavigate: (target: string) => void;
  open: boolean;
  onToggle: () => void;
}

/** Search box and table of contents: references, their sections, and the items in each. */
export function Sidebar({ references, query, onQuery, active, onNavigate, open, onToggle }: SidebarProps) {
  const link = (target: string, label: string, className: string) => (
    <a
      className={`${className}${active === target ? ' is-active' : ''}`}
      href={docsHref(target)}
      onClick={() => onNavigate(target)}
    >
      {label}
    </a>
  );

  return (
    <aside className={`docs-sidebar${open ? ' is-open' : ''}`}>
      <div className="docs-search">
        <i className="bi bi-search" aria-hidden />
        <input
          type="search"
          className="form-control form-control-sm"
          placeholder="Filter the reference"
          aria-label="Filter the reference"
          value={query}
          onChange={(e) => onQuery(e.target.value)}
        />
        <button type="button" className="btn btn-icon docs-toc-toggle" onClick={onToggle} aria-expanded={open}>
          <i className={`bi ${open ? 'bi-chevron-up' : 'bi-list'}`} aria-hidden />
          <span>Contents</span>
        </button>
      </div>
      <nav className="docs-toc" aria-label="API reference contents">
        {references.length === 0 && <p className="docs-toc-empty">Nothing matches “{query}”.</p>}
        {references.map((reference) => (
          <div key={reference.id} className="docs-toc-ref">
            {link(reference.id, reference.title, 'docs-toc-ref-title')}
            {reference.sections.map((section) => (
              <div key={section.id} className="docs-toc-section">
                {link(section.id, section.title, 'docs-toc-section-title')}
                <ul>
                  {section.items.map((item) => (
                    <li key={item.id}>{link(item.id, item.name, 'docs-toc-item')}</li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        ))}
        <div className="docs-toc-ref">{link(paletteTarget, 'Colours', 'docs-toc-ref-title')}</div>
      </nav>
    </aside>
  );
}
