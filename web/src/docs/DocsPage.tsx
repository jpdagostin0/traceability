import { useCallback, useDeferredValue, useEffect, useMemo, useRef, useState } from 'react';
import api from '../generated/api.json';
import { ItemCard } from './ItemCard';
import { Markdown } from './Markdown';
import { Palette, paletteAnchor, paletteTarget } from './Palette';
import { anchor, filterDocs, resolveTarget, sectionAnchor } from './search';
import { Sidebar } from './Sidebar';
import type { ApiDocs, ApiReference } from './types';
import './docs.css';

const docs = api as ApiDocs;

function Reference({ reference }: { reference: ApiReference }) {
  const language = reference.id === 'rust' ? 'rust' : 'lua';
  return (
    <section className="docs-ref" id={anchor('ref', reference.id)}>
      <h1 className="docs-ref-title">{reference.title}</h1>
      <Markdown>{reference.summary}</Markdown>
      {reference.sections.map((section) => (
        <section key={section.id} className="docs-section" id={sectionAnchor(reference, section)}>
          <h2 className="docs-section-title">
            <code>{section.title}</code>
          </h2>
          <Markdown>{section.summary}</Markdown>
          {section.items.map((item) => (
            <ItemCard key={item.id} item={item} language={language} />
          ))}
          {section.items.length === 0 && <p className="docs-muted">No entries.</p>}
        </section>
      ))}
    </section>
  );
}

/** The Lua and Rust API reference, generated from the Rust sources. */
export function DocsPage({ target }: { target: string | null }) {
  const [query, setQuery] = useState('');
  const [tocOpen, setTocOpen] = useState(false);
  const settled = useDeferredValue(query);
  const references = useMemo(() => filterDocs(docs, settled), [settled]);
  const main = useRef<HTMLDivElement>(null);

  const reveal = useCallback((next: string | null) => {
    const id = next === paletteTarget ? paletteAnchor : next ? resolveTarget(docs, next) : null;
    const element = id ? document.getElementById(id) : null;
    if (!element) {
      if (!next) main.current?.scrollTo({ top: 0 });
      return;
    }
    element.scrollIntoView({ block: 'start' });
    element.classList.remove('doc-flash');
    // A reflow between removing and adding the class restarts the animation.
    void element.offsetWidth;
    element.classList.add('doc-flash');
  }, []);

  useEffect(() => reveal(target), [target, reveal]);

  const navigate = (next: string) => {
    setTocOpen(false);
    // Following the link already on display changes no hash, so scroll by hand.
    if (next === target) reveal(next);
  };

  return (
    <main className="docs">
      <Sidebar
        references={references}
        query={query}
        onQuery={setQuery}
        active={target}
        onNavigate={navigate}
        open={tocOpen}
        onToggle={() => setTocOpen(!tocOpen)}
      />
      <div className="docs-main" ref={main}>
        <div className="docs-content">
          {docs.references.length === 0 && <p className="docs-muted">The API reference is empty.</p>}
          {references.map((reference) => (
            <Reference key={reference.id} reference={reference} />
          ))}
          {docs.references.length > 0 && references.length === 0 && (
            <p className="docs-muted">Nothing matches “{query}”.</p>
          )}
          <Palette />
        </div>
      </div>
    </main>
  );
}
