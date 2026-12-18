// Scene parameters (`t.params`): the values a script's frames use, worked
// out the way the script stage does (crates/script/src/config/params.rs).
import type { ParamSpec, ParamValue, ParamValues } from './types';

/** Numbers are rounded to this after snapping, so 0.1 steps read 0.3, not 0.30000000000000004. */
const precision = 1e9;

/** `value` made valid for `spec`: numbers clamped and snapped to the step; null for the wrong kind or an unknown choice. */
export function acceptParam(spec: ParamSpec, value: ParamValue): ParamValue | null {
  switch (spec.kind) {
    case 'number': {
      if (typeof value !== 'number' || !Number.isFinite(value)) return null;
      const snapped = spec.min + Math.round((value - spec.min) / spec.step) * spec.step;
      return Math.round(Math.min(Math.max(snapped, spec.min), spec.max) * precision) / precision;
    }
    case 'boolean':
      return typeof value === 'boolean' ? value : null;
    case 'choice':
      return typeof value === 'string' && spec.choices.includes(value) ? value : null;
  }
}

/** The value of each of `specs` under the values set on the page, else its default. */
export function resolveParams(specs: readonly ParamSpec[], set: ParamValues): ParamValues {
  const values: ParamValues = {};
  for (const spec of specs) {
    const value = Object.hasOwn(set, spec.name) ? acceptParam(spec, set[spec.name]!) : null;
    values[spec.name] = value ?? spec.default;
  }
  return values;
}

/** Whether two sets of values are the same. */
export function sameParams(a: ParamValues, b: ParamValues): boolean {
  const keys = Object.keys(a);
  return keys.length === Object.keys(b).length && keys.every((key) => Object.hasOwn(b, key) && Object.is(a[key], b[key]));
}
