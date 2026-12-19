// Fetches the Piper voice into public/voices/ so the site serves it itself:
// the model in parts under the static asset size limit (25 MiB on Cloudflare),
// a manifest listing them, and the voice's config. Runs before `vite` and
// `vite build`; does nothing when the files are already there.
//
// The voice is rhasspy/piper-voices en_US libritts_r medium, CC BY 4.0.
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const base = 'https://huggingface.co/rhasspy/piper-voices/resolve/c6f97394e50f7b497d4c739188a49a0f1b532767/en/en_US/libritts_r/medium/';
const name = 'en_US-libritts_r-medium';
const model = { file: `${name}.onnx`, sha256: '10bb85e071d616fcf4071f369f1799d0491492ab3c5d552ec19fb548fac13195' };
const config = { file: `${name}.onnx.json`, sha256: 'b471dc60d2d8335e819c393d196d6fbf792817f40051257b269878505bc9afb3' };
const partSize = 20 * 1024 * 1024;

const out = join(dirname(fileURLToPath(import.meta.url)), '..', 'public', 'voices', name);
const manifestPath = join(out, 'manifest.json');

const sha256 = (data) => createHash('sha256').update(data).digest('hex');

async function download({ file, sha256: expected }) {
  const response = await fetch(base + file);
  if (!response.ok) throw new Error(`${file}: HTTP ${response.status}`);
  const data = Buffer.from(await response.arrayBuffer());
  if (sha256(data) !== expected) throw new Error(`${file}: checksum mismatch`);
  return data;
}

if (existsSync(manifestPath) && JSON.parse(readFileSync(manifestPath, 'utf8')).sha256 === model.sha256) process.exit(0);

console.log(`voice: downloading ${name} (78 MB)`);
const [modelData, configData] = await Promise.all([download(model), download(config)]);
mkdirSync(out, { recursive: true });
const parts = [];
for (let offset = 0, i = 0; offset < modelData.length; offset += partSize, i++) {
  const part = `model.${i}.bin`;
  writeFileSync(join(out, part), modelData.subarray(offset, offset + partSize));
  parts.push(part);
}
writeFileSync(join(out, 'config.json'), configData);
writeFileSync(manifestPath, JSON.stringify({ sha256: model.sha256, size: modelData.length, parts }, null, 2) + '\n');
console.log(`voice: ${parts.length} parts in ${out}`);
