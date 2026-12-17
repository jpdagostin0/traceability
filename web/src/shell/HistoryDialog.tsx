import { diffLines } from 'diff';
import { useEffect, useMemo, useState, useSyncExternalStore } from 'react';
import { fileHistory, historyLimit, historyName, type HistoryKey, type Revision } from '../files/history';
import { guessType, useFiles } from '../files';
import { useProject } from '../project/context';
import { editorText } from './editorText';
import { formatSize } from './format';
import { restoreRevision } from './historyRecorder';
import '../styles/history.css';

let target: HistoryKey | null = null;
const listeners = new Set<() => void>();

/** Opens the History view of `key`. */
export function openHistory(key: HistoryKey) {
  target = key;
  for (const listener of listeners) listener();
}

function close() {
  target = null;
  for (const listener of listeners) listener();
}

const subscribe = (listener: () => void) => {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
};

const timeFormat = new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'medium' });

/** The text of `data`, or null when it is not UTF-8 text. */
function asText(data: Uint8Array): string | null {
  try {
    return new TextDecoder('utf-8', { fatal: true }).decode(data);
  } catch {
    return null;
  }
}

/** The document's current content: the editor text, or the file's bytes (null once deleted). */
function useCurrent(key: HistoryKey): Uint8Array | null {
  const { store } = useProject();
  const files = useFiles();
  const latex = useSyncExternalStore(editorText.latex.subscribe, editorText.latex.get);
  const lua = useSyncExternalStore(editorText.lua.subscribe, editorText.lua.get);
  const [data, setData] = useState<Uint8Array | null>(null);
  const path = key.startsWith('file:') ? key.slice('file:'.length) : null;
  const entry = path ? files.find((f) => f.path === path) : undefined;

  useEffect(() => {
    if (key === 'editor:main.tex') return setData(new TextEncoder().encode(latex));
    if (key === 'editor:main.lua') return setData(new TextEncoder().encode(lua));
    if (!path || !entry) return setData(null);
    let cancelled = false;
    void store.read(path).then((bytes) => !cancelled && setData(bytes));
    return () => {
      cancelled = true;
    };
  }, [key, path, entry, latex, lua, store]);
  return data;
}

function Diff({ before, after }: { before: string; after: string }) {
  const parts = useMemo(() => diffLines(before, after), [before, after]);
  if (parts.every((part) => !part.added && !part.removed)) {
    return <p className="history-note">Same as the current content.</p>;
  }
  return (
    <pre className="history-diff" data-testid="history-diff">
      {parts.map((part, i) => (
        <span key={i} className={part.added ? 'is-added' : part.removed ? 'is-removed' : 'is-same'}>
          {part.value}
        </span>
      ))}
    </pre>
  );
}

function Preview({ name, data }: { name: string; data: Uint8Array }) {
  const type = guessType(name);
  const url = useMemo(
    () => (type.startsWith('image/') ? URL.createObjectURL(new Blob([data as BlobPart], { type })) : null),
    [data, type],
  );
  useEffect(() => () => (url ? URL.revokeObjectURL(url) : undefined), [url]);
  if (url) return <img className="history-image" src={url} alt={`${name} at this revision`} />;
  const text = asText(data);
  if (text === null) return <p className="history-note">Binary file, {formatSize(data.length)}.</p>;
  return <pre className="history-text">{text}</pre>;
}

function HistoryView({ historyKey }: { historyKey: HistoryKey }) {
  const { store } = useProject();
  const name = historyName(historyKey);
  const current = useCurrent(historyKey);
  const [revisions, setRevisions] = useState<Revision[] | null>(null);
  const [selected, setSelected] = useState<Revision | null>(null);
  const [data, setData] = useState<Uint8Array | null>(null);
  const [mode, setMode] = useState<'diff' | 'preview'>('diff');
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    let cancelled = false;
    const load = () =>
      void fileHistory.list(historyKey).then((list) => {
        if (cancelled) return;
        const newest = [...list].reverse();
        setRevisions(newest);
        setSelected((s) => newest.find((r) => r.id === s?.id) ?? newest[0] ?? null);
      });
    load();
    const unsubscribe = fileHistory.subscribe((key) => key === historyKey && load());
    return () => {
      cancelled = true;
      unsubscribe();
    };
  }, [historyKey]);

  useEffect(() => {
    if (!selected) return setData(null);
    let cancelled = false;
    void fileHistory.read(selected.id).then((bytes) => !cancelled && setData(bytes));
    return () => {
      cancelled = true;
    };
  }, [selected]);

  const before = data && asText(data);
  const after = current && asText(current);
  const canDiff = before !== null && after !== null;
  const tooLarge = current !== null && current.length > historyLimit;

  const restore = async () => {
    if (!data) return;
    setBusy(true);
    try {
      await restoreRevision(store, historyKey, data);
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="history-body">
      <ul className="history-list" aria-label="Revisions">
        {tooLarge && <li className="history-note">Too large for history (over {formatSize(historyLimit)}).</li>}
        {revisions?.length === 0 && !tooLarge && <li className="history-note">No revisions yet.</li>}
        {revisions?.map((revision, i) => (
          <li key={revision.id}>
            <button
              type="button"
              className={`history-revision${revision.id === selected?.id ? ' is-selected' : ''}`}
              onClick={() => setSelected(revision)}
            >
              <span>{timeFormat.format(revision.time)}</span>
              <span className="history-size">
                {formatSize(revision.size)}
                {i === 0 && ' · latest'}
              </span>
            </button>
          </li>
        ))}
      </ul>
      <div className="history-detail">
        {selected && data && (
          <>
            <div className="history-toolbar">
              <div className="btn-group btn-group-sm" role="group" aria-label="Show">
                <button
                  type="button"
                  className={`btn btn-outline-secondary${mode === 'diff' ? ' active' : ''}`}
                  onClick={() => setMode('diff')}
                  disabled={!canDiff}
                >
                  Changes since
                </button>
                <button
                  type="button"
                  className={`btn btn-outline-secondary${mode === 'preview' ? ' active' : ''}`}
                  onClick={() => setMode('preview')}
                >
                  Preview
                </button>
              </div>
              <button
                type="button"
                className="btn btn-sm btn-primary ms-auto"
                onClick={() => void restore()}
                disabled={busy}
                data-testid="history-restore"
              >
                <i className="bi bi-arrow-counterclockwise" aria-hidden /> Restore
              </button>
            </div>
            {mode === 'diff' && canDiff ? (
              <Diff before={before} after={after} />
            ) : (
              <Preview name={name} data={data} />
            )}
          </>
        )}
      </div>
    </div>
  );
}

/** The History view: revisions of one document, a diff against the current content, and Restore. */
export function HistoryDialog() {
  const key = useSyncExternalStore(subscribe, () => target);
  useEffect(() => {
    if (!key) return;
    const onKey = (event: KeyboardEvent) => event.key === 'Escape' && close();
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [key]);
  if (!key) return null;
  return (
    <div className="history-backdrop" onPointerDown={(e) => e.target === e.currentTarget && close()}>
      <div className="history-dialog card shadow" role="dialog" aria-modal="true" aria-label={`History of ${historyName(key)}`}>
        <div className="history-head">
          <i className="bi bi-clock-history" aria-hidden />
          <h2 className="history-title">
            History of <code>{historyName(key)}</code>
          </h2>
          <button type="button" className="btn btn-icon ms-auto" onClick={close} aria-label="Close" title="Close">
            <i className="bi bi-x-lg" aria-hidden />
          </button>
        </div>
        <HistoryView key={key} historyKey={key} />
      </div>
    </div>
  );
}
