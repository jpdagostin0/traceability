import { useState } from 'react';
import { useEngine } from '../engine/react';
import { useProject } from '../project/context';
import { forgetSharedPayload } from '../project/link';
import { restorePreviousWork } from '../project/open';
import { errorMessage } from './format';

/** Tells the user a share link replaced their work and offers it back, or why the link failed. */
export function ShareBanner() {
  const engine = useEngine();
  const { store, opened } = useProject();
  const [hidden, setHidden] = useState(false);
  const [restoreError, setRestoreError] = useState<string | null>(null);

  if (hidden || opened.kind === 'none') return null;

  const restore = async () => {
    try {
      if (await restorePreviousWork(engine, store)) setHidden(true);
      else setRestoreError('Your previous work is no longer stored.');
    } catch (e) {
      setRestoreError(errorMessage(e));
    }
  };

  if (opened.kind === 'failed') {
    return (
      <div className="share-banner alert alert-danger" role="alert">
        <i className="bi bi-exclamation-triangle" aria-hidden />
        <span>
          Could not open the shared project: {opened.message} Your own work is unchanged.
        </span>
        <button
          type="button"
          className="btn-close"
          aria-label="Dismiss"
          onClick={() => {
            forgetSharedPayload();
            setHidden(true);
          }}
        />
      </div>
    );
  }

  return (
    <div className="share-banner alert alert-info" role="status">
      <i className="bi bi-share" aria-hidden />
      <span>Opened a shared project.</span>
      {opened.hasBackup && (
        <button type="button" className="btn btn-sm btn-outline-primary" onClick={restore}>
          Restore my previous work
        </button>
      )}
      {restoreError && <span className="text-danger">{restoreError}</span>}
      <button type="button" className="btn-close" aria-label="Dismiss" onClick={() => setHidden(true)} />
    </div>
  );
}
