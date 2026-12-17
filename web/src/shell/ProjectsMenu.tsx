import { useState, useSyncExternalStore, type FormEvent } from 'react';
import { useEngine } from '../engine/react';
import { useProject } from '../project/context';
import { projectLibrary, type SavedProject } from '../project/library';
import { projectSession, useProjectSession } from '../project/session';
import { ConfirmButton, IconButton } from './buttons';
import { defaultLatex, defaultLua } from './defaults';
import { editorText } from './editorText';
import { formatSize } from './format';
import { usePopover } from './usePopover';
import '../styles/menus.css';

const storageNote =
  'Projects are saved in this browser only: the list in localStorage, the projects themselves in IndexedDB, ' +
  'because localStorage holds only about 5 MB. Clearing site data deletes them.';

const dateFormat = new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' });

/** What waits for the user to name a project or to confirm discarding changes. */
type Pending =
  | { kind: 'name'; saveAs: boolean; value: string }
  | { kind: 'discard'; action: 'new' | { open: SavedProject } }
  | null;

function ProjectRow({ project, current, onOpen }: { project: SavedProject; current: boolean; onOpen: () => void }) {
  const [editing, setEditing] = useState(false);
  const [name, setName] = useState(project.name);
  const commit = () => {
    setEditing(false);
    if (name.trim() && name !== project.name) {
      projectLibrary.rename(project.id, name);
      projectSession.rename(project.id, name.trim());
    } else {
      setName(project.name);
    }
  };
  return (
    <li className={`project-row${current ? ' is-current' : ''}`} data-project={project.name}>
      {editing ? (
        <input
          className="form-control form-control-sm"
          value={name}
          autoFocus
          aria-label={`New name for ${project.name}`}
          onChange={(e) => setName(e.target.value)}
          onBlur={commit}
          onKeyDown={(e) => {
            if (e.key === 'Enter') commit();
            if (e.key === 'Escape') {
              setName(project.name);
              setEditing(false);
            }
          }}
        />
      ) : (
        <button type="button" className="project-open" onClick={onOpen} title={`Open ${project.name}`}>
          <span className="project-name">{project.name}</span>
          <span className="project-meta">
            {dateFormat.format(project.modified)} · {formatSize(project.size)}
          </span>
        </button>
      )}
      <span className="project-actions">
        <IconButton icon="bi-pencil" label={`Rename ${project.name}`} onClick={() => setEditing(true)} />
        <ConfirmButton
          icon="bi-trash"
          label={`Delete ${project.name}`}
          confirmLabel="Delete?"
          onConfirm={() => {
            projectSession.forget(project.id);
            void projectLibrary.remove(project.id);
          }}
        />
      </span>
    </li>
  );
}

/** "Projects": save the work in the browser under a name, and open, rename or delete saved projects. */
export function ProjectsMenu() {
  const engine = useEngine();
  const { store } = useProject();
  const session = useProjectSession();
  const projects = useSyncExternalStore(projectLibrary.subscribe, projectLibrary.list);
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  const [pending, setPending] = useState<Pending>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const run = async (work: () => Promise<void>) => {
    setBusy(true);
    setError(null);
    try {
      await work();
      setPending(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    } finally {
      setBusy(false);
    }
  };

  const defaultName = () => session.name ?? engine.getState().info?.title ?? 'Untitled';

  const save = (saveAs: boolean) => {
    if (!saveAs && session.id) {
      const id = session.id;
      void run(async () => {
        const saved = await projectLibrary.save(engine, store, session.name ?? defaultName(), id);
        projectSession.saved(saved.id, saved.name);
      });
      return;
    }
    setPending({ kind: 'name', saveAs, value: defaultName() });
  };

  const submitName = (event: FormEvent) => {
    event.preventDefault();
    if (pending?.kind !== 'name') return;
    const { value, saveAs } = pending;
    void run(async () => {
      const saved = await projectLibrary.save(engine, store, value, saveAs ? undefined : (session.id ?? undefined));
      projectSession.saved(saved.id, saved.name);
    });
  };

  const openProject = (project: SavedProject) =>
    run(async () => {
      const opened = await projectSession.replacing(() => projectLibrary.open(engine, store, project.id));
      projectSession.saved(opened.id, opened.name);
      setOpen(false);
    });

  const newProject = () =>
    run(async () => {
      await projectSession.replacing(async () => {
        editorText.latex.set(defaultLatex);
        editorText.lua.set(defaultLua);
        await store.replaceAll([]);
        engine.clearAnnotations();
      });
      projectSession.saved(null, null);
      setOpen(false);
    });

  /** Runs `action` now, or after confirmation when it would discard unsaved changes. */
  const guarded = (action: 'new' | { open: SavedProject }) => {
    if (session.dirty) {
      setPending({ kind: 'discard', action });
      return;
    }
    void (action === 'new' ? newProject() : openProject(action.open));
  };

  const title = session.name ?? 'Untitled';

  return (
    <div className="projects" ref={root}>
      <button
        type="button"
        className={`btn btn-icon${open ? ' active' : ''}`}
        onClick={() => {
          setOpen(!open);
          setPending(null);
          setError(null);
        }}
        aria-haspopup="dialog"
        aria-expanded={open}
        title={`Projects: ${title}${session.dirty ? ' (unsaved changes)' : ''}`}
        data-testid="projects-menu"
      >
        <i className="bi bi-folder" aria-hidden />
        <span className="topbar-link-label">Projects</span>
        <span className="project-current" data-testid="project-name">
          {title}
          {session.dirty && (
            <span className="project-dirty" aria-label="unsaved changes">
              •
            </span>
          )}
        </span>
        <i className="bi bi-chevron-down topbar-caret" aria-hidden />
      </button>
      {open && (
        <div className="projects-panel card shadow" role="dialog" aria-label="Projects">
          <div className="card-body">
            <div className="projects-head">
              <h2 className="share-title">Projects</h2>
              <i className="bi bi-info-circle projects-info" title={storageNote} aria-label={storageNote} />
            </div>
            <div className="projects-actions">
              <button type="button" className="btn btn-sm btn-primary" onClick={() => save(false)} disabled={busy}>
                <i className="bi bi-floppy" aria-hidden /> Save
              </button>
              <button type="button" className="btn btn-sm btn-outline-secondary" onClick={() => save(true)} disabled={busy}>
                Save as…
              </button>
              <button
                type="button"
                className="btn btn-sm btn-outline-secondary"
                onClick={() => guarded('new')}
                disabled={busy}
                title="Start over from the example project"
              >
                <i className="bi bi-file-earmark-plus" aria-hidden /> New
              </button>
            </div>
            {pending?.kind === 'name' && (
              <form className="input-group input-group-sm projects-name" onSubmit={submitName}>
                <input
                  className="form-control"
                  value={pending.value}
                  autoFocus
                  onFocus={(e) => e.currentTarget.select()}
                  aria-label="Project name"
                  onChange={(e) => setPending({ ...pending, value: e.target.value })}
                />
                <button type="submit" className="btn btn-primary" disabled={busy || !pending.value.trim()}>
                  {pending.saveAs ? 'Save copy' : 'Save'}
                </button>
                <button type="button" className="btn btn-outline-secondary" onClick={() => setPending(null)}>
                  Cancel
                </button>
              </form>
            )}
            {pending?.kind === 'discard' && (
              <div className="alert alert-warning share-alert projects-discard" role="alertdialog">
                <span>Discard the unsaved changes to “{title}”?</span>
                <span className="projects-discard-actions">
                  <button
                    type="button"
                    className="btn btn-sm btn-outline-secondary"
                    data-testid="discard-confirm"
                    onClick={() => {
                      const { action } = pending;
                      void (action === 'new' ? newProject() : openProject(action.open));
                    }}
                  >
                    Discard
                  </button>
                  <button type="button" className="btn btn-sm btn-outline-secondary" onClick={() => setPending(null)}>
                    Cancel
                  </button>
                </span>
              </div>
            )}
            {error && <div className="alert alert-danger share-alert">{error}</div>}
            {projects.length === 0 ? (
              <p className="share-hint projects-empty">No saved projects yet.</p>
            ) : (
              <ul className="projects-list">
                {projects.map((project) => (
                  <ProjectRow
                    key={project.id}
                    project={project}
                    current={project.id === session.id}
                    onOpen={() => guarded({ open: project })}
                  />
                ))}
              </ul>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
