import { describe, expect, it } from 'vitest';
import { renderTex } from '../latex/katex';
import { checkAnswer, previewTex } from './check';
import { runProblem } from './problem';
import { compute, createContext, valueTex, valueText, type MathValue } from './values';

const numeric = createContext('Numeric');
const answer = (text: string, context = numeric): MathValue => compute(text, context);
const score = (correct: string, input: string, context = numeric) => checkAnswer(answer(correct, context), input).score;

describe('checkAnswer', () => {
  it('accepts reals within the relative tolerance of 0.001', () => {
    expect(score('sqrt(9.01) - 3', 'sqrt(9.01)-3')).toBe(1);
    expect(score('sqrt(9.01) - 3', '0.0016662')).toBe(1);
    expect(score('sqrt(9.01) - 3', '0.00167')).toBe(0);
    expect(score('1000', '1000.9')).toBe(1);
    expect(score('1000', '1001.1')).toBe(0);
    expect(score('pi/2', '1.5708')).toBe(1);
  });

  it('compares near zero absolutely', () => {
    expect(score('0', '1e-13')).toBe(1);
    expect(score('0', '0.001')).toBe(0);
  });

  it('treats values below zeroLevelTol as 0, in display and in checks', () => {
    expect(valueText(answer('cos(pi/2)'))).toBe('0');
    expect(valueTex(answer('1000 sin(pi)'))).toBe('0');
    expect(score('1000 sin(pi)', '0')).toBe(1);
    expect(score('0', '1000 sin(pi)')).toBe(1);
    expect(score('1000 sin(pi)', '0.001')).toBe(0);
  });

  it('shows enough digits for the tolerance', () => {
    expect(valueText(answer('sqrt(2)'))).toBe('1.41421');
    const tight = createContext('Numeric');
    tight.flags.tolerance = 1e-7;
    const root = answer('sqrt(2)', tight);
    expect(valueText(root)).toBe('1.41421356');
    expect(checkAnswer(root, valueText(root)).score).toBe(1);
    expect(checkAnswer(root, '1.41421').score).toBe(0);
    const absolute = createContext('Numeric');
    absolute.flags.tolType = 'absolute';
    absolute.flags.tolerance = 1e-6;
    const big = answer('1000 pi', absolute);
    expect(checkAnswer(big, valueText(big)).score).toBe(1);
  });

  it('honours an absolute tolerance flag', () => {
    const context = createContext('Numeric');
    context.flags.tolType = 'absolute';
    context.flags.tolerance = 0.01;
    expect(score('2', '2.009', context)).toBe(1);
    expect(score('2', '2.02', context)).toBe(0);
  });

  it('accepts equivalent formulas and rejects others', () => {
    expect(score('x^2 + 2x + 1', '(x+1)^2')).toBe(1);
    expect(score('x^2 + 2x + 1', '(x+1)**2')).toBe(1);
    expect(score('sin(2x)', '2 sin(x) cos(x)')).toBe(1);
    expect(score('ln(x^2)', '2 ln(abs(x))')).toBe(1);
    expect(score('e^x', 'exp(x)')).toBe(1);
    expect(score('x^2 + 2x + 1', 'x^2 + 1')).toBe(0);
    expect(score('x^3', 'x^3 + 0.1')).toBe(0);
  });

  it('skips points where the correct formula is undefined', () => {
    expect(score('(x^2 - 1)/(x - 1)', 'x + 1')).toBe(1);
    expect(score('sqrt(x)', 'x^(1/2)')).toBe(1);
  });

  it('wants a number where the answer is a number', () => {
    const feedback = checkAnswer(answer('3'), '3x');
    expect(feedback).toMatchObject({ score: 0, parseError: true });
    expect(feedback.message).toMatch(/isn't a number/);
    expect(checkAnswer(answer('3'), '1, 2').message).toMatch(/looks like a list/);
  });

  it('checks lists in any order with partial credit', () => {
    expect(score('1, 2, 3', '3, 1, 2')).toBe(1);
    expect(score('1, 2, 3', '1, 2')).toBeCloseTo(2 / 3);
    expect(checkAnswer(answer('1, 2, 3'), '1, 2').message).toMatch(/more entries/);
    expect(score('1, 2', '1, 2, 5')).toBeCloseTo(2 / 3);
    expect(score('-1, 1', '1')).toBe(0.5);
  });

  it('checks intervals with their brackets', () => {
    const context = createContext('Interval');
    expect(score('(1, 3]', '(1,3]', context)).toBe(1);
    expect(score('(1, 3]', '[1,3]', context)).toBe(0);
    expect(score('(-inf, 2)', '(-infinity, 2)', context)).toBe(1);
    expect(checkAnswer(answer('(1, 3]', context), '(3, 1)').message).toMatch(/left endpoint/);
    expect(checkAnswer(answer('(1, 3]', context), '[-inf, 1)').message).toMatch(/open/);
  });

  it('checks vectors coordinate by coordinate', () => {
    const context = createContext('Vector');
    expect(score('<0, 2>', '<0, 4/2>', context)).toBe(1);
    expect(score('<0, 2>', '<2, 0>', context)).toBe(0);
    expect(score('<2x, 4y>', '<x+x, 2*2y>', context)).toBe(1);
    expect(checkAnswer(answer('<0, 2>', context), '<0, 2, 1>').message).toMatch(/2 coordinates/);
    expect(checkAnswer(answer('<0, 2>', context), '2').message).toMatch(/isn't a vector/);
  });

  it('tells a point from a vector and reads i, j, k', () => {
    const context = createContext('Vector');
    expect(checkAnswer(answer('<13, -14>', context), '(13, -14)')).toEqual({
      score: 0,
      parseError: true,
      message: "Your answer isn't a vector (it looks like a point)",
    });
    expect(score('<13, -14>', '<13, -14>', context)).toBe(1);
    expect(score('<3, -2, 1>', '3i - 2j + k', context)).toBe(1);
    expect(score('<3, -2, 1>', '3i - 2j', context)).toBe(0);
    expect(score('<x, 0, 2>', 'x i + 2k', context)).toBe(1);
    expect(score('<3, -2>', '3i - 2j', context)).toBe(1);
    expect(previewTex(answer('<3, -2>', context), '3i - 2j')).toBe('\\left\\langle 3, -2\\right\\rangle');
    expect(score('(1, 2)', '(1, 4/2)', context)).toBe(1);
    expect(checkAnswer(answer('(1, 2)', context), '<1, 2>').message).toBe("Your answer isn't a point (it looks like a vector)");
    expect(checkAnswer(answer('<1, 2, 3>', context), 'i j').message).toMatch(/linearly/);
    expect(compute('2i + j', context)).toMatchObject({ kind: 'Vector', items: [{ value: 2 }, { value: 1 }, { value: 0 }] });
    const ijk = createContext('Vector');
    ijk.variables = ['x', 'k'];
    expect(compute('2k', ijk).kind).toBe('Formula');
  });

  it('checks matrices entry by entry', () => {
    const context = createContext('Matrix');
    expect(score('[[1, 2], [3, 4]]', '[[1, 4/2], [3, 2+2]]', context)).toBe(1);
    expect(score('[[1, 2], [3, 4]]', '[[1, 2], [4, 3]]', context)).toBe(0);
    expect(score('[[x, 0], [0, 2x]]', '[[x, 0], [0, x+x]]', context)).toBe(1);
    expect(score('[1, 2, 3]', '[[1, 2, 3]]', context)).toBe(1);
    expect(checkAnswer(answer('[[1, 2], [3, 4]]', context), '[[1, 2, 3], [3, 4, 5]]').message).toBe('The matrix should be 2 by 2, not 2 by 3');
    expect(checkAnswer(answer('[[1, 2], [3, 4]]', context), '<1, 2>').message).toBe("Your answer isn't a matrix (it looks like a vector)");
    expect(checkAnswer(answer('[[1, 2], [3, 4]]', context), '[[1, 2], [3]]').message).toMatch(/same length/);
    expect(valueTex(answer('[[1, 2], [3, 4]]', context))).toBe('\\begin{bmatrix}1&2\\\\3&4\\end{bmatrix}');
    expect(renderTex(valueTex(answer('[[1, x], [3, 4]]', context)), false).error).toBeUndefined();
    expect(score('<1, 2>', '<1, 2>', context)).toBe(1);
  });

  it('reads juxtaposition as WeBWorK does', () => {
    expect(score('x^2 + x', 'x(x+1)')).toBe(1);
    expect(score('x^2 + x', 'x (x+1)')).toBe(1);
    expect(score('4x^3 + 12x', '4x(x^2+3)')).toBe(1);
    expect(score('2 pi', 'pi(1+1)')).toBe(1);
    expect(score('2', '4 0.5')).toBe(1);
    expect(score('6', '2 3')).toBe(1);
    expect(score('x sin(x)', 'xsin(x)')).toBe(1);
    const context = createContext('Numeric');
    context.variables = ['x', 'y', 'R', 'phi'];
    expect(score('x y', 'xy', context)).toBe(1);
    expect(score('R - R cos(phi)', 'R(1-cos(phi))', context)).toBe(1);
    expect(score('R - R cos(phi)', 'R (1 - cos(phi))', context)).toBe(1);
    expect(checkAnswer(answer('x'), 'xy').message).toBe("Variable 'xy' is not defined in this context");
    context.variables = ['x', 'y', 'xy'];
    expect(score('xy', 'xy', context)).toBe(1);
    expect(score('xy', 'x y', context)).toBe(0);
    expect(checkAnswer(answer('x'), 'x(1, 2)').message).toBe("Function 'x' is not defined in this context");
  });

  it('explains what it cannot read', () => {
    const message = (input: string) => checkAnswer(answer('x'), input).message;
    expect(message('2y')).toBe("Variable 'y' is not defined in this context");
    expect(message('sin')).toMatch(/needs an argument/);
    expect(message('foo(x)')).toBe("Function 'foo' is not defined in this context");
    expect(message('(x+1')).toMatch(/closing parenthesis/);
    expect(message('x+')).toMatch(/Missing operand/);
    expect(message('3 cm')).toMatch(/Variable 'cm'/);
    expect(message('x!')).toMatch(/not allowed/);
    expect(message('[1, 2]')).toMatch(/Brackets/);
    expect(message('')).toMatch(/empty/);
  });

  it('previews what the student typed as TeX', () => {
    expect(previewTex(answer('x'), 'sqrt(x)/2')).toBe('\\frac{\\sqrt{x}}{2}');
    expect(previewTex(answer('x'), 'ln(x) + 2x')).toBe('\\ln\\left(x\\right)+2 x');
    expect(previewTex(answer('1'), 'sqrt(9.05) - 3')).toBe('\\sqrt{9.05}-3');
  });

  it('always typesets valid TeX, with variables in italics', () => {
    const context = createContext('Numeric');
    context.variables = ['x', 'y', 'dr', 'theta', 'x1', 'phi'];
    const tex = (text: string) => previewTex(answer('x', context), text);
    expect(tex('3 * x')).toBe('3\\cdot x');
    expect(tex('x*y*dr')).toBe('x\\cdot y\\cdot{dr}');
    expect(tex('2 dr')).toBe('2{dr}');
    expect(tex('x1 + theta*phi')).toBe('{x}_{1}+\\theta\\cdot\\phi');
    expect(tex('pi*x')).toBe('\\pi\\cdot x');
    expect(tex('x(x+1)')).toBe('x\\left(x+1\\right)');
    for (const text of ['3 * x', 'x*y*dr', 'pi*x', 'theta x', 'x^2*sin(x)/(3*y)', 'e^(-x*y)', '2 3', 'log10(x)*x', 'xy*dr']) {
      expect(renderTex(tex(text), false).error, text).toBeUndefined();
    }
  });
});

const header = "DOCUMENT();\nloadMacros('PGstandard.pl', 'PGML.pl', 'MathObjects.pl', 'PGcourse.pl');\nTEXT(beginproblem());\n";
const pg = (body: string) => `${header}${body}\nENDDOCUMENT();\n`;

describe('runProblem', () => {
  it('runs the scalar code and interpolates it into PGML', () => {
    const problem = runProblem(
      pg(`
Context('Numeric');
$a = random(2, 9, 1);
$b = non_zero_random(-5, 5, 1);
my $c = $a ** 2 - 3 * $b;
$f = Formula("x^2 + $a x");
$ans = Compute("$c");
BEGIN_PGML
*Find* [$c] and _evaluate_ [\`f(x) = [$f]\`]: [_]{$ans}{10} [@ $a + 1 @]
END_PGML
`),
      7,
    );
    const [paragraph] = problem.statement;
    const a = Number(problem.blanks[0].answer.kind === 'Real' ? problem.blanks[0].answer.value : NaN);
    expect(Number.isFinite(a)).toBe(true);
    expect(paragraph.children[0]).toEqual({ type: 'strong', children: [{ type: 'text', text: 'Find' }] });
    expect(paragraph.children).toContainEqual({ type: 'em', children: [{ type: 'text', text: 'evaluate' }] });
    expect(paragraph.children).toContainEqual({ type: 'blank', index: 0, width: 10 });
    const math = paragraph.children.find((c) => c.type === 'math');
    expect(math).toMatchObject({ display: false });
    expect(math && 'tex' in math && math.tex).toMatch(/^f\(x\) = \{x\}\^\{2\}\+\d x$/);
  });

  it('gives the same problem for the same seed and varies with the seed', () => {
    const source = pg("$a = random(1, 1000, 1);\nBEGIN_PGML\n[_]{$a}\nEND_PGML");
    const value = (seed: number) => (runProblem(source, seed).blanks[0].answer as { value: number }).value;
    expect(value(1)).toBe(value(1));
    expect(new Set([1, 2, 3, 4, 5].map(value)).size).toBeGreaterThan(1);
  });

  it('keeps random values on the grid', () => {
    for (let seed = 0; seed < 50; seed++) {
      const problem = runProblem(pg("$a = random(-1, 1, 0.5);\n$b = non_zero_random(-2, 2, 1);\n$c = list_random(3, 5);\n$l = List($a, $b, $c);\nBEGIN_PGML\n[_]{$l}\nEND_PGML"), seed);
      const list = problem.blanks[0].answer;
      if (list.kind !== 'List') throw new Error('expected a list');
      const [a, b, c] = list.items.map((item) => (item.kind === 'Real' ? item.value : NaN));
      expect([-1, -0.5, 0, 0.5, 1]).toContain(a);
      expect([-2, -1, 1, 2]).toContain(b);
      expect([3, 5]).toContain(c);
    }
  });

  it('reads hints, solutions, display math, centering and contexts', () => {
    const problem = runProblem(
      pg(`
Context('Vector');
Context()->variables->add(t => 'Real');
Context()->flags->set(tolerance => 0.01);
$v = Compute("<1, 2t, 3>");
$g = $v;
BEGIN_PGML
>> [\`\`\\vec r'(t) = ?\`\`] <<

[_]{$v}
END_PGML
BEGIN_PGML_HINT
Differentiate [: t^2 :] term by term, typing [|t^2|].
END_PGML_HINT
BEGIN_PGML_SOLUTION
[\`[$g]\`]
END_PGML_SOLUTION
`),
      1,
    );
    expect(problem.statement[0]).toMatchObject({ center: true, children: [{ type: 'math', display: true }] });
    expect(problem.hint?.[0].children).toContainEqual({ type: 'math', tex: '{t}^{2}', display: false });
    expect(problem.hint?.[0].children).toContainEqual({ type: 'code', text: 't^2' });
    expect(problem.solution?.[0].children).toEqual([{ type: 'math', tex: '\\left\\langle 1, 2 t, 3\\right\\rangle', display: false }]);
    const answer = problem.blanks[0].answer;
    expect(answer.context.flags.tolerance).toBe(0.01);
    expect(checkAnswer(answer, '<1, t+t, 3>').score).toBe(1);
  });

  it('evaluates formulas and combines MathObjects', () => {
    const problem = runProblem(pg('$f = Formula("x^2 + 1");\n$y = $f->eval(x => 3);\n$g = 2 * $f;\n$r = Real(5) + 1;\nBEGIN_PGML\n[_]{$y} [_]{$g} [_]{$r} [_]{Compute("x/2")}\nEND_PGML'), 1);
    expect(problem.blanks.map((b) => b.answer.kind)).toEqual(['Real', 'Formula', 'Real', 'Formula']);
    expect(checkAnswer(problem.blanks[0].answer, '10').score).toBe(1);
    expect(checkAnswer(problem.blanks[1].answer, '2x^2+2').score).toBe(1);
    expect(checkAnswer(problem.blanks[2].answer, '6').score).toBe(1);
  });

  it('reduces formulas with ->reduce, as WeBWorK does', () => {
    const text = (formula: string) => {
      const problem = runProblem(pg(`Context()->variables->are(x => 'Real', y => 'Real', z => 'Real', s => 'Real');\n$f = Formula("${formula}")->reduce;\nBEGIN_PGML\n[_]{$f}\nEND_PGML`), 1);
      return valueText(problem.blanks[0].answer);
    };
    expect(text('0 y + 1 z')).toBe('z');
    expect(text('1 cos(s)')).toBe('cos(s)');
    expect(text('x + -3')).toBe('x - 3');
    expect(text('x - -3 y')).toBe('x + 3 y');
    expect(text('-1 x + 2 y')).toBe('-x + 2 y');
    expect(text('2 x + -1 y')).toBe('2 x - y');
    expect(text('x^1 + y^0 + 0/z')).toBe('x + 1');
    expect(text('0 - x + 0')).toBe('-x');
    expect(text('x / 1 - (-y)')).toBe('x + y');
    expect(text('x*(-y)')).toBe('-(x * y)');
    const problem = runProblem(pg('$f = Formula("1 x + 0");\n$g = $f->reduce;\nBEGIN_PGML\n[`[$f] = [$g]`] [_]{$g}\nEND_PGML'), 1);
    expect(problem.statement[0].children[0]).toEqual({ type: 'math', tex: '1 x+0 = x', display: false });
  });

  it('runs if/elsif/else, comparisons and arrays', () => {
    const run = (code: string, seed = 1) => {
      const problem = runProblem(pg(`${code}\nBEGIN_PGML\n[_]{$r}\nEND_PGML`), seed);
      return valueText(problem.blanks[0].answer);
    };
    expect(run('$a = 3;\nif ($a > 2) { $r = 1; } elsif ($a > 1) { $r = 2; } else { $r = 3; }')).toBe('1');
    expect(run('$a = 2;\nif ($a > 2) { $r = 1; } elsif ($a > 1) { $r = 2; } else { $r = 3; }')).toBe('2');
    expect(run('$a = 0;\nif ($a > 2) { $r = 1; } elsif ($a > 1) { $r = 2; } else { $r = 3; }')).toBe('3');
    expect(run('$s = "a";\n$r = ($s eq "a" && !($s ne "a")) ? 5 : 6;')).toBe('5');
    expect(run('$a = 0;\n$r = $a || 7;')).toBe('7');
    expect(run('$x = Real(1);\n$r = ($x == 1.0000001) ? 1 : 0;')).toBe('1');
    expect(run('@a = (1, 2, 3);\n$a[1] = 5;\n$r = $a[1] + $a[-1] + scalar(@a) + $#a;')).toBe('13');
    expect(run('my @a = (4..6);\n$r = Compute("$a[0] + $a[2]");')).toBe('10');
    expect(run('@a = (2, 3);\n$r = join(", ", @a, 4);\n$r = List($r);')).toBe('2, 3, 4');
    const picks = new Set([1, 2, 3, 4, 5, 6, 7, 8].map((seed) => run('@a = (3, 5, 7);\n$r = list_random(@a);', seed)));
    expect([...picks].every((p) => ['3', '5', '7'].includes(p))).toBe(true);
    expect(picks.size).toBeGreaterThan(1);
    const problem = runProblem(pg('@c = (Formula("x^2"), 3);\n$i = 0;\nBEGIN_PGML\n[`[$c[0]] + [$c[1]]`] is [$c[$i]] [_]{$c[1]}\nEND_PGML'), 1);
    expect(problem.statement[0].children[0]).toEqual({ type: 'math', tex: '{x}^{2} + 3', display: false });
    expect(problem.statement[0].children[1]).toEqual({ type: 'text', text: ' is x^2 ' });
  });

  it('builds matrices and computes with them', () => {
    const problem = runProblem(
      pg(`Context('Matrix');
$A = Matrix([[1, 2], [3, 4]]);
$B = Matrix([0, 1], [1, 0]);
$C = $A * $B - 2 * $A->transpose;
$d = $A->det;
$I = $A->inverse;
$e = $A->element(2, 1);
$N = -$A;
BEGIN_PGML
[\`A = [$A]\`] [_]{$C} [_]{$d} [_]{$I} [_]{$e} [_]{$N} [_]{Matrix("[[1, x]]")}
END_PGML`),
      1,
    );
    const [C, d, I, e, N, F] = problem.blanks.map((b) => b.answer);
    expect(problem.statement[0].children[0]).toEqual({ type: 'math', tex: 'A = \\begin{bmatrix}1&2\\\\3&4\\end{bmatrix}', display: false });
    expect(valueText(C)).toBe('[[0, -5], [0, -5]]');
    expect(checkAnswer(d, '-2').score).toBe(1);
    expect(checkAnswer(I, '[[-2, 1], [1.5, -0.5]]').score).toBe(1);
    expect(checkAnswer(e, '3').score).toBe(1);
    expect(checkAnswer(N, '[[-1, -2], [-3, -4]]').score).toBe(1);
    expect(checkAnswer(F, '[[1, x]]').score).toBe(1);
  });

  it('reads implicit products in author formulas', () => {
    const problem = runProblem(pg('$a = 4;\n$f = Formula("$a x(x^2 + 3)");\n$g = Compute("2 $a");\nBEGIN_PGML\n[_]{$f} [_]{$g}\nEND_PGML'), 1);
    expect(checkAnswer(problem.blanks[0].answer, '4x^3 + 12x').score).toBe(1);
    expect(checkAnswer(problem.blanks[1].answer, '8').score).toBe(1);
  });

  it('rejects what is outside the subset with the line', () => {
    const error = (source: string) => {
      try {
        runProblem(source, 1);
      } catch (e) {
        return (e as Error).message;
      }
      return 'no error';
    };
    const blank = '\nBEGIN_PGML\n[_]{1}\nEND_PGML';
    expect(error(pg(`ANS($a->cmp);${blank}`))).toBe('line 4: ANS is not supported: use PGML answer blanks [_]{$answer} instead of ANS()');
    expect(error(pg(`%h = (a => 1);${blank}`))).toMatch(/line 4: unexpected '%'/);
    expect(error(pg(`$h{a} = 1;${blank}`))).toMatch(/line 4: hashes are not supported/);
    expect(error(pg(`foreach $i (1..3) { $a = $i; }${blank}`))).toMatch(/line 4: 'foreach' is not supported/);
    expect(error(pg(`@a = (1, 2);\n$b = $a[2];${blank}`))).toMatch(/line 5: \$a\[...\] is past the end of @a \(2 elements\)/);
    expect(error(pg(`if (1) { $a = 1;${blank}`))).toMatch(/not closed with '}'/);
    expect(error(pg(`$a = $b;${blank}`))).toBe('line 4: $b is not defined');
    expect(error(pg(`loadMacros('parserPopUp.pl');${blank}`))).toMatch(/macro file parserPopUp.pl is not supported/);
    expect(error(pg(`Context('Fraction');${blank}`))).toMatch(/context Fraction is not supported/);
    expect(error(pg('BEGIN_TEXT\nhi\nEND_TEXT'))).toMatch(/line 4: BEGIN_TEXT is not supported/);
    expect(error(pg('BEGIN_PGML\n* item\nEND_PGML'))).toBe('line 5: PGML lists are not supported');
    expect(error(pg('BEGIN_PGML\n[_]\nEND_PGML'))).toMatch(/needs its answer/);
    expect(error(pg('BEGIN_PGML\n[_]{1} [!alt!]{x.png}\nEND_PGML'))).toBe('line 5: PGML images are not supported');
    expect(error(pg('BEGIN_PGML\n[_]{1} [$f->eval(x => 1)]\nEND_PGML'))).toMatch(/only \[\$name\] and \[\$name\[i\]\] are supported/);
    expect(error(pg('BEGIN_PGML\n[`x\nEND_PGML'))).toMatch(/not closed/);
    expect(error(pg('$f = Formula("y + 1");' + blank))).toBe("line 4: Variable 'y' is not defined in this context");
    expect(error(pg(`$a = "$b{x}";${blank}`))).toMatch(/hash element/);
    expect(error(pg(`$a = "$b[0]";${blank}`))).toMatch(/@b is not defined/);
    expect(error(pg(`$x = 1;${blank}`).replace('DOCUMENT();\n', ''))).toMatch(/must start with DOCUMENT/);
    expect(error(`${header}BEGIN_PGML\n[_]{1}\nEND_PGML\n`)).toMatch(/must end with ENDDOCUMENT/);
    expect(error(pg('BEGIN_PGML\nNo blanks.\nEND_PGML'))).toMatch(/no answer blanks/);
    expect(error(pg('BEGIN_PGML_HINT\n[_]{1}\nEND_PGML_HINT'))).toMatch(/answer blanks belong in BEGIN_PGML/);
  });
});
