// Lua for what the user drew on the model: `pl:stroke`, `pl:label` and `pl:callout` calls
// written into `pipeline.annotate` (ERD section 6).
import type { Stroke } from '../../engine/types';

/** Decimals kept in UV coordinates: 1/1000 of the texture is about a pixel. */
const decimals = 3;
/** Points closer than this (UV units) to the last kept one are dropped. */
const minStep = 0.004;

const round = (x: number) => Number(x.toFixed(decimals));

/** `#f92672` -> `0xf92672`; anything else as a quoted string. */
function luaColor(css: string): string {
  return /^#[0-9a-f]{6}$/i.test(css) ? `0x${css.slice(1).toLowerCase()}` : luaString(css);
}

/** A single-quoted Lua string literal. */
export function luaString(text: string): string {
  const escaped = text.replace(/[\\'\n\r\0]/g, (c) => ({ '\\': '\\\\', "'": "\\'", '\n': '\\n', '\r': '\\r', '\0': '\\0' })[c]!);
  return `'${escaped}'`;
}

/** Splits a stroke at its pen lifts (NaN pairs) into thinned point lists. */
export function strokePieces(points: number[]): number[][] {
  const pieces: number[][] = [];
  let piece: number[] = [];
  const flush = () => {
    if (piece.length >= 2) pieces.push(piece);
    piece = [];
  };
  for (let i = 0; i + 1 < points.length; i += 2) {
    const u = points[i]!;
    const v = points[i + 1]!;
    if (Number.isNaN(u) || Number.isNaN(v)) {
      flush();
      continue;
    }
    const n = piece.length;
    // The last point of a piece is always kept, so it ends where the pen did.
    const more = i + 2 < points.length && !Number.isNaN(points[i + 2]!);
    if (n >= 2 && more && Math.hypot(u - piece[n - 2]!, v - piece[n - 1]!) < minStep) continue;
    piece.push(round(u), round(v));
  }
  flush();
  return pieces;
}

/** One `pl:stroke` line per pen-down piece of `stroke`. */
export function strokeCode(stroke: Stroke): string[] {
  const options = `{ color = ${luaColor(stroke.color)}, width = ${round(stroke.width)} }`;
  return strokePieces(stroke.points).map((piece) => `pl:stroke({ ${piece.join(', ')} }, ${options})`);
}

/** The text a new callout starts with, selected in the editor for typing over. */
export const calloutPlaceholder = 'Text';

/** The `pl:callout` line for a floating text anchored at the world point `at`. */
export function calloutCode(at: [number, number, number], color: string): string {
  const [x, y, z] = at.map(round);
  return `pl:callout(${x}, ${y}, ${z}, ${luaString(calloutPlaceholder)}, { color = ${luaColor(color)} })`;
}

/** The `pl:label` line for a label placed at `u`, `v`. */
export function labelCode(u: number, v: number, text: string, color: string): string {
  return `pl:label(${round(u)}, ${round(v)}, ${luaString(text)}, { color = ${luaColor(color)} })`;
}
