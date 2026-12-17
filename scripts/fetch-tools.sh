#!/bin/sh
# Downloads the pinned build tools into .tools/ (flatc, WASI SDK, lua-language-server).
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tools="$root/.tools"
mkdir -p "$tools/bin"

FLATC_VERSION=26.12.11
WASI_SDK_VERSION=34
LUA_LS_VERSION=3.19.4

case "$(uname -m)" in
    x86_64) wasi_arch=x86_64; luals_arch=x64 ;;
    aarch64 | arm64) wasi_arch=arm64; luals_arch=arm64 ;;
    *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

fetch() {
    curl -fsSL --retry 3 -o "$2" "$1"
}

if [ ! -x "$tools/bin/flatc" ]; then
    echo "fetching flatc $FLATC_VERSION"
    fetch "https://github.com/google/flatbuffers/releases/download/v$FLATC_VERSION/Linux.flatc.binary.clang%2B%2B-18.zip" "$tools/flatc.zip"
    unzip -o -q "$tools/flatc.zip" -d "$tools/bin"
    chmod +x "$tools/bin/flatc"
    rm "$tools/flatc.zip"
fi

if [ -z "${WASI_SDK_PATH:-}" ] && [ ! -d "$tools/wasi-sdk" ]; then
    echo "fetching wasi-sdk $WASI_SDK_VERSION"
    name="wasi-sdk-$WASI_SDK_VERSION.0-$wasi_arch-linux"
    fetch "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-$WASI_SDK_VERSION/$name.tar.gz" "$tools/wasi-sdk.tar.gz"
    tar -xzf "$tools/wasi-sdk.tar.gz" -C "$tools"
    mv "$tools/$name" "$tools/wasi-sdk"
    rm "$tools/wasi-sdk.tar.gz"
fi

if [ ! -x "$tools/lua-language-server/bin/lua-language-server" ]; then
    echo "fetching lua-language-server $LUA_LS_VERSION"
    mkdir -p "$tools/lua-language-server"
    fetch "https://github.com/LuaLS/lua-language-server/releases/download/$LUA_LS_VERSION/lua-language-server-$LUA_LS_VERSION-linux-$luals_arch.tar.gz" "$tools/luals.tar.gz"
    tar -xzf "$tools/luals.tar.gz" -C "$tools/lua-language-server"
    rm "$tools/luals.tar.gz"
fi

echo "tools ready in $tools"
