import type { FrameStats } from '../engine/types';

/**
 * A number as TeX with four significant digits, switching to scientific
 * notation outside a readable range. Trailing zeros are kept so the width
 * does not jitter while the timeline plays.
 */
export function formatNumber(value: number, digits = 4): string {
  if (!Number.isFinite(value)) return '\\text{--}';
  if (value === 0) return '0';
  const magnitude = Math.floor(Math.log10(Math.abs(value)));
  if (magnitude >= 5 || magnitude < -3) {
    const [mantissa, exponent] = value.toExponential(digits - 1).split('e');
    return `${mantissa}\\times10^{${Number(exponent)}}`;
  }
  return value.toFixed(Math.max(0, digits - 1 - magnitude));
}

export function formatTime(seconds: number): string {
  return seconds.toFixed(2);
}

const missing = '{\\color{gray}\\text{--}}';

/** The part of KaTeX's macro expander that `\ptrack` needs; argument tokens come in reverse. */
interface MacroContext {
  consumeArgs(count: number): { text: string }[][];
}

/** KaTeX definitions of the scene macros for one frame. */
export function sceneMacros(frame: FrameStats | null): Record<string, string | ((context: MacroContext) => string)> {
  const value = (v: number | undefined) => (frame && v !== undefined ? `{${formatNumber(v)}}` : missing);
  return {
    '\\ptime': frame ? `{${formatTime(frame.time)}}` : missing,
    '\\pvolume': value(frame?.volume),
    '\\parea': value(frame?.area),
    '\\ptrack': (context) => {
      const [tokens] = context.consumeArgs(1);
      const name = tokens
        .map((t) => t.text)
        .reverse()
        .join('')
        .trim();
      if (frame && !(name in frame.values)) return `{\\color{red}\\text{\\textbf{??}}}`;
      return value(frame?.values[name]);
    },
  };
}

/** Whether a formula uses any scene macro and so has to follow the timeline. */
export function usesScene(tex: string): boolean {
  return /\\p(?:time|volume|area|track)(?![A-Za-z])/.test(tex);
}
