import '../styles/icons.css';
import './params.css';
import { useEffect, useId, useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import { acceptParam } from '../engine/params';
import type { EngineState, ParamSpec, ParamValue } from '../engine/types';

const selectSpecs = (s: EngineState) => s.info?.params;
const selectValues = (s: EngineState) => s.params;

/** Choices up to this many show as a row of buttons, more as a drop-down. */
const maxSegments = 4;

/** Digits a number shows with: enough for its step. */
function decimals(step: number): number {
  const text = String(step);
  const exponent = /e-(\d+)$/.exec(text);
  if (exponent) return Number(exponent[1]);
  return text.includes('.') ? text.length - text.indexOf('.') - 1 : 0;
}

/** A slider with a number field beside it; the field snaps to the step when committed. */
function NumberControl({ spec, value, onChange }: { spec: Extract<ParamSpec, { kind: 'number' }>; value: number; onChange: (value: ParamValue) => void }) {
  const id = useId();
  const shown = value.toFixed(decimals(spec.step));
  const [text, setText] = useState(shown);
  useEffect(() => setText(shown), [shown]);
  const commit = () => {
    const accepted = acceptParam(spec, Number(text));
    if (text.trim() !== '' && accepted !== null) onChange(accepted);
    else setText(shown);
  };
  return (
    <div className="params-row">
      <label className="params-label" htmlFor={id}>
        {spec.label}
      </label>
      <div className="params-number">
        <input
          id={id}
          type="range"
          className="params-range"
          min={spec.min}
          max={spec.max}
          step={spec.step}
          value={value}
          onChange={(event) => onChange(acceptParam(spec, event.target.valueAsNumber) ?? value)}
          data-testid={`param-${spec.name}`}
        />
        <input
          type="number"
          className="form-control form-control-sm params-field"
          min={spec.min}
          max={spec.max}
          step={spec.step}
          value={text}
          aria-label={`${spec.label} value`}
          onChange={(event) => setText(event.target.value)}
          onBlur={commit}
          onKeyDown={(event) => {
            if (event.key === 'Enter') commit();
          }}
          data-testid={`param-${spec.name}-value`}
        />
      </div>
    </div>
  );
}

function BooleanControl({ spec, value, onChange }: { spec: ParamSpec; value: boolean; onChange: (value: ParamValue) => void }) {
  const id = useId();
  return (
    <div className="params-row form-check">
      <input
        id={id}
        type="checkbox"
        className="form-check-input"
        checked={value}
        onChange={(event) => onChange(event.target.checked)}
        data-testid={`param-${spec.name}`}
      />
      <label className="form-check-label" htmlFor={id}>
        {spec.label}
      </label>
    </div>
  );
}

function ChoiceControl({ spec, value, onChange }: { spec: Extract<ParamSpec, { kind: 'choice' }>; value: string; onChange: (value: ParamValue) => void }) {
  const id = useId();
  if (spec.choices.length > maxSegments) {
    return (
      <div className="params-row">
        <label className="params-label" htmlFor={id}>
          {spec.label}
        </label>
        <select id={id} className="form-select form-select-sm" value={value} onChange={(event) => onChange(event.target.value)} data-testid={`param-${spec.name}`}>
          {spec.choices.map((choice) => (
            <option key={choice} value={choice}>
              {choice}
            </option>
          ))}
        </select>
      </div>
    );
  }
  return (
    <div className="params-row">
      <span className="params-label" id={id}>
        {spec.label}
      </span>
      <div className="btn-group btn-group-sm params-segments" role="radiogroup" aria-labelledby={id} data-testid={`param-${spec.name}`}>
        {spec.choices.map((choice) => (
          <label key={choice} className={`btn btn-outline-secondary${value === choice ? ' active' : ''}`}>
            <input type="radio" className="btn-check" name={id} value={choice} checked={value === choice} onChange={() => onChange(choice)} />
            {choice}
          </label>
        ))}
      </div>
    </div>
  );
}

/**
 * The scene's parameters (`t.params`) over the top left of a render, as
 * sliders, checkboxes and choices; nothing when the scene declares none.
 * Changing one evaluates the frame again; Reset puts back the defaults.
 */
export function ParamsPanel() {
  const engine = useEngine();
  const specs = useEngineState(selectSpecs);
  const values = useEngineState(selectValues);
  const [open, setOpen] = useState(true);
  const bodyId = useId();
  if (!specs || specs.length === 0) return null;

  const changed = specs.some((spec) => values[spec.name] !== spec.default);
  const set = (name: string) => (value: ParamValue) => engine.setParam(name, value);

  return (
    <section className={`params-panel${open ? '' : ' is-closed'}`} aria-label="Scene parameters" data-testid="params-panel">
      <div className="params-head">
        <button type="button" className="params-toggle" aria-expanded={open} aria-controls={bodyId} onClick={() => setOpen(!open)} data-testid="params-toggle">
          <i className={`bi ${open ? 'bi-chevron-down' : 'bi-chevron-right'}`} aria-hidden />
          Parameters
        </button>
        {open && (
          <button type="button" className="params-reset" onClick={() => engine.setParams({})} disabled={!changed} data-testid="params-reset">
            Reset
          </button>
        )}
      </div>
      {open && (
        <div className="params-body" id={bodyId}>
          {specs.map((spec) => {
            const value = values[spec.name] ?? spec.default;
            switch (spec.kind) {
              case 'number':
                return <NumberControl key={spec.name} spec={spec} value={Number(value)} onChange={set(spec.name)} />;
              case 'boolean':
                return <BooleanControl key={spec.name} spec={spec} value={value === true} onChange={set(spec.name)} />;
              case 'choice':
                return <ChoiceControl key={spec.name} spec={spec} value={String(value)} onChange={set(spec.name)} />;
            }
          })}
        </div>
      )}
    </section>
  );
}
