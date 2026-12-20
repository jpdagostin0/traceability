import type { Element, Root } from 'hast';
import { toJsxRuntime, type Components, type ExtraProps } from 'hast-util-to-jsx-runtime';
import type { ComponentProps, MouseEvent, ReactNode } from 'react';
import { Fragment, jsx, jsxs } from 'react/jsx-runtime';
import { PGProblem } from '../webwork/PGProblem';
import { AnchorChip } from './AnchorChip';
import { Exercise } from './Exercise';
import { Graphic } from './Graphic';
import { PView } from './PView';
import { TexMath } from './TexMath';

function textOf(node: Element | undefined): string {
  return (node?.children ?? []).map((child) => (child.type === 'text' ? child.value : '')).join('');
}

function classes(props: { className?: string }): string[] {
  return props.className?.split(/\s+/) ?? [];
}

/** Commands unified-latex does not know come out as `span.macro.macro-name`; show them as source. */
function UnknownMacro({ name, children }: { name: string; children: ReactNode }) {
  return (
    <span className="tex-unknown" title={`Unknown command \\${name}`}>
      <code>\{name}</code>
      {children}
    </span>
  );
}

function Span({ node, ...props }: ComponentProps<'span'> & ExtraProps) {
  const names = classes(props);
  const data = props as Record<string, unknown>;
  const graphic = data['data-graphic'];
  if (typeof graphic === 'string') return <Graphic path={graphic} options={String(data['data-options'] ?? '')} />;
  const raw = data['data-at-raw'];
  if (typeof raw === 'string') {
    const time = data['data-at-time'];
    const section = data['data-at-section'];
    const occurrence = data['data-at-occurrence'];
    return (
      <AnchorChip
        raw={raw}
        time={typeof time === 'string' ? time : undefined}
        section={typeof section === 'string' ? section : undefined}
        occurrence={typeof occurrence === 'string' ? occurrence : undefined}
      />
    );
  }
  if (names.includes('inline-math')) return <TexMath tex={textOf(node)} display={false} />;
  if (names.includes('macro')) {
    const name = names.find((n) => n.startsWith('macro-'))?.slice('macro-'.length) ?? '';
    return <UnknownMacro name={name}>{props.children}</UnknownMacro>;
  }
  if (names.includes('argument')) return <span className="tex-unknown-arg">{props.children}</span>;
  return <span {...props} />;
}

function Div({ node, ...props }: ComponentProps<'div'> & ExtraProps) {
  const data = props as Record<string, unknown>;
  const tex = data['data-tex'];
  if (typeof tex === 'string') {
    return <TexMath tex={tex} display id={props.id} source={String(data['data-source'] ?? tex)} />;
  }
  const view = data['data-pview'];
  if (typeof view === 'string') return <PView keys={view} />;
  const problem = data['data-pgproblem'];
  if (typeof problem === 'string') return <PGProblem name={problem} number={Number(data['data-number'])} />;
  const exercise = data['data-exercise'];
  if (typeof exercise === 'string') return <Exercise number={Number(exercise)}>{props.children}</Exercise>;
  if (classes(props).includes('display-math')) return <TexMath tex={textOf(node)} display />;
  return <div {...props} />;
}

/** In-page references scroll within the page instead of touching the location hash, which the router owns. */
function follow(event: MouseEvent<HTMLAnchorElement>) {
  const id = event.currentTarget.getAttribute('href')!.slice(1);
  event.preventDefault();
  const page = event.currentTarget.closest('.tex-page');
  const target = page?.querySelector<HTMLElement>(`#${CSS.escape(id)}`);
  if (!target) return;
  target.scrollIntoView({ behavior: 'smooth', block: 'center' });
  target.classList.remove('tex-flash');
  void target.offsetWidth;
  target.classList.add('tex-flash');
}

function Link({ node: _node, href, ...props }: ComponentProps<'a'> & ExtraProps) {
  if (href?.startsWith('#')) return <a href={href} onClick={follow} {...props} />;
  return <a href={href} target="_blank" rel="noopener noreferrer" {...props} />;
}

const components: Partial<Components> = { span: Span, div: Div, a: Link };

/** Turns the typesetter's HTML tree into React elements, with KaTeX for the math. */
export function hastToReact(tree: Root): ReactNode {
  return toJsxRuntime(tree, { Fragment, jsx, jsxs, components, passNode: true });
}
