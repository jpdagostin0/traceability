import { StringStream } from '@codemirror/language';
import { lua } from '@codemirror/legacy-modes/mode/lua';
import { rust } from '@codemirror/legacy-modes/mode/rust';
import type { ReactNode } from 'react';

type Parser = typeof lua;

const parsers: Record<string, Parser> = { lua, rust: rust as Parser, rs: rust as Parser };

const tabSize = 4;
const indentUnit = 2;

/**
 * Highlights code with CodeMirror's stream parsers, the same tokenizers the
 * editors use, as spans classed `tok-<style>`. Returns null for languages
 * without a parser.
 */
export function highlight(code: string, language: string): ReactNode[] | null {
  const parser = parsers[language];
  if (!parser) return null;
  const state = parser.startState?.(indentUnit) ?? null;
  const out: ReactNode[] = [];
  code.split('\n').forEach((line, row) => {
    if (row > 0) out.push('\n');
    if (line.length === 0) {
      parser.blankLine?.(state, indentUnit);
      return;
    }
    const stream = new StringStream(line, tabSize, indentUnit);
    while (!stream.eol()) {
      const style = parser.token(stream, state);
      if (stream.pos === stream.start) stream.next();
      const text = line.slice(stream.start, stream.pos);
      out.push(
        style ? (
          <span key={`${row}:${stream.start}`} className={style.split(/[\s.]+/).map((s) => `tok-${s}`).join(' ')}>
            {text}
          </span>
        ) : (
          text
        ),
      );
      stream.start = stream.pos;
    }
  });
  return out;
}
