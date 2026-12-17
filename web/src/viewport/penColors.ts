import type { Palette } from '../theme/monokai';

/** Palette entries offered as pen colours. */
export const penColors = ['red', 'orange', 'yellow', 'green', 'cyan', 'purple', 'foreground'] as const satisfies readonly (keyof Palette)[];
