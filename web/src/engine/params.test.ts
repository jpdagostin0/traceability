import * as flatbuffers from 'flatbuffers';
import { describe, expect, it } from 'vitest';
import { Evaluate, ScriptRequest } from '../proto/pipeline';
import { decodeParamValue, encodeRequest } from './messages';
import { acceptParam, resolveParams, sameParams } from './params';
import type { ParamSpec } from './types';

const specs: ParamSpec[] = [
  { name: 'r', label: 'Radius', kind: 'number', min: 0, max: 3, step: 0.1, default: 1 },
  { name: 'on', label: 'on', kind: 'boolean', default: true },
  { name: 'mode', label: 'mode', kind: 'choice', choices: ['wire', 'solid'], default: 'solid' },
];

describe('scene parameters', () => {
  it('snaps and clamps numbers like the script stage', () => {
    expect(acceptParam(specs[0]!, 0.74)).toBe(0.7);
    expect(acceptParam(specs[0]!, 0.3)).toBe(0.3);
    expect(acceptParam(specs[0]!, 9)).toBe(3);
    expect(acceptParam(specs[0]!, -1)).toBe(0);
    expect(acceptParam(specs[0]!, Number.NaN)).toBeNull();
    expect(acceptParam(specs[0]!, true)).toBeNull();
  });

  it('keeps booleans and listed choices only', () => {
    expect(acceptParam(specs[1]!, false)).toBe(false);
    expect(acceptParam(specs[1]!, 1)).toBeNull();
    expect(acceptParam(specs[2]!, 'wire')).toBe('wire');
    expect(acceptParam(specs[2]!, 'dots')).toBeNull();
  });

  it('resolves set values over defaults and ignores other names', () => {
    expect(resolveParams(specs, {})).toEqual({ r: 1, on: true, mode: 'solid' });
    expect(resolveParams(specs, { r: 2.04, mode: 'dots', gone: 4 })).toEqual({ r: 2, on: true, mode: 'solid' });
    expect(sameParams({ a: 1, b: 'x' }, { b: 'x', a: 1 })).toBe(true);
    expect(sameParams({ a: 1 }, { a: 1, b: 2 })).toBe(false);
  });

  it('travels to the script stage with each evaluation', () => {
    const bytes = encodeRequest(7, { kind: 'evaluate', time: 2, params: { r: 1.5, on: false, mode: 'wire' } });
    const request = ScriptRequest.getRootAsScriptRequest(new flatbuffers.ByteBuffer(bytes));
    const evaluate = request.body(new Evaluate()) as Evaluate;
    const sent = Object.fromEntries(
      Array.from({ length: evaluate.paramsLength() }, (_, i) => {
        const value = evaluate.params(i)!;
        return [value.name(), decodeParamValue(value)];
      }),
    );
    expect(evaluate.time()).toBe(2);
    expect(sent).toEqual({ r: 1.5, on: false, mode: 'wire' });
  });
});
