# Traceability

A browser playground: write LaTeX and Lua on the left, see the compiled page
and a Bevy WebGPU render on the right. The Lua script defines a 3D model
parametrically, animates it along a timeline, and annotates its surface.

Live at <https://tr.jpld001.workers.dev>. See [docs/ERD.md](docs/ERD.md) for
the design.

## Build

Requires Rust with the `wasm32-unknown-unknown` target, `wasm-bindgen-cli`
0.2.130, [just](https://github.com/casey/just) and Node.js. With Nix,
`nix develop` provides all of them, plus flatc and the WASI SDK.

```sh
just tools      # flatc, WASI SDK, lua-language-server -> .tools/
just wasm       # both wasm stages -> web/src/wasm/
just dev        # dev server with the lua-language-server bridge
just check      # Rust tests, API docs check, web typecheck
just deploy     # static site -> Cloudflare (wrangler.jsonc)
```

`just --list` shows every recipe. `web/dist` from `just site` is a plain
static site and deploys as-is to Cloudflare Pages (`just deploy-pages`).
