import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { EngineProvider } from '../engine/react';
import type { Engine, EngineState, ParamSpec, ParamValues } from '../engine/types';
import { ParamsPanel } from './ParamsPanel';

const specs: ParamSpec[] = [
  { name: 'R', label: 'Ring radius', kind: 'number', min: 0.6, max: 2, step: 0.05, default: 1.2 },
  { name: 'formulas', label: 'Formulas', kind: 'boolean', default: true },
  { name: 'color', label: 'Colour', kind: 'choice', choices: ['green', 'blue'], default: 'green' },
  { name: 'shape', label: 'Shape', kind: 'choice', choices: ['a', 'b', 'c', 'd', 'e'], default: 'c' },
];

/** Static markup of the panel for an engine whose script declares `params` set to `values`. */
function render(params: ParamSpec[] | null, values: ParamValues = {}) {
  const state = { info: params && { params }, params: values } as unknown as EngineState;
  const engine = { getState: () => state, subscribe: () => () => undefined } as unknown as Engine;
  return renderToStaticMarkup(
    <EngineProvider engine={engine}>
      <ParamsPanel />
    </EngineProvider>,
  );
}

describe('ParamsPanel', () => {
  it('shows nothing for scenes without parameters', () => {
    expect(render(null)).toBe('');
    expect(render([])).toBe('');
  });

  it('shows a slider with a number field, a checkbox and choices', () => {
    const html = render(specs, { R: 1.5, formulas: false, color: 'blue', shape: 'c' });
    expect(html).toContain('aria-label="Scene parameters"');
    expect(html).toMatch(/type="range"[^>]*min="0.6" max="2" step="0.05"[^>]*value="1.5"/);
    expect(html).toContain('value="1.50"');
    expect(html).toMatch(/type="checkbox"[^>]*data-testid="param-formulas"/);
    expect(html).not.toMatch(/data-testid="param-formulas"[^>]*checked/);
    expect(html).toContain('role="radiogroup"');
    expect(html).toMatch(/checked="" value="blue"/);
    expect(html).toMatch(/<select[^>]*data-testid="param-shape"/);
    expect(html).not.toMatch(/data-testid="params-reset"[^>]*disabled/);
  });

  it('disables Reset while every value is its default', () => {
    expect(render(specs, { R: 1.2, formulas: true, color: 'green', shape: 'c' })).toMatch(/disabled=""[^>]*data-testid="params-reset"/);
  });
});
