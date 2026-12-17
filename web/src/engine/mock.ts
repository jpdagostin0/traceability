// A stand-in engine with no wasm behind it: a clock and a made-up volume curve.
import type { Engine, EngineState, ObjExport, Pen, StillOptions, Tool, ViewSpec } from './types';

const duration = 8;
const volumeAt = (time: number) => 2 + Math.sin((time / duration) * Math.PI * 2);

export function createMockEngine(): Engine {
  const samples = 128;
  const times = Float64Array.from({ length: samples }, (_, i) => (i / (samples - 1)) * duration);
  let state: EngineState = {
    status: 'ready',
    statusMessage: null,
    adapter: 'mock',
    info: {
      title: 'Mock scene',
      duration,
      fps: 30,
      looping: true,
      tracks: [
        {
          name: 'volume',
          unit: 'u³',
          keyframes: [
            { time: 0, value: 2, easing: 'smooth' },
            { time: 4, value: 3, easing: 'smooth' },
            { time: 8, value: 2, easing: 'smooth' },
          ],
        },
      ],
    },
    time: 0,
    playing: false,
    frame: null,
    samples: { times, volumes: times.map(volumeAt), areas: times.map((t) => 6 * volumeAt(t)) },
    problem: null,
    logs: [],
    tool: 'orbit',
    pen: { color: '#f92672', width: 6 },
    camera: { focus: [0, 0, 0], yaw: 0.6, pitch: 0.45, radius: 6 },
    sceneRevision: 1,
  };
  const listeners = new Set<() => void>();
  let raf = 0;
  let last = 0;

  const set = (patch: Partial<EngineState>) => {
    state = { ...state, ...patch };
    listeners.forEach((listener) => listener());
  };

  const show = (time: number) => {
    const volume = volumeAt(time);
    set({
      time,
      frame: { time, volume, area: 6 * volume, vertices: 0, triangles: 0, values: { volume } },
    });
  };

  const tick = (now: number) => {
    const next = state.time + (now - last) / 1000;
    last = now;
    show(next > duration ? next % duration : next);
    raf = requestAnimationFrame(tick);
  };

  show(0);

  return {
    getState: () => state,
    subscribe(listener) {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
    mount(host) {
      const note = document.createElement('div');
      note.textContent = 'mock engine';
      host.append(note);
      return () => note.remove();
    },
    setSource(lua) {
      const broken = lua.includes('error(');
      set({ problem: broken ? { message: 'mock: script raised an error', line: 1 } : null });
    },
    seek: (time) => show(Math.min(Math.max(time, 0), duration)),
    play() {
      if (state.playing) return;
      last = performance.now();
      raf = requestAnimationFrame(tick);
      set({ playing: true });
    },
    pause() {
      cancelAnimationFrame(raf);
      set({ playing: false });
    },
    setTool: (tool: Tool) => set({ tool }),
    setPen: (pen: Partial<Pen>) => set({ pen: { ...state.pen, ...pen } }),
    clearAnnotations() {},
    resetCamera() {},
    setCameraView() {},
    setAnnotationSink() {},
    setDark() {},
    exportObj: async (): Promise<ObjExport> => ({ name: 'mock.obj', data: '# mock\n' }),
    captureView: () => (state.camera ? { time: state.time, camera: state.camera } : null),
    showView(spec: ViewSpec) {
      cancelAnimationFrame(raf);
      set({ playing: false, camera: spec.camera });
      show(Math.min(Math.max(spec.time, 0), duration));
    },
    setFiles() {},
    getAnnotations: () => ({ strokes: [], labels: [] }),
    setAnnotations() {},
    subscribeAnnotations: () => () => {},
    exportPng(options) {
      return this.renderStill({ time: state.time, camera: state.camera! }, options);
    },
    async renderStill(spec, options) {
      return placeholder(spec, options).convertToBlob({ type: 'image/png' });
    },
    async renderStillPixels(spec, options) {
      return placeholder(spec, options)
        .getContext('2d')!
        .getImageData(0, 0, options.width, options.height);
    },
  };
}

/** A placeholder still: the time printed on a gradient. */
function placeholder(spec: ViewSpec, { width, height }: StillOptions): OffscreenCanvas {
  const canvas = new OffscreenCanvas(width, height);
  const ctx = canvas.getContext('2d', { willReadFrequently: true })!;
  const gradient = ctx.createLinearGradient(0, 0, width, height);
  gradient.addColorStop(0, '#272822');
  gradient.addColorStop(1, '#3e3d32');
  ctx.fillStyle = gradient;
  ctx.fillRect(0, 0, width, height);
  ctx.fillStyle = '#a6e22e';
  ctx.font = `${Math.round(height / 8)}px monospace`;
  ctx.fillText(`t = ${spec.time.toFixed(2)} s`, width / 10, height / 2);
  return canvas;
}
