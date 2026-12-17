import { fileURLToPath } from 'node:url';
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';
import { luaLanguageServer } from './plugins/luaLanguageServer.ts';

const wasi = fileURLToPath(new URL('./src/engine/wasi.ts', import.meta.url));

export default defineConfig({
  base: './',
  plugins: [react(), luaLanguageServer()],
  resolve: {
    // The script stage links WASI libc; its imports resolve to a browser shim.
    alias: { wasi_snapshot_preview1: wasi },
  },
  // Example scripts (lua/) and demo chapters (demos/) are imported from the repository root.
  server: { fs: { allow: ['..'] } },
  worker: { format: 'es' },
  build: { target: 'esnext' },
});
