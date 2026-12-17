import type { ComponentProps } from 'react';
import ReactMarkdown, { type Components } from 'react-markdown';
import { docsHref } from '../shell/route';
import { highlight } from './highlight';

function Code({ className, children, node: _node, ...props }: ComponentProps<'code'> & { node?: unknown }) {
  const language = /language-(\w+)/.exec(className ?? '')?.[1];
  const source = String(children ?? '').replace(/\n$/, '');
  const highlighted = language ? highlight(source, language) : null;
  return (
    <code className={className} {...props}>
      {highlighted ?? children}
    </code>
  );
}

function Link({ href, children, node: _node, ...props }: ComponentProps<'a'> & { node?: unknown }) {
  // Bare fragments name other entries of the reference; the router owns the hash.
  if (href?.startsWith('#') && !href.startsWith('#/')) href = docsHref(href.slice(1));
  const external = href !== undefined && /^[a-z]+:/i.test(href);
  return (
    <a href={href} {...props} {...(external ? { target: '_blank', rel: 'noopener noreferrer' } : {})}>
      {children}
    </a>
  );
}

const components: Components = { code: Code, a: Link };

/** Markdown from the API reference, with fenced Lua and Rust highlighted. */
export function Markdown({ children, inline = false }: { children: string; inline?: boolean }) {
  if (!children.trim()) return null;
  return (
    <div className={inline ? 'md md-inline' : 'md'}>
      <ReactMarkdown components={components}>{children}</ReactMarkdown>
    </div>
  );
}
