// Keyboard control of the focused render: what each key does, as engine
// calls, apart from the DOM so it can be tested with a fake engine.
import type { CameraPose, CameraView, Engine, Tool } from '../../engine/types';
import { formatSeconds } from '../../shell/format';

/** The engine calls the render's keys make. */
export type RenderKeyEngine = Pick<
  Engine,
  'getState' | 'setCamera' | 'setCameraView' | 'play' | 'pause' | 'seek' | 'setTool' | 'clearAnnotations'
>;

/** What the focused render allows, besides playback. */
export interface RenderKeyOptions {
  /** Camera keys work (embeds made with orbiting off ignore them). */
  camera: boolean;
  /** The annotation tool keys work (the playground). */
  tools: boolean;
  /** Camera moves jump instead of easing (`prefers-reduced-motion`). */
  reducedMotion: boolean;
}

/** One key's meaning. */
export type RenderCommand =
  | { kind: 'orbit'; yaw: number; pitch: number }
  | { kind: 'pan'; right: number; up: number }
  | { kind: 'zoom'; steps: number }
  | { kind: 'view'; view: CameraView }
  | { kind: 'toggle-play' }
  | { kind: 'step'; frames: number }
  | { kind: 'seek-by'; seconds: number }
  | { kind: 'tool'; tool: Exclude<Tool, 'orbit'> }
  | { kind: 'erase' }
  | { kind: 'escape' };

/** The key fields a command depends on. */
export type KeyLike = Pick<KeyboardEvent, 'key' | 'shiftKey' | 'ctrlKey' | 'metaKey' | 'altKey'>;

/** Radians an arrow key turns the camera. */
export const orbitStep = Math.PI / 12;
/** Share of the camera distance an arrow key pans. */
export const panStep = 0.1;
/** Factor a zoom key divides (in) or multiplies (out) the camera distance by. */
export const zoomFactor = 1.25;
/** The orbit camera's limits (crates/view/src/camera.rs, bevy_panorbit_camera zoom limits). */
const maxPitch = 1.55;
const minRadius = 0.2;
const maxRadius = 200;

/** Number keys 1-7: the camera presets, the Camera menu's first. */
export const presetKeys: readonly { key: string; view: CameraView; label: string }[] = [
  { key: '1', view: 'front', label: 'Front' },
  { key: '2', view: 'right', label: 'Side' },
  { key: '3', view: 'top', label: 'Top' },
  { key: '4', view: 'iso', label: 'Isometric' },
  { key: '5', view: 'back', label: 'Back' },
  { key: '6', view: 'left', label: 'Left' },
  { key: '7', view: 'bottom', label: 'Bottom' },
];

const toolKeys: Record<string, Exclude<Tool, 'orbit'>> = { d: 'draw', l: 'label', t: 'text' };
const toolNames: Record<Tool, string> = { orbit: 'Orbit', draw: 'Draw', label: 'Label', text: 'Text' };
const viewNames: Partial<Record<CameraView, string>> = Object.fromEntries(presetKeys.map(({ view, label }) => [view, label]));

/** What `event` means on the focused render, or null when the key is not one of its own. */
export function renderCommand(event: KeyLike, options: Pick<RenderKeyOptions, 'camera' | 'tools'>): RenderCommand | null {
  if (event.ctrlKey || event.metaKey || event.altKey) return null;
  const { key, shiftKey: shift } = event;
  const camera = (command: RenderCommand) => (options.camera ? command : null);
  switch (key) {
    case 'ArrowLeft':
      return camera(shift ? { kind: 'pan', right: -1, up: 0 } : { kind: 'orbit', yaw: -1, pitch: 0 });
    case 'ArrowRight':
      return camera(shift ? { kind: 'pan', right: 1, up: 0 } : { kind: 'orbit', yaw: 1, pitch: 0 });
    case 'ArrowUp':
      return camera(shift ? { kind: 'pan', right: 0, up: 1 } : { kind: 'orbit', yaw: 0, pitch: 1 });
    case 'ArrowDown':
      return camera(shift ? { kind: 'pan', right: 0, up: -1 } : { kind: 'orbit', yaw: 0, pitch: -1 });
    case '+':
    case '=':
    case 'PageUp':
      return camera({ kind: 'zoom', steps: 1 });
    case '-':
    case '_':
    case 'PageDown':
      return camera({ kind: 'zoom', steps: -1 });
    case 'Home':
    case '0':
      return camera({ kind: 'view', view: 'reset' });
    case ' ':
      return { kind: 'toggle-play' };
    case ',':
      return { kind: 'step', frames: -1 };
    case '.':
      return { kind: 'step', frames: 1 };
    case '[':
      return { kind: 'seek-by', seconds: -1 };
    case ']':
      return { kind: 'seek-by', seconds: 1 };
    case 'Escape':
      return { kind: 'escape' };
  }
  const preset = presetKeys.find((entry) => entry.key === key);
  if (preset) return camera({ kind: 'view', view: preset.view });
  if (!options.tools || shift) return null;
  const lower = key.toLowerCase();
  if (lower === 'e') return { kind: 'erase' };
  const tool = toolKeys[lower];
  return tool ? { kind: 'tool', tool } : null;
}

const clamp = (value: number, min: number, max: number) => Math.min(Math.max(value, min), max);

/** `pose` turned by `yaw` and `pitch` arrow steps; pitch stops short of straight up or down. */
export function orbitPose(pose: CameraPose, yaw: number, pitch: number): CameraPose {
  return { ...pose, yaw: pose.yaw + yaw * orbitStep, pitch: clamp(pose.pitch + pitch * orbitStep, -maxPitch, maxPitch) };
}

/** `pose` with its focus moved `right` and `up` pan steps across the screen. */
export function panPose(pose: CameraPose, right: number, up: number): CameraPose {
  const { yaw, pitch, radius } = pose;
  // The camera's axes: rotation = Ry(yaw) * Rx(-pitch), as in crates/view/src/camera.rs.
  const rightAxis = [Math.cos(yaw), 0, -Math.sin(yaw)];
  const upAxis = [-Math.sin(pitch) * Math.sin(yaw), Math.cos(pitch), -Math.sin(pitch) * Math.cos(yaw)];
  const step = radius * panStep;
  const focus = pose.focus.map((value, i) => value + (rightAxis[i] * right + upAxis[i] * up) * step) as CameraPose['focus'];
  return { ...pose, focus };
}

/** `pose` moved `steps` zoom steps closer (negative: further). */
export function zoomPose(pose: CameraPose, steps: number): CameraPose {
  return { ...pose, radius: clamp(pose.radius / zoomFactor ** steps, minRadius, maxRadius) };
}

/** "1.20 s of 4.00 s", for announcing the playhead. */
const timeText = (time: number, duration: number) => `${formatSeconds(time)} of ${formatSeconds(duration)}`;

/**
 * Carries out `command` on `engine`. Returns what to announce to screen
 * readers ('' for nothing), or null when it did nothing, so the key can
 * reach the page instead.
 */
export function runRenderCommand(command: RenderCommand, engine: RenderKeyEngine, options: RenderKeyOptions): string | null {
  const state = engine.getState();
  const smooth = !options.reducedMotion;
  const moveTo = (pose: CameraPose) => {
    engine.setCamera(pose, smooth);
    return '';
  };
  switch (command.kind) {
    case 'orbit':
      if (!state.camera) return null;
      // A scene that cannot turn (`t.view.orbit = false`, 2D) pans instead.
      return moveTo(
        state.orbit ? orbitPose(state.camera, command.yaw, command.pitch) : panPose(state.camera, command.yaw, command.pitch),
      );
    case 'pan':
      return state.camera ? moveTo(panPose(state.camera, command.right, command.up)) : null;
    case 'zoom':
      return state.camera ? moveTo(zoomPose(state.camera, command.steps)) : null;
    case 'view':
      if (state.status !== 'ready') return null;
      engine.setCameraView(state.orbit || command.view === 'reset' ? command.view : 'reset', smooth);
      return command.view === 'reset' ? 'Camera reset' : `${viewNames[command.view] ?? command.view} view`;
    case 'toggle-play': {
      if (!state.info) return null;
      if (state.playing) {
        engine.pause();
        return `Paused at ${timeText(state.time, state.info.duration)}`;
      }
      engine.play();
      return 'Playing';
    }
    case 'step':
    case 'seek-by': {
      const info = state.info;
      if (!info) return null;
      const delta = command.kind === 'step' ? command.frames / (info.fps > 0 ? info.fps : 30) : command.seconds;
      const time = clamp(state.time + delta, 0, info.duration);
      if (state.playing) engine.pause();
      engine.seek(time);
      return timeText(time, info.duration);
    }
    case 'tool': {
      const tool = state.tool === command.tool ? 'orbit' : command.tool;
      engine.setTool(tool);
      return `${toolNames[tool]} tool`;
    }
    case 'erase':
      engine.clearAnnotations();
      return 'Annotations erased';
    case 'escape':
      if (!options.tools || state.tool === 'orbit') return null;
      engine.setTool('orbit');
      return 'Orbit tool';
  }
}
