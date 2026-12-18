// The Perl that PG problems are written in, cut down to what the supported
// subset needs: scalar assignments, arithmetic, strings with interpolation,
// calls of the PG/MathObjects functions and a few method chains.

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
  | { type: 'variable' | 'word' | 'op'; value: string; line: number };

const operatorTokens = ['=>', '->', '**', '+', '-', '*', '/', '%', '.', ',', ';', '(', ')', '='];

/** Splits Perl source into tokens; `line` is the line number of the source's first line. */
export function tokenize(source: string, line = 1): Token[] {
  const tokens: Token[] = [];
  let i = 0;
  const fail = (message: string): never => {
    throw new PGError(message, line);
  };
  while (i < source.length) {
    const c = source[i];
    if (c === '\n') {
      line++;
      i++;
    } else if (/\s/.test(c)) i++;
    else if (c === '#') {
      while (i < source.length && source[i] !== '\n') i++;
    } else if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(source[i + 1] ?? ''))) {
      const match = /^(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?/.exec(source.slice(i))!;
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
    } else if (c === '$') {
      const match = /^\$(\w+)/.exec(source.slice(i));
      if (!match) fail(`unsupported variable syntax near '${source.slice(i, i + 10)}'`);
      tokens.push({ type: 'variable', value: match![1], line });
      i += match![0].length;
    } else if (/[A-Za-z_]/.test(c)) {
      const word = /^\w+/.exec(source.slice(i))![0];
      tokens.push({ type: 'word', value: word, line });
      i += word.length;
    } else {
      const op = operatorTokens.find((o) => source.startsWith(o, i));
      if (!op) {
        const hint = c === '@' ? ' (arrays are not supported)' : c === '[' || c === '{' ? ' (array and hash references are not supported)' : '';
        fail(`unexpected '${c}'${hint}`);
      }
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
  | { type: 'variable'; name: string; line: number }
  | { type: 'binary'; op: string; left: Expr; right: Expr; line: number }
  | { type: 'negate'; operand: Expr; line: number }
  | { type: 'call'; name: string; args: Arg[]; line: number }
  | { type: 'method'; target: Expr; name: string; args: Arg[]; line: number };

/** An argument: positional, or `key => value` (a bare word key is a string). */
export interface Arg {
  key?: string;
  value: Expr;
}

/** One statement: `[my] $name = expr;` or an expression evaluated for its effect. */
export type Statement = { type: 'assign'; name: string; value: Expr; line: number } | { type: 'expr'; value: Expr; line: number };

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

  private expect(value: string) {
    if (!this.isOp(value)) {
      const token = this.peek();
      throw new PGError(`expected '${value}' but found ${token ? `'${'value' in token ? token.value : ''}'` : 'the end'}`, this.line());
    }
    this.at++;
  }

  statements(): Statement[] {
    const result: Statement[] = [];
    while (this.peek()) {
      if (this.isOp(';')) {
        this.at++;
        continue;
      }
      const line = this.line();
      const token = this.peek()!;
      if (token.type === 'word' && token.value === 'my') this.at++;
      const target = this.peek();
      if (target?.type === 'variable' && this.isOp('=', 1)) {
        this.at += 2;
        result.push({ type: 'assign', name: target.value, value: this.expression(), line });
      } else {
        if (token.type === 'word' && token.value === 'my') throw new PGError("'my' must declare a scalar like my $a = ...", line);
        result.push({ type: 'expr', value: this.expression(), line });
      }
      if (this.peek()) this.expect(';');
    }
    return result;
  }

  expression(): Expr {
    let left = this.term();
    while (this.isOp('+') || this.isOp('-') || this.isOp('.')) {
      const op = (this.peek() as { value: string }).value;
      const line = this.line();
      this.at++;
      left = { type: 'binary', op, left, right: this.term(), line };
    }
    return left;
  }

  private term(): Expr {
    let left = this.unary();
    while (this.isOp('*') || this.isOp('/') || this.isOp('%')) {
      const op = (this.peek() as { value: string }).value;
      const line = this.line();
      this.at++;
      left = { type: 'binary', op, left, right: this.unary(), line };
    }
    return left;
  }

  private unary(): Expr {
    if (this.isOp('-')) {
      const line = this.line();
      this.at++;
      return { type: 'negate', operand: this.unary(), line };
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

  private args(): Arg[] {
    this.expect('(');
    const args: Arg[] = [];
    while (!this.isOp(')')) {
      const token = this.peek();
      if (!token) throw new PGError("missing ')'", this.line());
      if ((token.type === 'word' || token.type === 'string') && this.isOp('=>', 1)) {
        this.at += 2;
        args.push({ key: String(token.value), value: this.expression() });
      } else args.push({ value: this.expression() });
      if (!this.isOp(')')) this.expect(',');
    }
    this.at++;
    return args;
  }

  private primary(): Expr {
    const token = this.peek();
    if (!token) throw new PGError('unexpected end of the code', this.line());
    switch (token.type) {
      case 'number':
        this.at++;
        return { type: 'number', value: token.value, line: token.line };
      case 'string':
        this.at++;
        return { type: 'string', value: token.value, interpolate: token.interpolate, line: token.line };
      case 'variable':
        this.at++;
        return { type: 'variable', name: token.value, line: token.line };
      case 'word':
        this.at++;
        return { type: 'call', name: token.value, args: this.isOp('(') ? this.args() : [], line: token.line };
    }
    if (token.value === '(') {
      this.at++;
      const inner = this.expression();
      this.expect(')');
      return inner;
    }
    throw new PGError(`unexpected '${token.value}'`, token.line);
  }

  /** Parses one expression that must use every token. */
  whole(): Expr {
    const expr = this.expression();
    if (this.peek()) throw new PGError(`unexpected '${'value' in this.peek()! ? this.peek()!.value : ''}'`, this.line());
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
