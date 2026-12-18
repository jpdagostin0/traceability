// A PG problem file run with a seed: its text, hint, solution and answers.
import { formulaTex, FormulaError, parseFormula } from './math';
import { Interpreter } from './interpreter';
import { parseStatements, PGError } from './perl';
import { parsePgml, type Paragraph, type PgmlHost } from './pgml';
import { mulberry32 } from './random';
import type { MathValue } from './values';

export { PGError };

/** One answer blank of a problem. */
export interface Blank {
  answer: MathValue;
  width: number;
}

/** A problem as one seed makes it. */
export interface Problem {
  statement: Paragraph[];
  hint: Paragraph[] | null;
  solution: Paragraph[] | null;
  blanks: Blank[];
}

type Section = 'statement' | 'hint' | 'solution';

const blocks: Record<string, Section> = { BEGIN_PGML: 'statement', BEGIN_PGML_HINT: 'hint', BEGIN_PGML_SOLUTION: 'solution' };

const oldStyle = /^\s*(BEGIN_TEXT|BEGIN_HINT|BEGIN_SOLUTION|BEGIN_PGML_TEXT)\b/;

/** Runs `source` (a `.pg` file) with `seed`; throws a PGError naming the line on anything outside the subset. */
export function runProblem(source: string, seed: number): Problem {
  const interpreter = new Interpreter(mulberry32(seed));
  const problem: Problem = { statement: [], hint: null, solution: null, blanks: [] };
  const lines = source.replace(/\r\n?/g, '\n').split('\n');
  let section: Section = 'statement';
  const host: PgmlHost = {
    text: (name, line) => interpreter.text(interpreter.variable(name, line), line),
    tex: (name, line) => interpreter.tex(interpreter.variable(name, line), line),
    evaluate: (source, line, math) => {
      const value = interpreter.evaluateSource(source, line);
      return math ? interpreter.tex(value, line) : interpreter.text(value, line);
    },
    formula: (source, line) => {
      try {
        return formulaTex(parseFormula(source, interpreter.context.variables).node);
      } catch (error) {
        if (error instanceof FormulaError) throw new PGError(error.message, line);
        throw error;
      }
    },
    blank: (source, width, line) => {
      if (section !== 'statement') throw new PGError('answer blanks belong in BEGIN_PGML, not in hints or solutions', line);
      problem.blanks.push({ answer: interpreter.toMath(interpreter.evaluateSource(source, line), line), width });
      return problem.blanks.length - 1;
    },
  };

  let code: string[] = [];
  let codeLine = 1;
  const runCode = () => {
    interpreter.run(parseStatements(code.join('\n'), codeLine));
    code = [];
  };
  for (let i = 0; i < lines.length; i++) {
    const text = lines[i];
    const begin = /^\s*(BEGIN_PGML\w*)\s*$/.exec(text)?.[1];
    if (oldStyle.test(text)) throw new PGError(`${text.trim()} is not supported: use BEGIN_PGML, BEGIN_PGML_HINT or BEGIN_PGML_SOLUTION`, i + 1);
    if (!begin) {
      if (code.length === 0) codeLine = i + 1;
      code.push(text);
      continue;
    }
    if (!(begin in blocks)) throw new PGError(`${begin} is not supported`, i + 1);
    runCode();
    if (!interpreter.documentStarted) throw new PGError('the problem must start with DOCUMENT();', i + 1);
    const end = lines.findIndex((l, j) => j > i && l.trim() === begin.replace('BEGIN', 'END'));
    if (end < 0) throw new PGError(`${begin} is not closed with ${begin.replace('BEGIN', 'END')}`, i + 1);
    section = blocks[begin];
    const paragraphs = parsePgml(lines.slice(i + 1, end).join('\n'), i + 2, host);
    if (section === 'statement') problem.statement.push(...paragraphs);
    else if (problem[section]) throw new PGError(`only one ${begin} block is supported`, i + 1);
    else problem[section] = paragraphs;
    section = 'statement';
    i = end;
  }
  runCode();
  if (!interpreter.documentEnded) throw new PGError('the problem must end with ENDDOCUMENT();', lines.length);
  if (problem.blanks.length === 0) throw new PGError('the problem has no answer blanks', lines.length);
  return problem;
}
