import { spawn, type ChildProcess } from 'node:child_process';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { StreamMessageReader, StreamMessageWriter, type Message } from 'vscode-jsonrpc/node';
import type { WebSocket } from 'ws';

// Kept out of the server's install directory, which may be read-only.
const scratch = path.join(tmpdir(), 'sample-pipeline-lua-ls');

const running = new Set<ChildProcess>();

/**
 * Spawns a language server for one socket and relays JSON-RPC both ways: one
 * message per socket frame, Content-Length framing on the process's stdio.
 * The process lives exactly as long as the socket.
 */
export function bridge(socket: WebSocket, binary: string, workspace: string): void {
  const child = spawn(
    binary,
    [`--logpath=${path.join(scratch, 'log')}`, `--metapath=${path.join(scratch, 'meta')}`],
    { cwd: workspace, stdio: ['pipe', 'pipe', 'ignore'] },
  );
  running.add(child);

  const reader = new StreamMessageReader(child.stdout);
  const writer = new StreamMessageWriter(child.stdin);

  reader.listen((message) => {
    if (socket.readyState === socket.OPEN) socket.send(JSON.stringify(message));
  });
  // A dying process breaks its pipes before `exit` fires.
  reader.onError(() => socket.close());
  writer.onError(() => socket.close());
  child.stdin.on('error', () => socket.close());

  socket.on('message', (data) => {
    let message: Message;
    try {
      message = JSON.parse(data.toString()) as Message;
    } catch {
      socket.close(1007, 'Expected one JSON-RPC message per frame');
      return;
    }
    void writer.write(message);
  });

  const stop = () => {
    reader.dispose();
    writer.dispose();
    child.kill();
  };
  socket.on('close', stop);
  socket.on('error', stop);

  child.on('error', () => socket.close(1011, 'Could not start lua-language-server'));
  child.on('exit', () => {
    running.delete(child);
    socket.close();
  });
}

/** Kills every language server still running. */
export function stopAll(): void {
  for (const child of running) child.kill();
}

process.once('exit', stopAll);
