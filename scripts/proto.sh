#!/bin/sh
# Regenerates the FlatBuffers bindings for Rust and TypeScript from schema/.
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
flatc="${FLATC:-$root/.tools/bin/flatc}"
[ -x "$flatc" ] || "$root/scripts/fetch-tools.sh"

rust_out="$root/crates/proto/src/generated"
ts_out="$root/web/src/proto"
rm -rf "$rust_out" "$ts_out"

"$flatc" --rust --gen-all --gen-object-api --rust-module-root-file -o "$rust_out" "$root/schema/pipeline.fbs"
"$flatc" --ts --gen-all --gen-object-api -o "$ts_out" "$root/schema/pipeline.fbs"
