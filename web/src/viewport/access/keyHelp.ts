/** A row of the keyboard help: the keys and what they do. */
export interface KeyHelp {
  keys: string[];
  action: string;
}

/** What the focused render's keys do, for the help popover. */
export function keyHelp({ camera, tools }: { camera: boolean; tools: boolean }): KeyHelp[] {
  const rows: KeyHelp[] = [{ keys: ['Tab'], action: 'Focus the view first' }];
  if (camera) {
    rows.push(
      { keys: ['←', '→', '↑', '↓'], action: 'Turn the camera (pan in 2D scenes)' },
      { keys: ['Shift', '+ arrows'], action: 'Pan' },
      { keys: ['+', '−'], action: 'Zoom in, out (also Page Up, Page Down)' },
      { keys: ['Home', '0'], action: 'Reset the camera' },
      { keys: ['1', '…', '7'], action: 'Front, side, top, isometric, back, left, bottom' },
    );
  }
  rows.push(
    { keys: ['Space'], action: 'Play or pause' },
    { keys: ['C'], action: 'Subtitles on or off (narrated scenes)' },
    { keys: [',', '.'], action: 'Step back, forward one frame' },
    { keys: ['[', ']'], action: 'Seek back, forward one second' },
  );
  if (tools) {
    rows.push(
      { keys: ['D', 'L', 'T'], action: 'Draw, Label, Text tool (again: orbit)' },
      { keys: ['E'], action: 'Erase the annotations' },
      { keys: ['Esc'], action: 'Back to orbiting, then leave the view' },
    );
  } else {
    rows.push({ keys: ['Esc'], action: 'Leave the view' });
  }
  return rows;
}

/** The keys in a sentence, read by screen readers when the view gets focus. */
export function keySummary({ camera, tools }: { camera: boolean; tools: boolean }): string {
  const parts = [];
  if (camera) {
    parts.push(
      'Arrow keys turn the camera, Shift with arrows pans, plus and minus zoom, Home resets the camera, 1 to 7 pick front, side, top, isometric, back, left or bottom views.',
    );
  }
  parts.push('Space plays or pauses, comma and period step a frame, square brackets seek one second.');
  if (tools) parts.push('D, L and T pick the Draw, Label and Text tools, E erases annotations.');
  parts.push('Escape leaves the view.');
  return parts.join(' ');
}
