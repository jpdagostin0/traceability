# Sample Pipeline

A browser playground: write LaTeX and Lua on the left, see the typeset page and
a Bevy WebGPU viewport on the right. The Lua script defines a 3D model
parametrically, animates it along a timeline, and annotates its surface.

See [docs/ERD.md](docs/ERD.md) for the design.

## Build

Requires Rust with the `wasm32-unknown-unknown` target, `wasm-bindgen-cli`
0.2.130, [just](https://github.com/casey/just) and Node.js.

```sh
just tools      # flatc, WASI SDK, lua-language-server -> .tools/
just wasm       # both wasm stages -> web/src/wasm/
just dev        # dev server with the lua-language-server bridge
```

`just --list` shows every recipe.
