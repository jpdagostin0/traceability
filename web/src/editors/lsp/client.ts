import {
  findReferencesKeymap,
  formatKeymap,
  hoverTooltips,
  jumpToDefinitionKeymap,
  LSPClient,
  renameKeymap,
  serverDiagnostics,
  signatureHelp,
} from '@codemirror/lsp-client';
import { keymap } from '@codemirror/view';
import { publishDiagnostics } from './diagnostics';

/**
 * A client with hover, signature help and diagnostics. Completion is not
 * among its extensions: the Lua editor merges server completions with its own.
 */
export function createClient(rootUri: string): LSPClient {
  return new LSPClient({
    rootUri,
    // The first requests wait for the server to load its workspace.
    timeout: 10_000,
    extensions: [
      hoverTooltips(),
      signatureHelp(),
      // Kept for its capability and the document sync it schedules on edits.
      serverDiagnostics(),
      keymap.of([...formatKeymap, ...renameKeymap, ...jumpToDefinitionKeymap, ...findReferencesKeymap]),
    ],
    notificationHandlers: {
      'textDocument/publishDiagnostics': publishDiagnostics,
    },
  });
}
