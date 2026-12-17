import { describe, expect, it } from 'vitest';
import { cameraKeyEdit } from './cameraKeys';
import type { CameraPose } from '../engine/types';

const pose: CameraPose = { focus: [0, 0.5, 0], yaw: 0.6, pitch: 0.45, radius: 6 };

const apply = (source: string, time: number, p = pose) => {
  const edit = cameraKeyEdit(source, time, p);
  return source.slice(0, edit.from) + edit.insert + source.slice(edit.to);
};

const key = (time: number, yaw = 0.6) =>
  `{ time = ${time}, focus = { 0, 0.5, 0 }, yaw = ${yaw}, pitch = 0.45, radius = 6 }`;

describe('cameraKeyEdit', () => {
  it('adds the list to pipeline.conf', () => {
    const source = "function pipeline.conf(t)\n  t.title = 'A'\nend\n";
    expect(apply(source, 1.5)).toBe(`function pipeline.conf(t)\n  t.title = 'A'\n  t.camera = {\n    ${key(1.5)},\n  }\nend\n`);
  });

  it('creates pipeline.conf when missing', () => {
    expect(apply('function pipeline.draw(pl) end\n', 0)).toBe(
      `function pipeline.draw(pl) end\n\nfunction pipeline.conf(t)\n  t.camera = {\n    ${key(0)},\n  }\nend\n`,
    );
  });

  it('inserts in time order and replaces the same time', () => {
    let source = 'function pipeline.conf(conf)\nend\n';
    source = apply(source, 2);
    source = apply(source, 0.5);
    source = apply(source, 4);
    source = apply(source, 2.0001, { ...pose, yaw: -1 });
    expect(source).toBe(
      ['function pipeline.conf(conf)', '  conf.camera = {', `    ${key(0.5)},`, `    ${key(2, -1)},`, `    ${key(4)},`, '  }', 'end', ''].join(
        '\n',
      ),
    );
  });

  it('refuses shapes it cannot edit safely', () => {
    expect(() => cameraKeyEdit('pipeline.conf = function(t) end', 0, pose)).toThrow(/by hand/);
    expect(() => cameraKeyEdit('function pipeline.conf(t)\n  t.camera = { { time = 0 } }\nend', 0, pose)).toThrow(/one keyframe per line/);
  });
});
