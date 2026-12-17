import { memo, useRef, useState, type ChangeEvent, type DragEvent, type KeyboardEvent } from 'react';
import { insertGraphic } from '../editors/latexCommands';
import { insertRequire, moduleName } from '../editors/luaCommands';
import { fileStore, normalizePath, totalSize, useFiles, type FileEntry } from '../files';
import { fileHistory, fileKey, historyLimit } from '../files/history';
import { ConfirmButton, IconButton } from './buttons';
import { formatSize } from './format';
import { openHistory } from './HistoryDialog';
import '../styles/files.css';

function icon(entry: FileEntry): string {
  if (entry.path.endsWith('.lua')) return 'bi-filetype-lua';
  if (entry.path.endsWith('.tex')) return 'bi-file-earmark-text';
  if (entry.path.endsWith('.csv')) return 'bi-filetype-csv';
  if (entry.type.startsWith('image/')) return 'bi-file-earmark-image';
  if (entry.type.startsWith('text/') || entry.type === 'application/json') return 'bi-file-earmark-code';
  return 'bi-file-earmark';
}

/** A dropped or picked file's project path: its folder-relative path when a folder was imported. */
function projectPath(file: File): string {
  return file.webkitRelativePath || file.name;
}

async function importFiles(files: Iterable<File>) {
  for (const file of files) {
    await fileStore.write(projectPath(file), new Uint8Array(await file.arrayBuffer()), file.type);
  }
}

function FileRow({ entry }: { entry: FileEntry }) {
  const [editing, setEditing] = useState(false);
  const [name, setName] = useState(entry.path);
  const [error, setError] = useState<string | null>(null);
  const image = entry.type.startsWith('image/');
  const module = moduleName(entry.path);

  const commit = async () => {
    setEditing(false);
    if (name === entry.path) return;
    try {
      const target = normalizePath(name);
      if (fileStore.list().some((f) => f.path === target)) throw new Error(`'${target}' already exists`);
      // The history moves first, so the renamed file's content is not recorded as a new revision.
      const moved = fileHistory.move(fileKey(entry.path), fileKey(target));
      await fileStore.rename(entry.path, target).catch(async (e: unknown) => {
        await moved;
        await fileHistory.move(fileKey(target), fileKey(entry.path));
        throw e;
      });
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
      setName(entry.path);
    }
  };
  const key = (event: KeyboardEvent<HTMLInputElement>) => {
    if (event.key === 'Enter') void commit();
    if (event.key === 'Escape') {
      setName(entry.path);
      setEditing(false);
    }
  };

  return (
    <li className="file-row" data-path={entry.path} title={error ?? entry.type}>
      <span className="file-thumb">
        {image ? (
          <img src={fileStore.url(entry.path) ?? undefined} alt="" loading="lazy" />
        ) : (
          <i className={`bi ${icon(entry)}`} aria-hidden />
        )}
      </span>
      {editing ? (
        <input
          className="file-rename form-control form-control-sm"
          value={name}
          autoFocus
          aria-label={`New path for ${entry.path}`}
          onChange={(e) => setName(e.target.value)}
          onBlur={() => void commit()}
          onKeyDown={key}
        />
      ) : (
        <span className={`file-path${error ? ' is-invalid' : ''}`} onDoubleClick={() => setEditing(true)}>
          {entry.path}
        </span>
      )}
      <span className="file-size">{formatSize(entry.size)}</span>
      <span className="file-actions">
        {image && (
          <IconButton icon="bi-file-earmark-plus" label="Insert into LaTeX" onClick={() => insertGraphic(entry.path)} />
        )}
        {module && (
          <IconButton icon="bi-box-arrow-in-down-right" label="Insert require" onClick={() => insertRequire(entry.path)} />
        )}
        <IconButton icon="bi-clipboard" label="Copy path" onClick={() => void navigator.clipboard?.writeText(entry.path)} />
        <IconButton
          icon="bi-clock-history"
          label={entry.size > historyLimit ? 'History (too large for history)' : 'History'}
          onClick={() => openHistory(fileKey(entry.path))}
        />
        <IconButton icon="bi-pencil" label="Rename" onClick={() => setEditing(true)} />
        <ConfirmButton
          icon="bi-trash"
          label={`Delete ${entry.path}`}
          confirmLabel="Delete?"
          onConfirm={() => void fileStore.remove(entry.path)}
        />
      </span>
    </li>
  );
}

/** The project's files ("media import"): drop or pick files, then use them from the script and the document. */
export const FilesPanel = memo(function FilesPanel() {
  const files = useFiles();
  const input = useRef<HTMLInputElement>(null);
  const [over, setOver] = useState(false);
  const [busy, setBusy] = useState(false);

  const run = async (work: Promise<void>) => {
    setBusy(true);
    try {
      await work;
    } finally {
      setBusy(false);
    }
  };
  const picked = (event: ChangeEvent<HTMLInputElement>) => {
    const list = [...(event.target.files ?? [])];
    event.target.value = '';
    void run(importFiles(list));
  };
  const drop = (event: DragEvent) => {
    event.preventDefault();
    setOver(false);
    void run(importFiles([...event.dataTransfer.files]));
  };

  return (
    <div
      className={`panel panel-files${over ? ' is-drop-target' : ''}`}
      onDragOver={(e) => {
        if (!e.dataTransfer.types.includes('Files')) return;
        e.preventDefault();
        setOver(true);
      }}
      onDragLeave={() => setOver(false)}
      onDrop={drop}
    >
      <div className="files-toolbar">
        <button type="button" className="btn btn-sm btn-files-import" onClick={() => input.current?.click()} disabled={busy}>
          <i className="bi bi-upload" aria-hidden /> Import
        </button>
        <input ref={input} type="file" multiple hidden onChange={picked} data-testid="files-input" />
        <span className="files-total">
          {files.length} {files.length === 1 ? 'file' : 'files'}, {formatSize(totalSize(files))}
        </span>
      </div>
      {files.length === 0 ? (
        <div className="files-empty">
          <i className="bi bi-cloud-arrow-up" aria-hidden />
          <p>Drop images, data, Lua modules or TeX here.</p>
          <p className="files-hint">
            Scripts read them with <code>pipeline.fs.read</code> and <code>require</code>; the document with{' '}
            <code>\includegraphics</code>.
          </p>
        </div>
      ) : (
        <ul className="files-list">
          {files.map((entry) => (
            <FileRow key={entry.path} entry={entry} />
          ))}
        </ul>
      )}
    </div>
  );
});
