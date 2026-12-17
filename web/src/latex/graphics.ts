/** Size options of `\includegraphics`, as CSS. */
export interface GraphicSize {
  width?: string;
  height?: string;
  /** Factor applied to the image's natural size when no width or height is given. */
  scale?: number;
}

const units = new Set(['cm', 'mm', 'pt', 'in', 'px', 'em', 'ex', 'pc']);

/** `0.6\textwidth` -> `60%`, `3cm` -> `3cm`; null for what CSS cannot express. */
export function cssLength(value: string): string | null {
  const v = value.replace(/\s+/g, '');
  const relative = /^([0-9.]*)\\(textwidth|linewidth|columnwidth|hsize)$/.exec(v);
  if (relative) {
    const factor = relative[1] ? Number(relative[1]) : 1;
    return Number.isFinite(factor) ? `${+(factor * 100).toFixed(4)}%` : null;
  }
  const absolute = /^([0-9]*\.?[0-9]+)([a-z]+)$/.exec(v);
  if (absolute && units.has(absolute[2])) return `${absolute[1]}${absolute[2] === 'pc' ? 'pc' : absolute[2]}`;
  return null;
}

/** Parses `width=0.6\textwidth, scale=0.5`; unknown keys are ignored. */
export function parseGraphicOptions(options: string): GraphicSize {
  const size: GraphicSize = {};
  for (const part of options.split(',')) {
    const [key, ...rest] = part.split('=');
    const value = rest.join('=').trim();
    switch (key.trim()) {
      case 'width':
        size.width = cssLength(value) ?? undefined;
        break;
      case 'height':
      case 'totalheight':
        size.height = cssLength(value) ?? undefined;
        break;
      case 'scale': {
        const scale = Number(value);
        if (Number.isFinite(scale) && scale > 0) size.scale = scale;
        break;
      }
    }
  }
  return size;
}
