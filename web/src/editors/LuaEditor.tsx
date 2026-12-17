import { autocompletion } from '@codemirror/autocomplete';
import type { EditorView } from '@codemirror/view';
import { useCallback, useEffect, useMemo, useState } from 'react';
import { colorSwatches, luaColors } from './colorSwatches';
import { CodeEditor } from './CodeEditor';
import { report } from './diagnostics';
import { luaLanguage } from './languages';
import { registerLuaView } from './luaCommands';
import { luaCompletions } from './lua/completion';
import { serverCompletions } from './lsp/completion';
import { useLuaServer } from './lsp/useLuaServer';
import type { EditorProps } from './types';

const base = [
  luaLanguage,
  autocompletion({ override: [luaCompletions, serverCompletions] }),
  colorSwatches(luaColors),
];

/** Lua source editor, backed by lua-language-server when the dev server provides one. */
export function LuaEditor(props: EditorProps) {
  const server = useLuaServer();
  const [view, setView] = useState<EditorView | null>(null);
  const onView = useCallback((created: EditorView) => {
    setView(created);
    registerLuaView(created);
  }, []);
  const extensions = useMemo(
    () => (server ? [base, server.client.plugin(server.documentUri, 'lua')] : base),
    [server],
  );

  // Without a server its last diagnostics would stay on screen forever.
  useEffect(() => {
    if (!server && view) report(view, 'server', []);
  }, [server, view]);

  return <CodeEditor {...props} extensions={extensions} label="Lua source" onView={onView} />;
}
