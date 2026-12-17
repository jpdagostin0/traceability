import type { Diagnostic } from '@codemirror/lint';
import { LSPPlugin, type LSPClient } from '@codemirror/lsp-client';
import { report } from '../diagnostics';

interface Position {
  line: number;
  character: number;
}

interface ServerDiagnostic {
  range: { start: Position; end: Position };
  severity?: number;
  code?: string | number;
  source?: string;
  message: string;
}

interface PublishDiagnosticsParams {
  uri: string;
  version?: number;
  diagnostics: ServerDiagnostic[];
}

const severities: Diagnostic['severity'][] = ['error', 'error', 'warning', 'info', 'hint'];

/**
 * Handles `textDocument/publishDiagnostics` like the client's own handler, but
 * reports through `report` so the server's diagnostics sit next to the
 * problems the app reports instead of replacing them.
 */
export function publishDiagnostics(client: LSPClient, params: PublishDiagnosticsParams): boolean {
  const file = client.workspace.getFile(params.uri);
  if (!file || (params.version != null && params.version !== file.version)) return false;
  const view = file.getView();
  const plugin = view && LSPPlugin.get(view);
  if (!view || !plugin) return false;
  // Unversioned diagnostics may describe an older document than the one
  // synced last, so positions past its end are dropped rather than trusted.
  const doc = plugin.syncedDoc;
  const position = ({ line, character }: Position) => {
    if (line >= doc.lines) return null;
    const { from, length } = doc.line(line + 1);
    return plugin.unsyncedChanges.mapPos(from + Math.min(character, length));
  };
  const diagnostics: Diagnostic[] = [];
  for (const item of params.diagnostics) {
    const from = position(item.range.start);
    const to = position(item.range.end);
    if (from === null || to === null) continue;
    diagnostics.push({
      from,
      to: Math.max(from, to),
      severity: severities[item.severity ?? 1] ?? 'error',
      message: item.message,
      source: item.code != null ? `${item.source ?? 'Lua'} (${item.code})` : item.source,
    });
  }
  report(view, 'server', diagnostics);
  return true;
}
