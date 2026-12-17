import type { IncomingMessage, Server } from 'node:http';
import type { Http2SecureServer } from 'node:http2';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import type { Connect, Plugin, ResolvedConfig } from 'vite';
import { WebSocketServer } from 'ws';
import { bridge, stopAll } from './bridge.ts';
import { locateServer } from './locateServer.ts';

const repository = fileURLToPath(new URL('../..', import.meta.url));
const workspace = path.join(repository, 'lua');

/** What `GET /lua-ls/info` answers when a language server can be started. */
export interface LuaLanguageServerInfo {
  available: true;
  /** The workspace the server is started in: `lua/` of the repository. */
  rootUri: string;
  /** The URI the editor opens its buffer under, inside the workspace. */
  documentUri: string;
}

const info: LuaLanguageServerInfo = {
  available: true,
  rootUri: pathToFileURL(workspace).href,
  documentUri: pathToFileURL(path.join(workspace, 'playground', 'main.lua')).href,
};

interface Host {
  config: ResolvedConfig;
  middlewares: Connect.Server;
  httpServer: Server | Http2SecureServer | null;
}

function pathname(request: IncomingMessage): string {
  return new URL(request.url ?? '/', 'http://localhost').pathname;
}

// Browsers let any page open a socket to localhost, so only this app may connect.
function sameOrigin(request: IncomingMessage): boolean {
  const origin = request.headers.origin;
  return !origin || URL.parse(origin)?.host === request.headers.host;
}

function attach({ config, middlewares, httpServer }: Host): void {
  const base = config.base.startsWith('/') ? config.base : '/';
  const route = `${base}lua-ls`;

  middlewares.use((request, response, next) => {
    if (pathname(request) !== `${route}/info`) return next();
    const available = locateServer(repository) !== null;
    // A 200 either way keeps the probe out of the browser console.
    response.setHeader('Content-Type', 'application/json');
    response.setHeader('Cache-Control', 'no-store');
    response.end(JSON.stringify(available ? info : { available: false }));
  });

  if (!httpServer) return;
  const sockets = new WebSocketServer({ noServer: true });

  // Vite's own HMR socket shares this server; anything not ours is left alone.
  httpServer.on('upgrade', (request: IncomingMessage, socket, head) => {
    if (pathname(request) !== route) return;
    const binary = sameOrigin(request) ? locateServer(repository) : null;
    if (!binary) {
      socket.end('HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n');
      return;
    }
    sockets.handleUpgrade(request, socket, head, (client) => bridge(client, binary, workspace));
  });
  httpServer.on('close', () => {
    for (const client of sockets.clients) client.terminate();
  });
}

/** Bridges lua-language-server to the browser over a WebSocket at `/lua-ls`. */
export function luaLanguageServer(): Plugin {
  return {
    name: 'lua-language-server',
    configureServer: attach,
    configurePreviewServer: attach,
    closeServer: stopAll,
    closePreviewServer: stopAll,
  };
}
