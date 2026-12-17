import type { CameraPose } from '../engine/types';

/** A change to the script text: replace `from`..`to` with `insert`. */
export interface TextEdit {
  from: number;
  to: number;
  insert: string;
}

const fixed = (value: number) => String(Number(value.toFixed(3)));

/** The Lua table of one `t.camera` keyframe. */
export function cameraKeyCode(time: number, pose: CameraPose): string {
  const focus = pose.focus.map(fixed).join(', ');
  return `{ time = ${fixed(time)}, focus = { ${focus} }, yaw = ${fixed(pose.yaw)}, pitch = ${fixed(pose.pitch)}, radius = ${fixed(pose.radius)} }`;
}

const confHeader = /^function\s+pipeline\.conf\s*\(\s*([A-Za-z_]\w*)?\s*\)/;
const keyTime = /\btime\s*=\s*(-?[\d.]+(?:e[-+]?\d+)?)/i;

interface Line {
  from: number;
  to: number;
  text: string;
}

function lines(source: string): Line[] {
  const out: Line[] = [];
  let from = 0;
  for (const text of source.split('\n')) {
    out.push({ from, to: from + text.length, text });
    from += text.length + 1;
  }
  return out;
}

/**
 * The edit that puts a camera keyframe at `time` into `source`: into the
 * `t.camera = { ... }` list of `pipeline.conf` (one keyframe per line),
 * replacing a keyframe at the same time and keeping the list sorted. Creates
 * the list, or `pipeline.conf` at the end of the script, when missing.
 * Throws with a message for the user when the script's shape is not one it
 * can edit safely.
 */
export function cameraKeyEdit(source: string, time: number, pose: CameraPose): TextEdit {
  const entry = cameraKeyCode(time, pose);
  const all = lines(source);
  const header = all.findIndex((line) => confHeader.test(line.text));
  if (header === -1) {
    if (/pipeline\.conf\s*=/.test(source)) {
      throw new Error('pipeline.conf is assigned, not declared with `function pipeline.conf(t)`: add t.camera by hand.');
    }
    const gap = source.length === 0 ? '' : source.endsWith('\n\n') ? '' : source.endsWith('\n') ? '\n' : '\n\n';
    return {
      from: source.length,
      to: source.length,
      insert: `${gap}function pipeline.conf(t)\n  t.camera = {\n    ${entry},\n  }\nend\n`,
    };
  }
  const param = confHeader.exec(all[header].text)![1];
  if (!param) throw new Error('pipeline.conf takes no parameter: give it one, as in `function pipeline.conf(t)`.');
  const end = all.findIndex((line, i) => i > header && /^end\b/.test(line.text));
  if (end === -1) throw new Error('pipeline.conf has no `end` at the start of a line.');

  const opener = new RegExp(`^(\\s*)${param}\\.camera\\s*=\\s*\\{\\s*$`);
  const open = all.findIndex((line, i) => i > header && i < end && opener.test(line.text));
  if (open === -1) {
    if (all.slice(header + 1, end).some((line) => new RegExp(`\\b${param}\\.camera\\b`).test(line.text))) {
      throw new Error(`${param}.camera is not written one keyframe per line: edit it by hand.`);
    }
    const at = all[end].from;
    return { from: at, to: at, insert: `  ${param}.camera = {\n    ${entry},\n  }\n` };
  }
  const close = all.findIndex((line, i) => i > open && i < end && /^\s*\}\s*,?\s*$/.test(line.text));
  if (close === -1) throw new Error(`The ${param}.camera list has no closing \`}\` on a line of its own.`);

  const indent = `${opener.exec(all[open].text)![1]}  `;
  const keys = all.slice(open + 1, close).filter((line) => line.text.trim());
  const times = keys.map((line) => Number(keyTime.exec(line.text)?.[1]));
  if (times.some((t) => !Number.isFinite(t))) {
    throw new Error(`Each ${param}.camera keyframe must sit on a line of its own with its time: edit them by hand.`);
  }
  const rounded = Number(time.toFixed(3));
  const same = times.findIndex((t) => Math.abs(t - rounded) < 5e-4);
  const text = `${indent}${entry},`;
  if (same >= 0) return { from: keys[same].from, to: keys[same].to, insert: text };
  const after = times.findIndex((t) => t > rounded);
  const at = after >= 0 ? keys[after].from : all[close].from;
  return { from: at, to: at, insert: `${text}\n` };
}
