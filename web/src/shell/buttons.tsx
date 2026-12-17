import { useEffect, useRef, useState, type ReactNode } from 'react';

/**
 * A toolbar button for destructive actions: the first click arms it, a
 * second click within a few seconds confirms.
 */
export function ConfirmButton({
  icon,
  label,
  confirmLabel,
  onConfirm,
}: {
  icon: string;
  label: string;
  confirmLabel: string;
  onConfirm: () => void;
}) {
  const [armed, setArmed] = useState(false);
  const timer = useRef(0);

  useEffect(() => () => window.clearTimeout(timer.current), []);

  const click = () => {
    window.clearTimeout(timer.current);
    if (armed) {
      setArmed(false);
      onConfirm();
      return;
    }
    setArmed(true);
    timer.current = window.setTimeout(() => setArmed(false), 3000);
  };

  return (
    <IconButton icon={armed ? 'bi-check2' : icon} label={armed ? confirmLabel : label} onClick={click} armed={armed}>
      {armed && <span className="btn-icon-text">{confirmLabel}</span>}
    </IconButton>
  );
}

/** A compact, borderless icon button with an accessible label and tooltip. */
export function IconButton({
  icon,
  label,
  onClick,
  armed = false,
  disabled = false,
  children,
}: {
  icon: string;
  label: string;
  onClick: () => void;
  armed?: boolean;
  disabled?: boolean;
  children?: ReactNode;
}) {
  return (
    <button
      type="button"
      className={`btn btn-icon${armed ? ' is-armed' : ''}`}
      title={label}
      aria-label={label}
      onClick={onClick}
      disabled={disabled}
    >
      <i className={`bi ${icon}`} aria-hidden />
      {children}
    </button>
  );
}
