import { describe, expect, it } from 'vitest';
import { loadsPackage, packageEdit } from './packages';

const apply = (source: string, name: string) => {
  const edit = packageEdit(source, name);
  return source.slice(0, edit.from) + edit.insert + source.slice(edit.from);
};

describe('packages', () => {
  it('finds packages loaded alone or in lists', () => {
    const source = String.raw`\usepackage[utf8]{inputenc}` + '\n' + String.raw`\usepackage{amsmath, graphicx}`;
    expect(loadsPackage(source, 'graphicx')).toBe(true);
    expect(loadsPackage(source, 'inputenc')).toBe(true);
    expect(loadsPackage(source, 'amssymb')).toBe(false);
  });

  it('adds after the last package of the preamble', () => {
    const source = String.raw`\documentclass{article}
\usepackage{amsmath}

\begin{document}
\usepackage{x}
\end{document}`;
    expect(apply(source, 'graphicx')).toBe(String.raw`\documentclass{article}
\usepackage{amsmath}
\usepackage{graphicx}

\begin{document}
\usepackage{x}
\end{document}`);
  });

  it('adds after the document class, or at the top', () => {
    expect(apply(String.raw`\documentclass{article}` + '\nHi', 'amssymb')).toBe(String.raw`\documentclass{article}
\usepackage{amssymb}
Hi`);
    expect(apply('Hi', 'amssymb')).toBe(String.raw`\usepackage{amssymb}` + '\nHi');
  });
});
