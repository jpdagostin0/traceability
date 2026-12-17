import { linter, setDiagnostics, type Diagnostic } from '@codemirror/lint';
import { StateEffect, StateField, type ChangeDesc, type Extension, type Text } from '@codemirror/state';
import type { EditorView } from '@codemirror/view';
import type { EditorProblem } from './types';

/**
 * Where diagnostics come from. Each origin replaces only its own set, since
 * the lint state holds a single list.
 */
export type DiagnosticOrigin = 'problems' | 'server';

type Reported = Record<DiagnosticOrigin, readonly Diagnostic[]>;

function mapDiagnostics(diagnostics: readonly Diagnostic[], changes: ChangeDesc): readonly Diagnostic[] {
  return diagnostics.map((diagnostic) => {
    const from = changes.mapPos(diagnostic.from, 1);
    return { ...diagnostic, from, to: Math.max(from, changes.mapPos(diagnostic.to, -1)) };
  });
}

const replace = StateEffect.define<{ origin: DiagnosticOrigin; diagnostics: readonly Diagnostic[] }>({
  map: (value, changes) => ({ ...value, diagnostics: mapDiagnostics(value.diagnostics, changes) }),
});

const reported = StateField.define<Reported>({
  create: () => ({ problems: [], server: [] }),
  update(value, tr) {
    if (tr.docChanged) {
      value = { problems: mapDiagnostics(value.problems, tr.changes), server: mapDiagnostics(value.server, tr.changes) };
    }
    for (const effect of tr.effects) {
      if (effect.is(replace)) value = { ...value, [effect.value.origin]: effect.value.diagnostics };
    }
    return value;
  },
});

/**
 * Lint support for diagnostics pushed from outside. Keeping the lint state in
 * the configuration (rather than letting `setDiagnostics` append it) makes it
 * survive reconfiguration, such as a theme switch.
 */
export const reportedDiagnostics: Extension = [reported, linter(null)];

/** Replaces the diagnostics of one origin and shows them with the others. */
export function report(view: EditorView, origin: DiagnosticOrigin, diagnostics: readonly Diagnostic[]): void {
  const next = { ...view.state.field(reported), [origin]: diagnostics };
  view.dispatch(setDiagnostics(view.state, [...next.problems, ...next.server]), {
    effects: replace.of({ origin, diagnostics }),
  });
}

/** Turns problems reported by the app into diagnostics covering their line. */
export function problemDiagnostics(doc: Text, problems: readonly EditorProblem[]): Diagnostic[] {
  return problems.map(({ message, line }) => {
    const { from, to } = doc.line(Math.min(Math.max(line ?? 1, 1), doc.lines));
    return { from, to, severity: 'error', message, source: 'script' };
  });
}
