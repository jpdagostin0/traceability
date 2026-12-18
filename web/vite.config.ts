import { statSync } from "node:fs";
import { fileURLToPath } from "node:url";
import react from "@vitejs/plugin-react";
import { defineConfig, type Plugin } from "vite";
import { luaLanguageServer } from "./plugins/luaLanguageServer.ts";

const wasi = fileURLToPath(new URL("./src/engine/wasi.ts", import.meta.url));
const demos = fileURLToPath(new URL("../demos", import.meta.url));
const viewWasm = fileURLToPath(new URL("./src/wasm/view/pipeline_view_bg.wasm", import.meta.url));

/**
 * The view's wasm size, for the loading screen's progress bar: served
 * compressed, the response's Content-Length is not the byte count the page
 * reads. 0 when the wasm has not been built.
 */
const viewWasmBytes = statSync(viewWasm, { throwIfNoEntry: false })?.size ?? 0;

/**
 * Vite watches only its root and the files it has loaded, so a chapter
 * folder created under demos/ (outside the root) would not reach the globs
 * in src/demos/catalog.ts until a restart. Watching the folder lets the
 * glob plugin see new files.
 */
function watchDemos(): Plugin {
  return {
    name: "watch-demos",
    configureServer(server) {
      server.watcher.add(demos);
    },
  };
}

/**
 * bootstrap-icons and KaTeX declare `font-display: block`, which hides text
 * until their fonts arrive; swap shows it right away (Lighthouse
 * font-display). Rewritten at build time because their CSS ships that way.
 */
const fontDisplaySwap = {
  postcssPlugin: "font-display-swap",
  AtRule: {
    "font-face": (rule: {
      walkDecls: (
        prop: string,
        visit: (decl: { value: string }) => void
      ) => void;
    }) => {
      rule.walkDecls("font-display", (decl) => {
        if (decl.value === "block") decl.value = "swap";
      });
    },
  },
};

export default defineConfig({
  base: "./",
  plugins: [react(), luaLanguageServer(), watchDemos()],
  define: { __VIEW_WASM_BYTES__: JSON.stringify(viewWasmBytes) },
  resolve: {
    // The script stage links WASI libc; its imports resolve to a browser shim.
    alias: { wasi_snapshot_preview1: wasi },
  },
  // Example scripts (lua/) and demo chapters (demos/) are imported from the repository root.
  server: { fs: { allow: [".."] } },
  // The font's glyph ranges (src/engine/tex.ts) import its `svg.js` and
  // MathJax by relative paths; pre-bundling either would make second copies,
  // which the ranges register with while the renderer waits on the first.
  optimizeDeps: { exclude: ["@mathjax/src", "@mathjax/mathjax-newcm-font"] },
  worker: { format: "es" },
  css: {
    postcss: { plugins: [fontDisplaySwap] },
    // Bootstrap 5.3's SCSS predates the Sass module system; its partials are
    // imported as-is until Bootstrap ships a module version.
    preprocessorOptions: {
      scss: {
        quietDeps: true,
        silenceDeprecations: [
          "import",
          "global-builtin",
          "color-functions",
          "if-function",
        ],
      },
    },
  },
  // The repository is public; maps let tools and Lighthouse resolve the bundles to sources.
  build: { target: "esnext", sourcemap: true },
});
