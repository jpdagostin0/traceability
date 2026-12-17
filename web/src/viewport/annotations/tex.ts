// Label text with inline TeX between dollar signs, typeset with KaTeX.
import katex from 'katex';

/** Splits `text` into plain and `$...$` math runs; `\$` is a literal dollar. */
export function splitTex(text: string): { math: boolean; text: string }[] {
  const runs: { math: boolean; text: string }[] = [];
  let current = '';
  let math = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i]!;
    if (c === '\\' && text[i + 1] === '$') {
      current += math ? '\\$' : '$';
      i++;
    } else if (c === '$') {
      if (current) runs.push({ math, text: current });
      current = '';
      math = !math;
    } else {
      current += c;
    }
  }
  // An unclosed `$` is shown as typed.
  if (math) runs.push({ math: false, text: `$${current}` });
  else if (current) runs.push({ math: false, text: current });
  return runs;
}

/** Fills `element` with the typeset label. */
export function typeset(element: HTMLElement, text: string) {
  element.replaceChildren();
  for (const run of splitTex(text)) {
    if (!run.math) {
      element.append(run.text);
      continue;
    }
    const span = document.createElement('span');
    katex.render(run.text, span, { throwOnError: false, output: 'html' });
    element.append(span);
  }
}
