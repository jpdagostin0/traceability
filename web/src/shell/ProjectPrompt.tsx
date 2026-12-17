import { useState, type FormEvent } from 'react';
import { useEngine } from '../engine/react';
import { useProject } from '../project/context';
import { useProjectSession } from '../project/session';
import { errorMessage } from './format';
import { Modal } from './Modal';
import { newProject, saveProject } from './projectActions';

/** What the File menu asks before acting: a name to save under, or whether to discard unsaved changes. */
export type Prompt =
  | { kind: 'name'; copy: boolean; name: string }
  | { kind: 'discard'; action: 'new' }
  | { kind: 'discard'; action: 'import'; file: File };

/** The File menu's question for `prompt`, as a modal dialog. */
export function ProjectPrompt({ prompt, onImport, onClose }: { prompt: Prompt; onImport: (file: File) => void; onClose: () => void }) {
  const engine = useEngine();
  const { store } = useProject();
  const session = useProjectSession();
  const [name, setName] = useState(prompt.kind === 'name' ? prompt.name : '');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const run = async (work: () => Promise<void>) => {
    setBusy(true);
    setError(null);
    try {
      await work();
      onClose();
    } catch (e) {
      setError(errorMessage(e));
      setBusy(false);
    }
  };

  if (prompt.kind === 'discard') {
    const title = session.name ?? 'Untitled';
    const confirm = () =>
      prompt.action === 'new'
        ? run(() => newProject(engine, store))
        : run(async () => {
            onImport(prompt.file);
          });
    return (
      <Modal title={prompt.action === 'new' ? 'New project' : 'Import project'} icon="bi-exclamation-triangle" onClose={onClose}>
        <p>Discard the unsaved changes to “{title}”?</p>
        {error && <div className="alert alert-danger share-alert">{error}</div>}
        <div className="app-modal-actions">
          <button type="button" className="btn btn-sm btn-outline-secondary" onClick={onClose}>
            Cancel
          </button>
          <button type="button" className="btn btn-sm btn-primary" disabled={busy} data-testid="discard-confirm" onClick={() => void confirm()}>
            Discard
          </button>
        </div>
      </Modal>
    );
  }

  const submit = (event: FormEvent) => {
    event.preventDefault();
    // Saving a copy always makes a new project; a first save does too.
    void run(() => saveProject(engine, store, name, prompt.copy ? undefined : (session.id ?? undefined)));
  };
  return (
    <Modal title={prompt.copy ? 'Copy project' : 'Save project'} icon={prompt.copy ? 'bi-copy' : 'bi-floppy'} onClose={onClose}>
      <form onSubmit={submit}>
        <label className="form-label" htmlFor="project-name">
          {prompt.copy ? 'Name of the copy; you continue working in it.' : 'Name'}
        </label>
        <input
          id="project-name"
          className="form-control form-control-sm"
          value={name}
          autoFocus
          onFocus={(e) => e.currentTarget.select()}
          onChange={(e) => setName(e.target.value)}
        />
        <p className="app-modal-note">Projects are saved in this browser only.</p>
        {error && <div className="alert alert-danger share-alert">{error}</div>}
        <div className="app-modal-actions">
          <button type="button" className="btn btn-sm btn-outline-secondary" onClick={onClose}>
            Cancel
          </button>
          <button type="submit" className="btn btn-sm btn-primary" disabled={busy || !name.trim()} data-testid="project-name-save">
            {prompt.copy ? 'Save copy' : 'Save'}
          </button>
        </div>
      </form>
    </Modal>
  );
}
