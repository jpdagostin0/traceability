import type { ApiDocs, ApiItem, ApiReference, ApiSection } from './types';

/** Lower-case text an item is matched against. */
function haystack(item: ApiItem): string {
  return [item.name, item.signature, item.brief, item.kind, ...item.params.map((p) => p.name)].join(' ').toLowerCase();
}

/**
 * The reference narrowed to what matches every word of `query`. A section
 * whose title matches keeps all its items.
 */
export function filterDocs(docs: ApiDocs, query: string): ApiReference[] {
  const words = query.toLowerCase().split(/\s+/).filter(Boolean);
  if (words.length === 0) return docs.references;
  const matches = (text: string) => words.every((w) => text.includes(w));
  return docs.references
    .map((reference) => ({
      ...reference,
      sections: reference.sections
        .map((section): ApiSection => {
          if (matches(section.title.toLowerCase())) return section;
          return { ...section, items: section.items.filter((item) => matches(haystack(item))) };
        })
        .filter((section) => section.items.length > 0),
    }))
    .filter((reference) => reference.sections.length > 0);
}

/** Element id of a reference or an item, unique across the page. */
export function anchor(kind: 'ref' | 'item', id: string): string {
  return `doc-${kind}-${id}`;
}

/** Section ids are only unique within their reference. */
export function sectionAnchor(reference: ApiReference, section: ApiSection): string {
  return `doc-section-${reference.id}-${section.id}`;
}

/** Resolves a deep link (`Pass.surface`, `Pass`, `lua`) to the element id it names. */
export function resolveTarget(docs: ApiDocs, target: string): string | null {
  for (const reference of docs.references) {
    for (const section of reference.sections) {
      if (section.items.some((item) => item.id === target)) return anchor('item', target);
    }
  }
  for (const reference of docs.references) {
    const section = reference.sections.find((s) => s.id === target);
    if (section) return sectionAnchor(reference, section);
  }
  if (docs.references.some((reference) => reference.id === target)) return anchor('ref', target);
  return null;
}
