import { fromBase64Url, toBase64Url } from './base64url';
import { brotli, type BrotliCodec } from './brotli';
import { decodeProject, encodeProject } from './flatbuffer';
import { ProjectError, type SharedProject } from './types';

/** A share payload and what went into it. */
export interface EncodedProject {
  /** Unpadded base64url, the value of the `s` query parameter. */
  payload: string;
  /** Bytes of the `Project` buffer before compression. */
  rawSize: number;
  /** Bytes after Brotli. */
  compressedSize: number;
}

/** File name extension of exported projects. */
export const projectExtension = '.trace';

/** `project` as a share payload: a `Project` buffer, Brotli-compressed, in unpadded base64url. */
export async function encodePayload(project: SharedProject, codec?: BrotliCodec): Promise<EncodedProject> {
  const raw = encodeProject(project);
  const compressed = await (codec ?? (await brotli())).compress(raw);
  return { payload: toBase64Url(compressed), rawSize: raw.length, compressedSize: compressed.length };
}

/** `project` as a `.trace` file: the share payload's bytes before base64url, a Brotli-compressed `Project` buffer. */
export async function encodeProjectFile(project: SharedProject, codec?: BrotliCodec): Promise<Uint8Array> {
  return (codec ?? (await brotli())).compress(encodeProject(project));
}

/** Reads a `.trace` file. Throws `ProjectError` with a readable message when it cannot. */
export async function decodeProjectFile(bytes: Uint8Array, codec?: BrotliCodec): Promise<SharedProject> {
  if (bytes.length === 0) throw new ProjectError('The file is empty.');
  let raw: Uint8Array;
  try {
    raw = await (codec ?? (await brotli())).decompress(bytes);
  } catch (error) {
    throw new ProjectError('This file is not a Traceability project, or it is damaged.', { cause: error });
  }
  return decodeProject(raw);
}

/** Reads a share payload. Throws `ProjectError` with a readable message when it cannot. */
export async function decodePayload(payload: string, codec?: BrotliCodec): Promise<SharedProject> {
  let compressed: Uint8Array;
  try {
    compressed = fromBase64Url(payload.trim());
  } catch (error) {
    throw new ProjectError('The share link is malformed: it was probably cut off or altered.', { cause: error });
  }
  if (compressed.length === 0) throw new ProjectError('The share link holds no project.');
  let raw: Uint8Array;
  try {
    raw = await (codec ?? (await brotli())).decompress(compressed);
  } catch (error) {
    throw new ProjectError('The share link is damaged: its project could not be decompressed.', { cause: error });
  }
  return decodeProject(raw);
}
