/** A Brotli implementation. */
export interface BrotliCodec {
  compress(data: Uint8Array): Promise<Uint8Array>;
  decompress(data: Uint8Array): Promise<Uint8Array>;
}

/** The parts of the `brotli-wasm` module this file uses. */
export interface BrotliWasmModule {
  compress(data: Uint8Array, options?: { quality?: number }): Uint8Array;
  decompress(data: Uint8Array): Uint8Array;
}

const brotliFormat = 'brotli' as CompressionFormat;

async function pipe(data: Uint8Array, stream: CompressionStream | DecompressionStream): Promise<Uint8Array> {
  const output = new Blob([data as Uint8Array<ArrayBuffer>]).stream().pipeThrough(stream);
  return new Uint8Array(await new Response(output).arrayBuffer());
}

/** The browser's own Brotli streams, or null where `CompressionStream` lacks the format. */
export function nativeBrotli(): BrotliCodec | null {
  try {
    new CompressionStream(brotliFormat);
    new DecompressionStream(brotliFormat);
  } catch {
    return null;
  }
  return {
    compress: (data) => pipe(data, new CompressionStream(brotliFormat)),
    decompress: (data) => pipe(data, new DecompressionStream(brotliFormat)),
  };
}

/** Brotli compiled to wasm, at the best compression quality. */
export function wasmBrotli(module: BrotliWasmModule): BrotliCodec {
  return {
    compress: async (data) => module.compress(data, { quality: 11 }),
    decompress: async (data) => module.decompress(data),
  };
}

let codec: Promise<BrotliCodec> | null = null;

/** The native codec when the browser has one, else the wasm library, loaded on first use. */
export function brotli(): Promise<BrotliCodec> {
  codec ??= (async () => {
    const native = nativeBrotli();
    if (native) return native;
    const module = await import('brotli-wasm');
    return wasmBrotli(await module.default);
  })();
  return codec;
}
