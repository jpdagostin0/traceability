// The Perl that PG problems are written in, cut down to what the supported
// subset needs: scalar and array assignments, arithmetic, comparisons,
// strings with interpolation, `if`/`elsif`/`else`, calls of the PG/MathObjects
// functions and a few method chains.

/** An error in a problem file, with its line. */
export class PGError extends Error {
  constructor(
    message: string,
    readonly line: number,
  ) {
    super(`line ${line}: ${message}`);
  }
}

export type Token =
  | { type: 'number'; value: number; line: number }
  | { type: 'string'; value: string; interpolate: boolean; line: number }
  | { type: 'variable' | 'array' | 'lastIndex' | 'word' | 'op'; value: string; line: number };

// Longest first, so `<=` is not read as `<` then `=`.
const operatorTokens = [
  '=>', '->', '**', '==', '!=', '<=', '>=', '&&', '||', '..',
  '+', '-', '*', '/', '%', '.', ',', ';', '(', ')', '[', ']', '{', '}', '=', '<', '>', '!', '?', ':',
];

/** Splits Perl source into tokens; `line` is the line number of the source's first line. */
export function tokenize(source: string, line = 1): Token[] {
  const tokens: Token[] = [];
  let i = 0;
  const fail = (message: string): never => {
    throw new PGError(message, line);
  };
  while (i < source.length) {
    const c = source[i];
    const rest = source.slice(i);
    if (c === '\n') {
      line++;
      i++;
    } else if (/\s/.test(c)) i++;
    else if (c === '#') {
      while (i < source.length && source[i] !== '\n') i++;
    } else if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(source[i + 1] ?? ''))) {
      // `1..5` is a range, not the number `1.` followed by `.5`.
      const match = /^(?:\d+(?:\.(?!\.)\d*)?|\.\d+)(?:[eE][-+]?\d+)?/.exec(rest)!;
      tokens.push({ type: 'number', value: Number(match[0]), line });
      i += match[0].length;
    } else if (c === '"' || c === "'") {
      let j = i + 1;
      let value = '';
      const start = line;
      while (j < source.length && source[j] !== c) {
        if (source[j] === '\\' && j + 1 < source.length) {
          value += source.slice(j, j + 2);
          j += 2;
        } else {
          if (source[j] === '\n') line++;
          value += source[j++];
        }
      }
      if (j >= source.length) fail('unterminated string');
      tokens.push({ type: 'string', value, interpolate: c === '"', line: start });
      i = j + 1;
    } else if (c === '$' || c === '@') {
      const match = c === '$' ? /^\$(#?)(\w+)/.exec(rest) : /^@(\w+)/.exec(rest);
      if (!match) fail(`unsupported variable syntax near '${rest.slice(0, 10)}'`);
      const type = c === '@' ? 'array' : match![1] ? 'lastIndex' : 'variable';
      tokens.push({ type, value: match![match!.length - 1], line });
      i += match![0].length;
    } else if (/[A-Za-z_]/.test(c)) {
      const word = /^\w+/.exec(rest)![0];
      tokens.push({ type: 'word', value: word, line });
      i += word.length;
    } else {
      const op = operatorTokens.find((o) => source.startsWith(o, i));
      if (!op) fail(`unexpected '${c}'`);
      tokens.push({ type: 'op', value: op!, line });
      i += op!.length;
    }
  }
  return tokens;
}

/** The syntax tree of the expressions in the subset. */
export type Expr =
  | { type: 'number'; value: number; line: number }
  | { type: 'string'; value: string; interpolate: boolean; line: number }
  | { type: 'variable' | 'array' | 'lastIndex'; name: string; line: number }
  | { type: 'element'; name: string; index: Expr; line: number }
  | { type: 'list' | 'arrayRef'; items: Expr[]; line: number }
  | { type: 'range'; from: Expr; to: Expr; line: number }
  | { type: 'binary'; op: string; left: Expr; right: Expr; line: number }
  | { type: 'logical'; op: '&&' | '||'; left: Expr; right: Expr; line: number }
  | { type: 'conditional'; test: Expr; then: Expr; otherwise: Expr; line: number }
  | { type: 'negate' | 'not'; operand: Expr; line: number }
  | { type: 'call'; name: string; args: Arg[]; line: number }
  | { type: 'method'; target: Expr; name: string; args: Arg[]; line: number };

/** An argument: positional, or `key => value` (a bare word key is a string). */
export interface Arg {
  key?: string;
  value: Expr;
}

/** One branch of an `if`: its condition and block. */
export interface Branch {
  test: Expr;
  body: Statement[];
}

/**
 * One statement: `[my] $name = expr;`, `[my] @name = list;`,
 * `$name[i] = expr;`, an `if` with its `elsif`/`else` blocks, or an
 * expression evaluated for its effect.
 */
export type Statement =
  | { type: 'assign'; name: string; value: Expr; line: number }
  | { type: 'assignArray'; name: string; value: Expr; line: number }
  | { type: 'assignElement'; name: string; index: Expr; value: Expr; line: number }
  | { type: 'if'; branches: Branch[]; otherwise: Statement[] | null; line: number }
  | { type: 'expr'; value: Expr; line: number };

const comparisons = new Set(['==', '!=', '<', '>', '<=', '>=', 'eq', 'ne', 'lt', 'gt', 'le', 'ge']);

class Parser {
  private at = 0;
  constructor(private readonly tokens: Token[]) {}

  private peek(offset = 0): Token | undefined {
    return this.tokens[this.at + offset];
  }

  private line(): number {
    return (this.peek() ?? this.tokens[this.tokens.length - 1])?.line ?? 1;
  }

  private isOp(value: string, offset = 0): boolean {
    const token = this.peek(offset);
    return token?.type === 'op' && token.value === value;
  }

  private isWord(value: string, offset = 0): boolean {
    const token = this.peek(offset);
    return token?.type === 'word' && token.value === value;
  }

  private expect(value: string) {
    if (!this.isOp(value)) {
      const token = this.peek();
      throw new PGError(`expected '${value}' but found ${token ? `'${token.value}'` : 'the end'}`, this.line());
    }
    this.at++;
  }

  /** Statements up to the end, or up to the `}` closing a block when `block` is set. */
  statements(block = false): Statement[] {
    const result: Statement[] = [];
    while (this.peek() && !(block && this.isOp('}'))) {
      if (this.isOp(';')) {
        this.at++;
        continue;
      }
      const statement = this.statement();
      result.push(statement);
      if (statement.type !== 'if' && this.peek() && !(block && this.isOp('}'))) this.expect(';');
    }
    if (block && !this.peek()) throw new PGError("a block is not closed with '}'", this.line());
    return result;
  }

  private block(): Statement[] {
    this.expect('{');
    const body = this.statements(true);
    this.expect('}');
    return body;
  }

  private condition(): Expr {
    this.expect('(');
    const test = this.expression();
    this.expect(')');
    return test;
  }

  private statement(): Statement {
    const line = this.line();
    if (this.isWord('if')) {
      this.at++;
      const branches: Branch[] = [{ test: this.condition(), body: this.block() }];
      let otherwise: Statement[] | null = null;
      for (;;) {
        if (this.isWord('elsif')) {
          this.at++;
          branches.push({ test: this.condition(), body: this.block() });
        } else if (this.isWord('else')) {
          this.at++;
          otherwise = this.block();
          break;
        } else break;
      }
      return { type: 'if', branches, otherwise, line };
    }
    if (this.isWord('for') || this.isWord('foreach') || this.isWord('while') || this.isWord('unless') || this.isWord('sub')) {
      throw new PGError(`'${this.peek()!.value}' is not supported (only if/elsif/else)`, line);
    }
    const declared = this.isWord('my');
    if (declared) this.at++;
    const target = this.peek();
    if (target?.type === 'variable' && this.isOp('=', 1)) {
      this.at += 2;
      return { type: 'assign', name: target.value, value: this.expression(), line };
    }
    if (target?.type === 'array' && this.isOp('=', 1)) {
      this.at += 2;
      return { type: 'assignArray', name: target.value, value: this.expression(), line };
    }
    if (declared) throw new PGError("'my' must declare a scalar or an array, like my $a = ... or my @a = (...)", line);
    if (target?.type === 'variable' && this.isOp('[', 1)) {
      const start = this.at;
      this.at += 2;
      const index = this.expression();
      this.expect(']');
      if (this.isOp('=')) {
        this.at++;
        return { type: 'assignElement', name: target.value, index, value: this.expression(), line };
      }
      this.at = start;
    }
    return { type: 'expr', value: this.expression(), line };
  }

  /** A full expression: Perl's lowest precedence levels, `or` and `and`, down to the comma-free ones. */
  expression(): Expr {
    let left = this.lowAnd();
    while (this.isWord('or')) {
      const line = this.line();
      this.at++;
      left = { type: 'logical', op: '||', left, right: this.lowAnd(), line };
    }
    return left;
  }

  private lowAnd(): Expr {
    let left = this.lowNot();
    while (this.isWord('and')) {
      const line = this.line();
      this.at++;
      left = { type: 'logical', op: '&&', left, right: this.lowNot(), line };
    }
    return left;
  }

  private lowNot(): Expr {
    if (!this.isWord('not')) return this.conditional();
    const line = this.line();
    this.at++;
    return { type: 'not', operand: this.lowNot(), line };
  }

  private conditional(): Expr {
    const test = this.logical('||');
    if (!this.isOp('?')) return test;
    const line = this.line();
    this.at++;
    const then = this.conditional();
    this.expect(':');
    return { type: 'conditional', test, then, otherwise: this.conditional(), line };
  }

  private logical(op: '&&' | '||'): Expr {
    const operand = () => (op === '||' ? this.logical('&&') : this.comparison());
    let left = operand();
    while (this.isOp(op)) {
      const line = this.line();
      this.at++;
      left = { type: 'logical', op, left, right: operand(), line };
    }
    return left;
  }

  private comparisonOp(): string | null {
    const token = this.peek();
    return token && (token.type === 'op' || token.type === 'word') && comparisons.has(token.value) ? token.value : null;
  }

  private comparison(): Expr {
    let left = this.additive();
    for (let op = this.comparisonOp(); op; op = this.comparisonOp()) {
      const line = this.line();
      this.at++;
      if (left.type === 'binary' && comparisons.has(left.op)) {
        throw new PGError('chained comparisons are not supported; use && between them', line);
      }
      left = { type: 'binary', op, left, right: this.additive(), line };
    }
    return left;
  }

  private additive(): Expr {
    let left = this.term();
    while (this.isOp('+') || this.isOp('-') || this.isOp('.')) {
      const op = this.peek()!.value as string;
      const line = this.line();
      this.at++;
      left = { type: 'binary', op, left, right: this.term(), line };
    }
    return left;
  }

  private term(): Expr {
    let left = this.unary();
    while (this.isOp('*') || this.isOp('/') || this.isOp('%')) {
      const op = this.peek()!.value as string;
      const line = this.line();
      this.at++;
      left = { type: 'binary', op, left, right: this.unary(), line };
    }
    return left;
  }

  private unary(): Expr {
    const line = this.line();
    if (this.isOp('-')) {
      this.at++;
      return { type: 'negate', operand: this.unary(), line };
    }
    if (this.isOp('!')) {
      this.at++;
      return { type: 'not', operand: this.unary(), line };
    }
    if (this.isOp('+')) {
      this.at++;
      return this.unary();
    }
    return this.power();
  }

  private power(): Expr {
    const base = this.postfix();
    if (!this.isOp('**')) return base;
    const line = this.line();
    this.at++;
    // Perl's ** binds tighter than unary minus on its left and is right-associative.
    return { type: 'binary', op: '**', left: base, right: this.unary(), line };
  }

  private postfix(): Expr {
    let target = this.primary();
    while (this.isOp('->')) {
      this.at++;
      const name = this.peek();
      if (name?.type !== 'word') throw new PGError("expected a method name after '->'", this.line());
      this.at++;
      const args = this.isOp('(') ? this.args() : [];
      target = { type: 'method', target, name: name.value, args, line: name.line };
    }
    return target;
  }

  /** A list item: an expression or a range `a..b`. */
  private item(): Expr {
    const from = this.expression();
    if (!this.isOp('..')) return from;
    const line = this.line();
    this.at++;
    return { type: 'range', from, to: this.expression(), line };
  }

  /** Comma-separated items up to `close` (a trailing comma is allowed). */
  private items(close: string): Expr[] {
    const items: Expr[] = [];
    while (!this.isOp(close)) {
      if (!this.peek()) throw new PGError(`missing '${close}'`, this.line());
      items.push(this.item());
      if (!this.isOp(close)) this.expect(',');
    }
    this.at++;
    return items;
  }

  private args(): Arg[] {
    this.expect('(');
    const args: Arg[] = [];
    while (!this.isOp(')')) {
      const token = this.peek();
      if (!token) throw new PGError("missing ')'", this.line());
      if ((token.type === 'word' || token.type === 'string') && this.isOp('=>', 1)) {
        this.at += 2;
        args.push({ key: String(token.value), value: this.expression() });
      } else args.push({ value: this.item() });
      if (!this.isOp(')')) this.expect(',');
    }
    this.at++;
    return args;
  }

  private primary(): Expr {
    const token = this.peek();
    if (!token) throw new PGError('unexpected end of the code', this.line());
    const line = token.line;
    switch (token.type) {
      case 'number':
        this.at++;
        return { type: 'number', value: token.value, line };
      case 'string':
        this.at++;
        return { type: 'string', value: token.value, interpolate: token.interpolate, line };
      case 'variable':
        this.at++;
        if (this.isOp('[')) {
          this.at++;
          const index = this.expression();
          this.expect(']');
          return { type: 'element', name: token.value, index, line };
        }
        if (this.isOp('{')) throw new PGError('hashes are not supported', line);
        return { type: 'variable', name: token.value, line };
      case 'array':
      case 'lastIndex':
        this.at++;
        return { type: token.type, name: token.value, line };
      case 'word':
        this.at++;
        return { type: 'call', name: token.value, args: this.isOp('(') ? this.args() : [], line };
    }
    if (token.value === '(') {
      this.at++;
      const items = this.items(')');
      return items.length === 1 && items[0].type !== 'range' ? items[0] : { type: 'list', items, line };
    }
    if (token.value === '[') {
      this.at++;
      return { type: 'arrayRef', items: this.items(']'), line };
    }
    if (token.value === '{') throw new PGError('hash references are not supported', line);
    throw new PGError(`unexpected '${token.value}'`, line);
  }

  /** Parses one expression that must use every token. */
  whole(): Expr {
    const expr = this.expression();
    if (this.peek()) throw new PGError(`unexpected '${this.peek()!.value}'`, this.line());
    return expr;
  }
}

/** Parses Perl statements of the subset. */
export function parseStatements(source: string, line = 1): Statement[] {
  return new Parser(tokenize(source, line)).statements();
}

/** Parses a single Perl expression (an answer blank's `{...}` or `[@ ... @]`). */
export function parseExpression(source: string, line = 1): Expr {
  return new Parser(tokenize(source, line)).whole();
}
