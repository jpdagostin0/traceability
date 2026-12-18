import { useState } from 'react';
import { useEngine } from '../engine/react';
import { useProject } from '../project/context';
import { engineLease } from '../project/lease';
import { openProject } from '../project/open';
import { projectSession, useProjectSession } from '../project/session';
import { errorMessage } from '../shell/format';
import { Modal } from '../shell/Modal';
import { showNotice } from '../shell/notice';
import { loadChapter } from './catalog';
import { chapterProject } from './scene';
import type { Chapter } from './types';

/**
 * Opens the chapter as the playground's project, through the same path as
 * File > Import, and switches to the playground. Asks first when that would
 * discard unsaved changes.
 */
export function OpenInPlayground({ chapter }: { chapter: Chapter }) {
  const engine = useEngine();
  const { store } = useProject();
  const session = useProjectSession();
  const [asking, setAsking] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const open = async () => {
    setBusy(true);
    setError(null);
    try {
      const project = chapterProject(await loadChapter(chapter));
      await openProject(engine, store, project);
      // The old view and annotations belong to the work that was just replaced.
      engineLease.handOver();
      window.location.hash = '#/';
      showNotice({ kind: 'info', text: `Opened “${chapter.meta.title}” as a new project` });
    } catch (e) {
      setError(errorMessage(e));
      setBusy(false);
      setAsking(true);
    }
  };

  const title = session.name ?? 'Untitled';
  return (
    <>
      <button
        type="button"
        className="btn btn-sm btn-primary demos-open"
        disabled={busy}
        onClick={() => (projectSession.get().dirty ? setAsking(true) : void open())}
        title="Open in Playground"
        aria-label="Open in Playground"
        data-testid="demo-open"
      >
        <i className="bi bi-box-arrow-in-up-right" aria-hidden /> <span className="demos-open-label">Open in Playground</span>
      </button>
      {asking && (
        <Modal title="Open in Playground" icon="bi-exclamation-triangle" onClose={() => setAsking(false)}>
          <p>Discard the unsaved changes to “{title}” and open this chapter as a new project?</p>
          {error && <div className="alert alert-danger share-alert">{error}</div>}
          <div className="app-modal-actions">
            <button type="button" className="btn btn-sm btn-outline-secondary" onClick={() => setAsking(false)}>
              Cancel
            </button>
            <button type="button" className="btn btn-sm btn-primary" disabled={busy} data-testid="discard-confirm" onClick={() => void open()}>
              Discard
            </button>
          </div>
        </Modal>
      )}
    </>
  );
}
