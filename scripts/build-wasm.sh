#!/bin/sh
# Builds both wasm stages and writes their wasm-bindgen packages to web/src/wasm/.
#
#   scripts/build-wasm.sh [dev|release] [script|view|all]
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
profile="${1:-release}"
stage="${2:-all}"
target=wasm32-unknown-unknown

case "$profile" in
    dev) cargo_profile=""; out=debug ;;
    release) cargo_profile="--release"; out=release ;;
    *) echo "usage: $0 [dev|release] [script|view|all]" >&2; exit 2 ;;
esac

bindgen() {
    wasm-bindgen --target web --out-dir "$root/web/src/wasm/$1" \
        "$root/target/$1/$target/$out/pipeline_$1.wasm"
}

# Lua 5.1 is C: compile it with the WASI SDK and link WASI libc into the module.
# The browser supplies the WASI imports (web/src/engine/wasi.ts).
build_script() {
    sdk="${WASI_SDK_PATH:-$root/.tools/wasi-sdk}"
    [ -x "$sdk/bin/clang" ] || "$root/scripts/fetch-tools.sh"
    lib="$sdk/share/wasi-sysroot/lib/wasm32-wasip1"
    CC_wasm32_unknown_unknown="$sdk/bin/clang" \
    AR_wasm32_unknown_unknown="$sdk/bin/llvm-ar" \
    CFLAGS_wasm32_unknown_unknown="--target=wasm32-wasip1" \
    CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="-Lnative=$lib/eh -Lnative=$lib -lstatic=c++abi -lstatic=unwind -lstatic=wasi-emulated-process-clocks -lstatic=c" \
        cargo build -p pipeline-script --lib --target "$target" --target-dir "$root/target/script" $cargo_profile
    bindgen script
}

build_view() {
    cargo build -p pipeline-view --lib --target "$target" --target-dir "$root/target/view" $cargo_profile
    bindgen view
}

cd "$root"
case "$stage" in
    script) build_script ;;
    view) build_view ;;
    all) build_script; build_view ;;
    *) echo "usage: $0 [dev|release] [script|view|all]" >&2; exit 2 ;;
esac
