import { useEffect, useRef, type ReactNode } from 'react';
import '../styles/modal.css';

/** A modal `<dialog>`, open while mounted; Escape or the backdrop's close button call `onClose`. */
export function Modal({
  title,
  icon,
  onClose,
  className,
  children,
}: {
  title: string;
  icon: string;
  onClose: () => void;
  className?: string;
  children: ReactNode;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const element = dialog.current!;
    if (!element.open) element.showModal();
    return () => element.close();
  }, []);
  return (
    <dialog
      ref={dialog}
      className={`app-modal${className ? ` ${className}` : ''}`}
      aria-label={title}
      onCancel={(event) => {
        event.preventDefault();
        onClose();
      }}
    >
      <div className="app-modal-head">
        <h2 className="app-modal-title">
          <i className={`bi ${icon}`} aria-hidden /> {title}
        </h2>
        <button type="button" className="btn btn-icon" onClick={onClose} aria-label="Close" title="Close">
          <i className="bi bi-x-lg" aria-hidden />
        </button>
      </div>
      {children}
    </dialog>
  );
}
