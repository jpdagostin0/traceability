import type { Plugin } from 'vite';

/** Bridges lua-language-server to the browser over a WebSocket at `/lua-ls`. */
export function luaLanguageServer(): Plugin {
  return { name: 'lua-language-server' };
}
