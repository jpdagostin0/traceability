import { useEngine } from '../engine/react';

/** The playhead's time, rounded to hundredths of a second for a time field. */
export const roundedTime = (seconds: number) => Math.round(seconds * 100) / 100;

/** A start time in seconds, with a button that takes the playhead's current time. */
export function StartTimeInput({
  value,
  onChange,
  disabled = false,
  label,
  testId,
}: {
  value: number;
  onChange: (seconds: number) => void;
  disabled?: boolean;
  label: string;
  testId: string;
}) {
  const engine = useEngine();
  return (
    <div className="input-group input-group-sm">
      <input
        className="form-control form-control-sm"
        type="number"
        min={0}
        step={0.01}
        value={value}
        disabled={disabled}
        aria-label={label}
        onChange={(event) => onChange(Math.max(0, event.currentTarget.valueAsNumber || 0))}
        data-testid={testId}
      />
      <button
        type="button"
        className="btn btn-sm btn-outline-secondary"
        disabled={disabled}
        onClick={() => onChange(roundedTime(engine.getState().time))}
        title="Use current time"
        aria-label="Use current time"
        data-testid={`${testId}-now`}
      >
        <i className="bi bi-clock-history" aria-hidden />
      </button>
    </div>
  );
}
