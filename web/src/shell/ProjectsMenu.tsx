import { useState, useSyncExternalStore } from 'react';
import { useEngine } from '../engine/react';
import { useProject } from '../project/context';
import { projectLibrary, type SavedProject } from '../project/library';
import { projectSession, useProjectSession } from '../project/session';
import { ConfirmButton, IconButton } from './buttons';
import { errorMessage, formatSize } from './format';
import { usePopover } from './usePopover';
import '../styles/menus.css';

const storageNote =
  'Projects are saved in this browser only: the list in localStorage, the projects themselves in IndexedDB, ' +
  'because localStorage holds only about 5 MB. Clearing site data deletes them.';

const dateFormat = new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' });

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

/** "Projects": open, rename or delete the projects saved in this browser; File saves them. */
export function ProjectsMenu() {
  const engine = useEngine();
  const { store } = useProject();
  const session = useProjectSession();
  const projects = useSyncExternalStore(projectLibrary.subscribe, projectLibrary.list);
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  /** The project waiting for the user to confirm discarding unsaved changes. */
  const [pending, setPending] = useState<SavedProject | null>(null);
  const [error, setError] = useState<string | null>(null);

  const openProject = async (project: SavedProject) => {
    setError(null);
    try {
      const opened = await projectSession.replacing(() => projectLibrary.open(engine, store, project.id));
      projectSession.saved(opened.id, opened.name);
      setPending(null);
      setOpen(false);
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  /** Opens `project` now, or after confirmation when that would discard unsaved changes. */
  const guarded = (project: SavedProject) => {
    if (session.dirty) setPending(project);
    else void openProject(project);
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
            {pending && (
              <div className="alert alert-warning share-alert projects-discard" role="alertdialog">
                <span>Discard the unsaved changes to “{title}”?</span>
                <span className="projects-discard-actions">
                  <button
                    type="button"
                    className="btn btn-sm btn-outline-secondary"
                    data-testid="discard-confirm"
                    onClick={() => void openProject(pending)}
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
              <p className="share-hint projects-empty">No saved projects yet: File &gt; Save Project saves this one.</p>
            ) : (
              <ul className="projects-list">
                {projects.map((project) => (
                  <ProjectRow
                    key={project.id}
                    project={project}
                    current={project.id === session.id}
                    onOpen={() => guarded(project)}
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
