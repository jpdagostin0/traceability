{
  description = "Traceability: a LaTeX and Lua playground with a Bevy WebGPU viewport";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rust-overlay, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ rust-overlay.overlays.default ];
      };

      rust = pkgs.rust-bin.stable.latest.default.override {
        targets = [ "wasm32-unknown-unknown" ];
      };

      # Upstream release binaries, at the exact versions the generated code and
      # the justfile expect. autoPatchelf fixes the dynamically linked ones.
      prebuilt =
        {
          pname,
          version,
          url,
          hash,
          install,
        }:
        pkgs.stdenv.mkDerivation {
          inherit pname version;
          src = pkgs.fetchurl { inherit url hash; };
          nativeBuildInputs = [
            pkgs.autoPatchelfHook
            pkgs.unzip
          ];
          buildInputs = [
            pkgs.stdenv.cc.cc.lib
            pkgs.zlib
            pkgs.ncurses
          ];
          sourceRoot = ".";
          dontConfigure = true;
          dontBuild = true;
          installPhase = install;
        };

      wasm-bindgen = prebuilt {
        pname = "wasm-bindgen-cli";
        version = "0.2.130";
        url = "https://github.com/wasm-bindgen/wasm-bindgen/releases/download/0.2.130/wasm-bindgen-0.2.130-x86_64-unknown-linux-musl.tar.gz";
        hash = "sha256-lofzu1Ubn2bzftMqQNeROgD3li22UwVOVoV7wwbDIn8=";
        install = "install -Dm755 -t $out/bin wasm-bindgen-*/wasm-bindgen";
      };

      flatc = prebuilt {
        pname = "flatc";
        version = "26.12.11";
        url = "https://github.com/google/flatbuffers/releases/download/v26.12.11/Linux.flatc.binary.clang%2B%2B-18.zip";
        hash = "sha256-FKmKjCuJeeme274IeOPNUKC+wFu6af/bcTGWEtZpBgo=";
        install = "install -Dm755 -t $out/bin flatc";
      };

      # Lua is C: the script stage compiles it with the WASI SDK's clang.
      wasi-sdk = prebuilt {
        pname = "wasi-sdk";
        version = "34.0";
        url = "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-34/wasi-sdk-34.0-x86_64-linux.tar.gz";
        hash = "sha256-t2HjoHIduunAmgBZ5f2yv5F9G0qKe0MPs7Wq+wmEssQ=";
        install = "cp -r wasi-sdk-34.0-x86_64-linux $out";
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          rust
          wasm-bindgen
          flatc
          pkgs.just
          pkgs.nodejs_24
          pkgs.lua-language-server
        ];
        WASI_SDK_PATH = wasi-sdk;
        FLATC = "${flatc}/bin/flatc";
      };
    };
}
