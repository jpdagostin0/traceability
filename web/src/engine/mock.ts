// A stand-in engine with no wasm behind it: a clock and a made-up volume curve.
import type { Engine, EngineState, ObjExport, Pen, Tool } from './types';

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
    setDark() {},
    exportObj: async (): Promise<ObjExport> => ({ name: 'mock.obj', data: '# mock\n' }),
  };
}
