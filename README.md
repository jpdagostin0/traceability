# Sample Pipeline

A browser playground: write LaTeX and Lua on the left, see the typeset page and
a Bevy WebGPU viewport on the right. The Lua script defines a 3D model
parametrically, animates it along a timeline, and annotates its surface.

See [docs/ERD.md](docs/ERD.md) for the design.

## Build

Requires Rust with the `wasm32-unknown-unknown` target, `wasm-bindgen-cli`
0.2.130 and Node.js.

```sh
scripts/fetch-tools.sh     # flatc, WASI SDK, lua-language-server -> .tools/
scripts/build-wasm.sh      # both wasm stages -> web/src/wasm/
cd web
npm install
npm run dev
```
