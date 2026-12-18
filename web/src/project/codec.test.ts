import { createRequire } from 'node:module';
import { describe, expect, it } from 'vitest';
import { fromBase64Url, toBase64Url } from './base64url';
import { nativeBrotli, wasmBrotli, type BrotliWasmModule } from './brotli';
import { decodePayload, decodeProjectFile, encodePayload, encodeProjectFile } from './codec';
import { decodeProject, encodeProject } from './flatbuffer';
import { ProjectError, type SharedProject } from './types';
import { Builder } from 'flatbuffers';
import { Project } from '../proto/pipeline';

const png = Uint8Array.from([
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52, 0x00, 0xff, 0x80,
]);

function sample(): SharedProject {
  return {
    latex: '\\section{Wärme} $\\int_0^1 x\\,dx$ — 日本語 🧮',
    lua: '-- ünïcode\nreturn pipeline.fs.read("data/points.csv")',
    files: [
      { path: 'images/dot.png', data: png },
      { path: 'data/points.csv', data: new TextEncoder().encode('x,y\n1,2\n') },
      { path: 'empty.txt', data: new Uint8Array() },
    ],
    annotations: {
      strokes: [
        { color: '#ff0000', width: 4, points: [0.25, 0.5, 0.375, 0.5, NaN, NaN, 0.75, 0.125] },
        { color: 'rgb(0 0 255)', width: 2, points: [] },
      ],
      labels: [{ u: 0.5, v: 0.25, text: 'Peak $x^2$ ✓', color: '#00ff00' }],
    },
    time: 2.75,
    camera: { focus: [0.5, -1, 2], yaw: 0.75, pitch: 0.25, radius: 6 },
    params: { R: 1.65, formulas: false, color: 'orange' },
  };
}

function expectSame(actual: SharedProject, expected: SharedProject) {
  expect(actual.latex).toBe(expected.latex);
  expect(actual.lua).toBe(expected.lua);
  expect(actual.time).toBe(expected.time);
  expect(actual.camera).toEqual(expected.camera);
  expect(actual.params).toEqual(expected.params);
  expect(actual.files.map((file) => file.path)).toEqual(expected.files.map((file) => file.path));
  actual.files.forEach((file, i) => expect(Array.from(file.data)).toEqual(Array.from(expected.files[i]!.data)));
  expect(actual.annotations.labels).toEqual(expected.annotations.labels);
  actual.annotations.strokes.forEach((stroke, i) => {
    const want = expected.annotations.strokes[i]!;
    expect(stroke.color).toBe(want.color);
    expect(stroke.width).toBe(want.width);
    // Points are float32 and NaN pairs lift the pen; toEqual treats NaN as equal to NaN.
    expect(stroke.points).toEqual(want.points.map((p) => Math.fround(p)));
  });
  expect(actual.annotations.strokes).toHaveLength(expected.annotations.strokes.length);
}

const library = wasmBrotli(createRequire(import.meta.url)('brotli-wasm') as BrotliWasmModule);

describe('project buffer', () => {
  it('round-trips every field', () => {
    expectSame(decodeProject(encodeProject(sample())), sample());
  });

  it('keeps a missing camera missing', () => {
    const project = { ...sample(), camera: null };
    expect(decodeProject(encodeProject(project)).camera).toBeNull();
  });

  it('reads projects from before scene parameters with none set', () => {
    const builder = new Builder();
    Project.startProject(builder);
    Project.addTime(builder, 1);
    builder.finish(Project.endProject(builder));
    expect(decodeProject(builder.asUint8Array()).params).toEqual({});
  });

  it('rejects newer versions', () => {
    const builder = new Builder();
    Project.startProject(builder);
    Project.addVersion(builder, 2);
    builder.finish(Project.endProject(builder));
    expect(() => decodeProject(builder.asUint8Array())).toThrow(/newer version/);
  });

  it('rejects garbage', () => {
    expect(() => decodeProject(Uint8Array.from([1, 2, 3]))).toThrow(ProjectError);
    expect(() => decodeProject(new Uint8Array(64).fill(0xff))).toThrow(ProjectError);
  });
});

describe('base64url', () => {
  it('is unpadded and url-safe', () => {
    const bytes = Uint8Array.from({ length: 256 }, (_, i) => i);
    const text = toBase64Url(bytes);
    expect(text).toMatch(/^[A-Za-z0-9_-]+$/);
    expect(Array.from(fromBase64Url(text))).toEqual(Array.from(bytes));
  });
});

describe('share payload', () => {
  const codecs = { library, ...(nativeBrotli() ? { native: nativeBrotli()! } : {}) };
  for (const [name, codec] of Object.entries(codecs)) {
    it(`round-trips through ${name} Brotli`, async () => {
      const encoded = await encodePayload(sample(), codec);
      expect(encoded.payload).toMatch(/^[A-Za-z0-9_-]+$/);
      expect(encoded.compressedSize).toBeLessThan(encoded.rawSize);
      expectSame(await decodePayload(encoded.payload, codec), sample());
    });
  }

  it('reads payloads from either codec', async () => {
    const native = nativeBrotli();
    if (!native) return;
    const encoded = await encodePayload(sample(), library);
    expectSame(await decodePayload(encoded.payload, native), sample());
  });

  it('explains malformed payloads', async () => {
    await expect(decodePayload('not base64!', library)).rejects.toThrow(/malformed/);
    await expect(decodePayload('', library)).rejects.toThrow(/no project/);
    await expect(decodePayload('AAAAAAAAAAAA', library)).rejects.toThrow(ProjectError);
    const encoded = await encodePayload(sample(), library);
    await expect(decodePayload(encoded.payload.slice(0, -12), library)).rejects.toThrow(ProjectError);
  });
});

describe('project file', () => {
  it('round-trips and holds the same bytes as a share payload', async () => {
    const bytes = await encodeProjectFile(sample(), library);
    expectSame(await decodeProjectFile(bytes, library), sample());
    expectSame(await decodePayload(toBase64Url(bytes), library), sample());
  });

  it('explains files that are not projects', async () => {
    await expect(decodeProjectFile(new Uint8Array(), library)).rejects.toThrow(/empty/);
    await expect(decodeProjectFile(new TextEncoder().encode('hello'), library)).rejects.toThrow(ProjectError);
  });
});
