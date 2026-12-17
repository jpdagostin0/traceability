#!/bin/sh
# Regenerates the API reference (web/src/generated/api.json) and the
# lua-language-server definitions (lua/library/pipeline.lua).
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
cargo run -q -p pipeline-docgen -- "$@"
