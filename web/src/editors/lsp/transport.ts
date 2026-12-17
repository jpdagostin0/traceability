import type { Transport } from '@codemirror/lsp-client';

/**
 * A transport over an open WebSocket carrying one JSON-RPC message per frame,
 * the framing the `/lua-ls` bridge speaks.
 */
export function socketTransport(socket: WebSocket): Transport {
  const handlers = new Set<(message: string) => void>();
  socket.addEventListener('message', (event) => {
    if (typeof event.data !== 'string') return;
    for (const handler of handlers) handler(event.data);
  });
  return {
    send(message) {
      if (socket.readyState !== WebSocket.OPEN) throw new Error('The Lua language server is not connected');
      socket.send(message);
    },
    subscribe(handler) {
      handlers.add(handler);
    },
    unsubscribe(handler) {
      handlers.delete(handler);
    },
  };
}
