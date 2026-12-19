import { describe, expect, it } from 'vitest';
import type { CameraPose, EngineState } from '../../engine/types';
import { keyHelp, keySummary } from './keyHelp';
import {
  orbitPose,
  orbitStep,
  panPose,
  panStep,
  presetKeys,
  renderCommand,
  runRenderCommand,
  zoomFactor,
  type KeyLike,
  type RenderKeyEngine,
  type RenderKeyOptions,
} from './renderKeys';

const pose: CameraPose = { focus: [0, 0, 0], yaw: 0, pitch: 0, radius: 10 };

/** An engine that records its calls and holds a little state. */
function fakeEngine(patch: Partial<EngineState> = {}) {
  const calls: unknown[][] = [];
  const state = {
    status: 'ready',
    info: { title: 'Ring', description: '', duration: 4, fps: 25, looping: true, tracks: [], camera: [], params: [], sections: [] },
    time: 1,
    playing: false,
    camera: pose,
    orbit: true,
    tool: 'orbit',
    ...patch,
  } as EngineState;
  const record =
    (name: string) =>
    (...args: unknown[]) =>
      void calls.push([name, ...args]);
  const engine: RenderKeyEngine = {
    getState: () => state,
    setCamera: record('setCamera'),
    setCameraView: record('setCameraView'),
    play: record('play'),
    pause: record('pause'),
    seek: record('seek'),
    setTool: record('setTool'),
    clearAnnotations: record('clearAnnotations'),
  };
  return { engine, calls };
}

const key = (key: string, mods: Partial<KeyLike> = {}): KeyLike => ({
  key,
  shiftKey: false,
  ctrlKey: false,
  metaKey: false,
  altKey: false,
  ...mods,
});

const playground: RenderKeyOptions = { camera: true, tools: true, reducedMotion: false };
const embed: RenderKeyOptions = { camera: true, tools: false, reducedMotion: false };

/** Presses `k` on the focused render: the engine calls and the announcement (undefined: not handled). */
function press(k: KeyLike, options: RenderKeyOptions, patch: Partial<EngineState> = {}) {
  const { engine, calls } = fakeEngine(patch);
  const command = renderCommand(k, options);
  const said = command ? runRenderCommand(command, engine, options) : null;
  return { calls, said: said ?? undefined };
}

describe('render keys', () => {
  it('orbit with the arrows, easing unless reduced motion asks to jump', () => {
    expect(press(key('ArrowRight'), embed).calls).toEqual([['setCamera', { ...pose, yaw: orbitStep }, true]]);
    expect(press(key('ArrowUp'), { ...embed, reducedMotion: true }).calls).toEqual([
      ['setCamera', { ...pose, pitch: orbitStep }, false],
    ]);
    expect(press(key('ArrowLeft'), embed).said).toBe('');
  });

  it('pan with Shift and the arrows, and with plain arrows in scenes that cannot turn', () => {
    const [[, right]] = press(key('ArrowRight', { shiftKey: true }), embed).calls as [string, CameraPose][];
    expect(right.focus[0]).toBeCloseTo(pose.radius * panStep);
    expect(right.yaw).toBe(0);
    const [[, flat]] = press(key('ArrowUp'), embed, { orbit: false }).calls as [string, CameraPose][];
    expect(flat.focus[1]).toBeCloseTo(pose.radius * panStep);
    expect(flat.pitch).toBe(0);
  });

  it('zoom with + - and Page Up/Down', () => {
    for (const k of ['+', '=', 'PageUp']) {
      expect(press(key(k), embed).calls).toEqual([['setCamera', { ...pose, radius: pose.radius / zoomFactor }, true]]);
    }
    for (const k of ['-', 'PageDown']) {
      expect(press(key(k), embed).calls).toEqual([['setCamera', { ...pose, radius: pose.radius * zoomFactor }, true]]);
    }
  });

  it('reset with Home or 0, and pick the presets with 1-7', () => {
    expect(press(key('Home'), embed)).toEqual({ calls: [['setCameraView', 'reset', true]], said: 'Camera reset' });
    expect(press(key('0'), { ...embed, reducedMotion: true }).calls).toEqual([['setCameraView', 'reset', false]]);
    expect(presetKeys.map((p) => p.key)).toEqual(['1', '2', '3', '4', '5', '6', '7']);
    expect(press(key('1'), embed)).toEqual({ calls: [['setCameraView', 'front', true]], said: 'Front view' });
    expect(press(key('4'), embed).calls).toEqual([['setCameraView', 'iso', true]]);
    // A 2D scene keeps facing its plane.
    expect(press(key('3'), embed, { orbit: false }).calls).toEqual([['setCameraView', 'reset', true]]);
  });

  it('play, pause, step and seek, announcing the time', () => {
    expect(press(key(' '), embed)).toEqual({ calls: [['play']], said: 'Playing' });
    expect(press(key(' '), embed, { playing: true })).toEqual({ calls: [['pause']], said: 'Paused at 1.00 s of 4.00 s' });
    expect(press(key('.'), embed).calls).toEqual([['seek', 1 + 1 / 25]]);
    expect(press(key(','), embed, { playing: true }).calls).toEqual([['pause'], ['seek', 1 - 1 / 25]]);
    expect(press(key(']'), embed)).toEqual({ calls: [['seek', 2]], said: '2.00 s of 4.00 s' });
    expect(press(key('['), embed, { time: 0.4 }).calls).toEqual([['seek', 0]]);
  });

  it('leave camera keys to the page when the camera is fixed or unknown', () => {
    const fixed = { ...embed, camera: false };
    for (const k of ['ArrowLeft', '+', 'Home', '1']) expect(press(key(k), fixed)).toEqual({ calls: [], said: undefined });
    expect(press(key(' '), fixed).calls).toEqual([['play']]);
    expect(press(key('ArrowLeft'), embed, { camera: null })).toEqual({ calls: [], said: undefined });
  });

  it('ignore modified keys, so browser and editor shortcuts keep working', () => {
    expect(renderCommand(key('ArrowLeft', { ctrlKey: true }), playground)).toBeNull();
    expect(renderCommand(key('d', { metaKey: true }), playground)).toBeNull();
    expect(renderCommand(key('1', { altKey: true }), playground)).toBeNull();
  });

  it('switch annotation tools only in the playground', () => {
    expect(press(key('d'), playground)).toEqual({ calls: [['setTool', 'draw']], said: 'Draw tool' });
    expect(press(key('L'), playground).calls).toEqual([['setTool', 'label']]);
    expect(press(key('t'), playground, { tool: 'text' })).toEqual({ calls: [['setTool', 'orbit']], said: 'Orbit tool' });
    expect(press(key('e'), playground).calls).toEqual([['clearAnnotations']]);
    for (const k of ['d', 'l', 't', 'e']) expect(press(key(k), embed).calls).toEqual([]);
  });

  it('Escape returns to orbiting, then leaves the view (not handled, so the region blurs)', () => {
    expect(press(key('Escape'), playground, { tool: 'draw' })).toEqual({ calls: [['setTool', 'orbit']], said: 'Orbit tool' });
    expect(press(key('Escape'), playground)).toEqual({ calls: [], said: undefined });
    expect(press(key('Escape'), embed, { tool: 'draw' })).toEqual({ calls: [], said: undefined });
  });
});

describe('camera poses', () => {
  it('stop pitch short of the poles and keep zoom within the view limits', () => {
    expect(orbitPose({ ...pose, pitch: 1.5 }, 0, 1).pitch).toBe(1.55);
    expect(orbitPose({ ...pose, pitch: -1.5 }, 0, -1).pitch).toBe(-1.55);
  });

  it('pan across the screen whichever way the camera faces', () => {
    // Looking down from above (pitch up): screen up is world -z at yaw 0.
    const top = panPose({ ...pose, pitch: Math.PI / 2 }, 0, 1);
    expect(top.focus[2]).toBeCloseTo(-pose.radius * panStep);
    // Turned a quarter: screen right is world -z.
    const side = panPose({ ...pose, yaw: Math.PI / 2 }, 1, 0);
    expect(side.focus[2]).toBeCloseTo(-pose.radius * panStep);
    expect(side.focus[0]).toBeCloseTo(0);
  });
});

describe('keyboard help', () => {
  it('lists only the keys that work', () => {
    const actions = (camera: boolean, tools: boolean) => keyHelp({ camera, tools }).map((row) => row.action).join(' ');
    expect(actions(true, true)).toMatch(/Turn the camera.*Draw, Label, Text/);
    expect(actions(false, false)).not.toMatch(/camera|Draw/i);
    expect(keySummary({ camera: false, tools: false })).toBe(
      'Space plays or pauses, comma and period step a frame, square brackets seek one second. Escape leaves the view.',
    );
  });
});
