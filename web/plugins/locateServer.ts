import { accessSync, constants, statSync } from 'node:fs';
import path from 'node:path';

const name = process.platform === 'win32' ? 'lua-language-server.exe' : 'lua-language-server';

function isExecutable(file: string): boolean {
  try {
    accessSync(file, constants.X_OK);
    return statSync(file).isFile();
  } catch {
    return false;
  }
}

/**
 * Finds the lua-language-server binary: `LUA_LANGUAGE_SERVER`, then the copy
 * fetched into `.tools/` of the repository, then `PATH`. Null when there is none.
 */
export function locateServer(repository: string): string | null {
  const candidates = [
    process.env.LUA_LANGUAGE_SERVER,
    path.join(repository, '.tools', 'lua-language-server', 'bin', name),
    ...(process.env.PATH ?? '').split(path.delimiter).map((dir) => dir && path.join(dir, name)),
  ];
  return candidates.find((candidate) => candidate && isExecutable(candidate)) || null;
}
