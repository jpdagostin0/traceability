#!/bin/sh
# Regenerates the API reference (web/src/generated/api.json) and the
# lua-language-server definitions (lua/library/pipeline.lua) from the doc
# comments in crates/script and crates/view. With --check nothing is written
# and the exit status is 1 when the committed files are stale. Other options:
# crates/docgen/README.md.
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
cargo run -q -p pipeline-docgen -- "$@"
