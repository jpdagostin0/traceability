import type { LSPClient } from '@codemirror/lsp-client';
import { createClient } from './client';
import { socketTransport } from './transport';

/** A language server ready to serve a document. */
export interface LuaServer {
  client: LSPClient;
  /** Where the editor's buffer lives in the server's workspace. */
  documentUri: string;
}

interface ServerInfo {
  available: true;
  rootUri: string;
  documentUri: string;
}

function endpoint(path: string): URL {
  return new URL(path, document.baseURI);
}

// Only the dev server hosts the bridge. Other hosts answer 404 or with the app's HTML.
async function probe(): Promise<ServerInfo | null> {
  if (!import.meta.env.DEV) return null;
  try {
    const response = await fetch(endpoint('lua-ls/info'), { cache: 'no-store' });
    if (!response.ok || !response.headers.get('content-type')?.includes('application/json')) return null;
    const info = (await response.json()) as Partial<ServerInfo> | null;
    if (info?.available !== true || typeof info.rootUri !== 'string' || typeof info.documentUri !== 'string') {
      return null;
    }
    return info as ServerInfo;
  } catch {
    return null;
  }
}

const firstRetryDelay = 1_000;
const maxRetryDelay = 30_000;
// Long enough to outlive a remount, so React's strict mode does not restart the server.
const lingerTime = 2_000;

/**
 * The connection to lua-language-server shared by every Lua editor. It opens
 * when the first editor subscribes, closes shortly after the last one leaves,
 * and reconnects with backoff when the socket drops. A page that never
 * reached a server (a static build) does not keep trying.
 */
class Connection {
  private server: LuaServer | null = null;
  private listeners = new Set<() => void>();
  private socket: WebSocket | null = null;
  private connecting = false;
  private connectedOnce = false;
  private retries = 0;
  private retryTimer: ReturnType<typeof setTimeout> | undefined;
  private lingerTimer: ReturnType<typeof setTimeout> | undefined;

  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    clearTimeout(this.lingerTimer);
    if (!this.socket && !this.connecting) void this.connect();
    return () => {
      this.listeners.delete(listener);
      if (this.listeners.size === 0) this.lingerTimer = setTimeout(() => this.close(), lingerTime);
    };
  };

  getServer = (): LuaServer | null => this.server;

  private publish(server: LuaServer | null) {
    this.server = server;
    for (const listener of this.listeners) listener();
  }

  private async connect() {
    this.connecting = true;
    const info = await probe();
    this.connecting = false;
    if (this.listeners.size === 0 || this.socket) return;
    if (!info) {
      if (this.connectedOnce) this.retry();
      return;
    }

    const url = endpoint('lua-ls');
    url.protocol = url.protocol === 'https:' ? 'wss:' : 'ws:';
    const socket = new WebSocket(url);
    const client = createClient(info.rootUri);
    this.socket = socket;

    socket.addEventListener('open', () => {
      client.connect(socketTransport(socket));
      client.initializing.then(
        () => {
          if (this.socket !== socket) return;
          this.retries = 0;
          this.connectedOnce = true;
          this.publish({ client, documentUri: info.documentUri });
        },
        () => socket.close(),
      );
    });
    socket.addEventListener('close', () => {
      if (this.socket !== socket) return;
      this.socket = null;
      client.disconnect();
      this.publish(null);
      if (this.listeners.size > 0) this.retry();
    });
  }

  private retry() {
    clearTimeout(this.retryTimer);
    const delay = Math.min(maxRetryDelay, firstRetryDelay * 2 ** this.retries++);
    this.retryTimer = setTimeout(() => {
      if (this.listeners.size > 0 && !this.socket && !this.connecting) void this.connect();
    }, delay);
  }

  private close() {
    if (this.listeners.size > 0) return;
    clearTimeout(this.retryTimer);
    this.socket?.close();
  }
}

/** The one connection of this page. */
export const connection = new Connection();
