import { useEffect, useMemo, useState, useSyncExternalStore } from 'react';
import { connection, type LuaServer } from './connection';

const claimed = new Set<string>();

// The client's workspace holds one editor per document, so a second Lua
// editor on the page gets a sibling document instead of failing.
function useDocumentUri(base: string | undefined): string | null {
  const [uri, setUri] = useState<string | null>(null);
  useEffect(() => {
    if (!base) return;
    let candidate = base;
    for (let n = 2; claimed.has(candidate); n++) candidate = base.replace(/(\.lua)?$/, `-${n}.lua`);
    claimed.add(candidate);
    setUri(candidate);
    return () => {
      claimed.delete(candidate);
      setUri(null);
    };
  }, [base]);
  return uri;
}

/** The Lua language server for one editor, or null while there is none. */
export function useLuaServer(): LuaServer | null {
  const server = useSyncExternalStore(connection.subscribe, connection.getServer, () => null);
  const documentUri = useDocumentUri(server?.documentUri);
  return useMemo(() => (server && documentUri ? { client: server.client, documentUri } : null), [server, documentUri]);
}
