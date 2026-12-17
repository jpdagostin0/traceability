import type * as Ast from '@unified-latex/unified-latex-types';
import { pgfkeysArgToObject } from '@unified-latex/unified-latex-util-pgfkeys';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';
import type { CameraPose, ViewSpec } from '../engine/types';

/** What a `\pview` writes; camera keys it leaves out are filled in when it is shown. */
export interface ViewKeys {
  time?: number;
  yaw?: number;
  pitch?: number;
  radius?: number;
  focus?: [number, number, number];
  /** Fraction of the text width. */
  width: number;
}

/** Used for missing camera keys until the view has reported its camera. */
const defaultCamera: CameraPose = { focus: [0, 0, 0], yaw: 0.6, pitch: 0.45, radius: 6 };

/** Width of a figure that gives none, as a fraction of the text width. */
const defaultWidth = 0.8;

/** Height over width of every figure: they are 4:3. */
export const aspect = 3 / 4;

function number(nodes: Ast.Node[] | undefined): number | undefined {
  if (!nodes) return undefined;
  const value = Number(printRaw(nodes).trim());
  return Number.isFinite(value) ? value : undefined;
}

function vector(nodes: Ast.Node[] | undefined): [number, number, number] | undefined {
  if (!nodes) return undefined;
  const parts = printRaw(nodes).replace(/[{}]/g, '').split(',').map((p) => Number(p.trim()));
  return parts.length === 3 && parts.every(Number.isFinite) ? (parts as [number, number, number]) : undefined;
}

/** Reads the `[key=value, ...]` list of a `\pview`; unknown keys and unreadable values are ignored. */
export function parseViewKeys(arg: Ast.Node[] | null): ViewKeys {
  const keys = arg ? pgfkeysArgToObject(arg) : {};
  const width = number(keys.width);
  return {
    time: number(keys.time),
    yaw: number(keys.yaw),
    pitch: number(keys.pitch),
    radius: number(keys.radius),
    focus: vector(keys.focus),
    width: width !== undefined && width > 0 ? Math.min(width, 1) : defaultWidth,
  };
}

/**
 * The full view a figure shows: a missing time is 0, missing camera keys come
 * from `keyframed` (the script's camera keyframes at that time), else from
 * `camera`.
 */
export function resolveView(
  keys: ViewKeys,
  camera: CameraPose | null,
  keyframed: (time: number) => CameraPose | null = () => null,
): ViewSpec {
  const time = keys.time ?? 0;
  const base = keyframed(time) ?? camera ?? defaultCamera;
  return {
    time,
    camera: {
      focus: keys.focus ?? base.focus,
      yaw: keys.yaw ?? base.yaw,
      pitch: keys.pitch ?? base.pitch,
      radius: keys.radius ?? base.radius,
    },
  };
}

const fixed = (value: number) => value.toFixed(3);

/** The figure block "Embed view" inserts (ERD section 9). */
export function figureSource(spec: ViewSpec, label: string): string {
  const { focus, yaw, pitch, radius } = spec.camera;
  const keys = [
    `time=${fixed(spec.time)}`,
    `yaw=${fixed(yaw)}`,
    `pitch=${fixed(pitch)}`,
    `radius=${fixed(radius)}`,
    `focus={${focus.map(fixed).join(', ')}}`,
    `width=${fixed(defaultWidth)}`,
  ];
  return [
    '\\begin{figure}',
    '  \\centering',
    `  \\pview[${keys.join(', ')}]`,
    `  \\caption{The scene at $t = ${fixed(spec.time)}$ s.}`,
    `  \\label{${label}}`,
    '\\end{figure}',
  ].join('\n');
}

/** `fig:viewN` with the smallest N the document does not use yet. */
export function freshViewLabel(source: string): string {
  for (let n = 1; ; n++) {
    const label = `fig:view${n}`;
    if (!source.includes(`{${label}}`)) return label;
  }
}
