// Uint8Array.prototype.toBase64 / Uint8Array.fromBase64 (TC39 stage 4), with
// a btoa/atob fallback for browsers that lack them.
interface Base64Options {
  alphabet?: 'base64' | 'base64url';
  omitPadding?: boolean;
  lastChunkHandling?: 'loose' | 'strict' | 'stop-before-partial';
}

const native = Uint8Array as unknown as {
  fromBase64?: (text: string, options?: Base64Options) => Uint8Array;
  prototype: { toBase64?: (options?: Base64Options) => string };
};

/** `bytes` as unpadded base64url. */
export function toBase64Url(bytes: Uint8Array): string {
  if (native.prototype.toBase64) {
    return native.prototype.toBase64.call(bytes, { alphabet: 'base64url', omitPadding: true });
  }
  let binary = '';
  for (let i = 0; i < bytes.length; i += 0x8000) {
    binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

/** Decodes base64url, padded or not. Throws a `SyntaxError` on other characters. */
export function fromBase64Url(text: string): Uint8Array {
  if (!/^[A-Za-z0-9_-]*={0,2}$/.test(text)) throw new SyntaxError('Not base64url.');
  if (native.fromBase64) return native.fromBase64(text, { alphabet: 'base64url', lastChunkHandling: 'loose' });
  const binary = atob(text.replace(/-/g, '+').replace(/_/g, '/').replace(/=+$/, ''));
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}
