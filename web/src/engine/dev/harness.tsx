// Development page for the viewport: the real engine and Bevy view fed by the
// fake script worker. Open /src/engine/dev/harness.html on the dev server;
// `?raster=html-to-image` forces the fallback rasteriser.
import 'bootstrap/dist/css/bootstrap.min.css';
import { useState } from 'react';
import { createRoot } from 'react-dom/client';
import { setColorMode, useColorMode } from '../../theme/colorMode';
import { Viewport } from '../../viewport/Viewport';
import { createEngine } from '../index';
import { EngineProvider, useEngine, useEngineState } from '../react';

const params = new URLSearchParams(location.search);
const engine = createEngine({
  spawnScript: () => new Worker(new URL('./fake-script.worker.ts', import.meta.url), { type: 'module' }),
  raster: params.get('raster') === 'html-to-image' ? 'html-to-image' : 'auto',
  timeout: 3000,
});
Object.assign(window, { engine });
engine.setSource('-- fake');

function Controls({ onSize }: { onSize: (size: number) => void }) {
  const engine = useEngine();
  const playing = useEngineState((s) => s.playing);
  const time = useEngineState((s) => s.time);
  const frame = useEngineState((s) => s.frame);
  const problem = useEngineState((s) => s.problem);
  const status = useEngineState((s) => s.status);
  const adapter = useEngineState((s) => s.adapter);
  const mode = useColorMode();
  return (
    <div className="d-flex flex-wrap gap-2 align-items-center p-2 small">
      <button className="btn btn-sm btn-secondary" onClick={() => (playing ? engine.pause() : engine.play())}>
        {playing ? 'pause' : 'play'}
      </button>
      <input type="range" min={0} max={8} step={0.01} value={time} onChange={(e) => engine.seek(+e.target.value)} />
      <button id="theme" className="btn btn-sm btn-secondary" onClick={() => setColorMode(mode === 'dark' ? 'light' : 'dark')}>
        {mode}
      </button>
      <button id="small" className="btn btn-sm btn-secondary" onClick={() => onSize(320)}>small</button>
      <button id="large" className="btn btn-sm btn-secondary" onClick={() => onSize(720)}>large</button>
      <span id="readout">
        {status} {adapter} t={time.toFixed(2)} V={frame?.volume.toFixed(3)} tris={frame?.triangles}{' '}
        {problem && `problem: ${problem.message}`}
      </span>
    </div>
  );
}

function Harness() {
  const [size, setSize] = useState(720);
  return (
    <div className="vh-100 d-flex flex-column">
      <Controls onSize={setSize} />
      <div id="panel" style={{ width: size, height: (size * 2) / 3 }} className="border">
        <Viewport />
      </div>
    </div>
  );
}

createRoot(document.getElementById('root')!).render(
  <EngineProvider engine={engine}>
    <Harness />
  </EngineProvider>,
);
