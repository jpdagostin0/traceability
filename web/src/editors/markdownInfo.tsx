import type { Completion } from '@codemirror/autocomplete';
import { flushSync } from 'react-dom';
import { createRoot } from 'react-dom/client';
import Markdown from 'react-markdown';

/** Completion info rendering Markdown, styled like the language server's documentation. */
export function markdownInfo(markdown: string): Completion['info'] {
  return () => {
    const dom = document.createElement('div');
    dom.className = 'cm-lsp-documentation';
    const root = createRoot(dom);
    // The tooltip is measured right after this returns, so render now.
    flushSync(() => root.render(<Markdown>{markdown}</Markdown>));
    return { dom, destroy: () => queueMicrotask(() => root.unmount()) };
  };
}
