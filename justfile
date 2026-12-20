# Build recipes. `just --list` shows them all.

set shell := ["sh", "-eu", "-c"]

root := justfile_directory()
tools := root / ".tools"
target := "wasm32-unknown-unknown"
flatc_version := "26.12.11"
wasi_sdk_version := "34"
lua_ls_version := "3.19.4"

# Lists the recipes.
default:
    @just --list

# Downloads flatc, the WASI SDK and lua-language-server into .tools/.
[script('sh')]
tools:
    set -eu
    tools="{{tools}}"
    mkdir -p "$tools/bin"
    case "$(uname -m)" in
        x86_64) wasi_arch=x86_64; luals_arch=x64 ;;
        aarch64 | arm64) wasi_arch=arm64; luals_arch=arm64 ;;
        *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
    esac
    fetch() { curl -fsSL --retry 3 -o "$2" "$1"; }
    if [ ! -x "$tools/bin/flatc" ]; then
        echo "fetching flatc {{flatc_version}}"
        fetch "https://github.com/google/flatbuffers/releases/download/v{{flatc_version}}/Linux.flatc.binary.clang%2B%2B-18.zip" "$tools/flatc.zip"
        unzip -o -q "$tools/flatc.zip" -d "$tools/bin"
        chmod +x "$tools/bin/flatc"
        rm "$tools/flatc.zip"
    fi
    if [ -z "${WASI_SDK_PATH:-}" ] && [ ! -d "$tools/wasi-sdk" ]; then
        echo "fetching wasi-sdk {{wasi_sdk_version}}"
        name="wasi-sdk-{{wasi_sdk_version}}.0-$wasi_arch-linux"
        fetch "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-{{wasi_sdk_version}}/$name.tar.gz" "$tools/wasi-sdk.tar.gz"
        tar -xzf "$tools/wasi-sdk.tar.gz" -C "$tools"
        mv "$tools/$name" "$tools/wasi-sdk"
        rm "$tools/wasi-sdk.tar.gz"
    fi
    if [ ! -x "$tools/lua-language-server/bin/lua-language-server" ]; then
        echo "fetching lua-language-server {{lua_ls_version}}"
        mkdir -p "$tools/lua-language-server"
        fetch "https://github.com/LuaLS/lua-language-server/releases/download/{{lua_ls_version}}/lua-language-server-{{lua_ls_version}}-linux-$luals_arch.tar.gz" "$tools/luals.tar.gz"
        tar -xzf "$tools/luals.tar.gz" -C "$tools/lua-language-server"
        rm "$tools/luals.tar.gz"
    fi
    echo "tools ready in $tools"

# Regenerates the FlatBuffers bindings for Rust and TypeScript from schema/.
[script('sh')]
proto:
    set -eu
    flatc="${FLATC:-{{tools}}/bin/flatc}"
    [ -x "$flatc" ] || just tools
    rust_out="{{root}}/crates/proto/src/generated"
    ts_out="{{root}}/web/src/proto"
    rm -rf "$rust_out" "$ts_out"
    "$flatc" --rust --gen-all --gen-object-api --rust-module-root-file -o "$rust_out" "{{root}}/schema/pipeline.fbs"
    "$flatc" --ts --gen-all --gen-object-api -o "$ts_out" "{{root}}/schema/pipeline.fbs"

# Builds the script stage (Lua 5.1) into web/src/wasm/script. Profile: dev or release.
[script('sh')]
wasm-script profile="release":
    set -eu
    # Lua is C: compile it with the WASI SDK and link WASI libc into the module.
    # The browser supplies the WASI imports (web/src/engine/wasi.ts).
    sdk="${WASI_SDK_PATH:-{{tools}}/wasi-sdk}"
    [ -x "$sdk/bin/clang" ] || just tools
    lib="$sdk/share/wasi-sysroot/lib/wasm32-wasip1"
    CC_wasm32_unknown_unknown="$sdk/bin/clang" \
    AR_wasm32_unknown_unknown="$sdk/bin/llvm-ar" \
    CFLAGS_wasm32_unknown_unknown="--target=wasm32-wasip1" \
    CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="-Lnative=$lib/eh -Lnative=$lib -lstatic=c++abi -lstatic=unwind -lstatic=wasi-emulated-process-clocks -lstatic=c" \
        cargo build -p pipeline-script --lib --target {{target}} --target-dir "{{root}}/target/script" {{ if profile == "release" { "--release" } else { "" } }}
    wasm-bindgen --target web --out-dir "{{root}}/web/src/wasm/script" \
        "{{root}}/target/script/{{target}}/{{ if profile == "release" { "release" } else { "debug" } }}/pipeline_script.wasm"

# Builds the Bevy view into web/src/wasm/view. Profile: dev or release.
wasm-view profile="release":
    cargo build -p pipeline-view --lib --target {{target}} --target-dir "{{root}}/target/view" {{ if profile == "release" { "--release" } else { "" } }}
    wasm-bindgen --target web --out-dir "{{root}}/web/src/wasm/view" \
        "{{root}}/target/view/{{target}}/{{ if profile == "release" { "release" } else { "debug" } }}/pipeline_view.wasm"

# Builds the narration voice's pitch reshaping (WORLD) into web/src/wasm/voice. Profile: dev or release.
[script('sh')]
wasm-voice profile="release":
    set -eu
    # WORLD is C++: compile it with the WASI SDK and link WASI libc and libc++
    # (the no-exceptions build: WORLD never throws).
    sdk="${WASI_SDK_PATH:-{{tools}}/wasi-sdk}"
    [ -x "$sdk/bin/clang" ] || just tools
    lib="$sdk/share/wasi-sysroot/lib/wasm32-wasip1"
    CXX_wasm32_unknown_unknown="$sdk/bin/clang++" \
    AR_wasm32_unknown_unknown="$sdk/bin/llvm-ar" \
    CXXFLAGS_wasm32_unknown_unknown="--target=wasm32-wasip1 -fno-exceptions" \
    CXXSTDLIB_wasm32_unknown_unknown="c++" \
    CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="-Lnative=$lib/noeh -Lnative=$lib -lstatic=c++abi -lstatic=c" \
        cargo build -p pipeline-voice --lib --target {{target}} --target-dir "{{root}}/target/voice" {{ if profile == "release" { "--release" } else { "" } }}
    wasm-bindgen --target web --out-dir "{{root}}/web/src/wasm/voice" \
        "{{root}}/target/voice/{{target}}/{{ if profile == "release" { "release" } else { "debug" } }}/pipeline_voice.wasm"

# Builds every wasm module. Profile: dev or release.
[parallel]
wasm profile="release": (wasm-script profile) (wasm-view profile) (wasm-voice profile)

# Shrinks the release wasm with wasm-opt: hosts cap static files at 25 MiB.
[script('sh')]
wasm-opt:
    set -eu
    opt="{{root}}/web/node_modules/.bin/wasm-opt"
    [ -x "$opt" ] || just npm
    for wasm in "{{root}}"/web/src/wasm/*/*_bg.wasm; do
        # Only the features the modules use (Lua's C++ unwinder needs exception
        # handling, faer carries SIMD paths it only takes when enabled); `-all`
        # also enables proposals browsers can't load yet.
        "$opt" -Oz --enable-bulk-memory --enable-nontrapping-float-to-int --enable-sign-ext \
            --enable-mutable-globals --enable-reference-types --enable-multivalue --enable-exception-handling --enable-simd \
            "$wasm" -o "$wasm.opt"
        mv "$wasm.opt" "$wasm"
        echo "$(basename "$wasm"): $(wc -c < "$wasm") bytes"
    done

# Builds the static site into web/dist (release wasm, optimised).
site: (wasm "release") wasm-opt npm
    cd web && npm run build
    big=$(find web/dist -type f -size +25M); [ -z "$big" ] || { echo "over 25 MiB: $big" >&2; exit 1; }

# Deploys web/dist to Cloudflare Workers static assets (wrangler.jsonc).
deploy: site
    cd web && npx wrangler deploy --config ../wrangler.jsonc

# Deploys web/dist to a Cloudflare Pages project instead.
deploy-pages project="traceability": site
    cd web && npx wrangler pages deploy dist --project-name {{project}}

# Regenerates web/src/generated/api.json and lua/library/pipeline.lua. `just docs --check` only checks.
docs *args:
    cargo run -q -p pipeline-docgen -- {{args}}

# Prints a narration.vtt skeleton: a video's captions retimed onto a scene's sections (`scene:section(name, { source = s })`). Extra args: `--end <seconds>` drops the outro.
narrate scene captions *args:
    cargo run -q --release -p pipeline-script --example narrate -- {{scene}} {{captions}} {{args}}

# Lines a chapter's text up with its scene and counts its structure: sections, anchors, figures, theorems, questions, unplaced problems. `just chapter-check calculus/04-chain-rule-and-product-rule`
chapter-check chapter:
    cargo run -q --release -p pipeline-script --example chapter_check -- {{chapter}}

# Installs the web dependencies.
npm:
    cd web && npm ci

# Runs the dev server (with the lua-language-server bridge).
dev: npm
    cd web && npm run dev

# Renders stills on software WebGPU (SwiftShader) in headless Chromium, against a running dev server.
check-stills url="http://127.0.0.1:5173/":
    cd web && node scripts/check-stills.mjs --url {{url}}

# Runs the Rust tests, the docs check and the web typecheck.
check:
    cargo test
    just docs --check
    cd web && npm run typecheck
