// Renders off-screen stills on a software WebGPU adapter (SwiftShader) in
// headless Chromium and fails unless they come back with a picture in them.
// Needs a running dev server: node scripts/check-stills.mjs [--url <dev
// server>] [--out <still.png>]. `CHROMIUM` overrides the browser binary.
import { writeFile } from 'node:fs/promises';
import { parseArgs } from 'node:util';
import { chromium } from 'playwright-core';

const { values } = parseArgs({
  options: {
    url: { type: 'string', default: 'http://127.0.0.1:5173/' },
    out: { type: 'string' },
  },
});

// Without these flags headless Chromium has no WebGPU adapter at all.
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM || chromium.executablePath(),
  headless: true,
  args: ['--enable-unsafe-webgpu', '--enable-unsafe-swiftshader', '--use-webgpu-adapter=swiftshader'],
});

let failed = false;
try {
  const page = await browser.newPage({ viewport: { width: 1200, height: 800 } });
  const errors = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto(values.url, { waitUntil: 'domcontentloaded', timeout: 60000 });
  await page.waitForFunction(
    () => {
      const state = window.traceability?.engine.getState();
      return state?.status === 'ready' && state.frame !== null && state.camera !== null;
    },
    null,
    { timeout: 120000 },
  );
  const adapter = await page.evaluate(() => window.traceability.engine.getState().adapter);
  console.log(`adapter: ${adapter}`);

  // Two sizes in a row: a still must not pick up the one before it.
  for (const [width, height] of [
    [640, 480],
    [320, 200],
  ]) {
    const still = await page.evaluate(
      async ({ width, height }) => {
        const engine = window.traceability.engine;
        const spec = engine.captureView();
        const started = performance.now();
        try {
          const blob = await engine.renderStill(spec, { width, height });
          const bitmap = await createImageBitmap(blob);
          const canvas = new OffscreenCanvas(bitmap.width, bitmap.height);
          const context = canvas.getContext('2d', { willReadFrequently: true });
          context.drawImage(bitmap, 0, 0);
          const pixels = context.getImageData(0, 0, bitmap.width, bitmap.height).data;
          // Pixels that differ from the top-left corner (the background).
          let drawn = 0;
          for (let i = 0; i < pixels.length; i += 4) {
            const same = [0, 1, 2].every((c) => Math.abs(pixels[i + c] - pixels[c]) <= 2);
            if (!same) drawn++;
          }
          const bytes = new Uint8Array(await blob.arrayBuffer());
          return {
            ms: Math.round(performance.now() - started),
            width: bitmap.width,
            height: bitmap.height,
            drawn: drawn / (pixels.length / 4),
            png: Array.from(bytes),
          };
        } catch (error) {
          return { error: String(error), ms: Math.round(performance.now() - started) };
        }
      },
      { width, height },
    );
    if (still.error) {
      console.error(`${width}x${height}: ${still.error} after ${still.ms} ms`);
      failed = true;
      continue;
    }
    const share = (still.drawn * 100).toFixed(1);
    const ok = still.width === width && still.height === height && still.drawn > 0.01;
    console.log(`${width}x${height}: ${still.width}x${still.height} in ${still.ms} ms, ${share}% drawn ${ok ? 'ok' : 'FAILED'}`);
    failed ||= !ok;
    if (values.out && width === 640) await writeFile(values.out, Uint8Array.from(still.png));
  }
  for (const error of errors) console.error(`page error: ${error}`);
  failed ||= errors.length > 0;
} finally {
  await browser.close();
}
process.exit(failed ? 1 : 0);
