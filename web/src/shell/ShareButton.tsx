import { useEffect, useRef, useState } from 'react';
import { useEngine } from '../engine/react';
import { encodePayload } from '../project/codec';
import { collectProject, type ShareOptions } from '../project/collect';
import { useProject } from '../project/context';
import { shareUrl } from '../project/link';

/** Above this, some chat apps and mail clients truncate links. */
const longLink = 8 * 1024;
/** Above this, browsers may refuse to open the link. */
const hugeLink = 2 * 1024 * 1024;

interface Built {
  url: string;
  rawSize: number;
  compressedSize: number;
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / 1024 / 1024).toFixed(2)} MB`;
}

/** "Share": builds a link holding the whole project and copies it. */
export function ShareButton() {
  const engine = useEngine();
  const { store } = useProject();
  const [open, setOpen] = useState(false);
  const [options, setOptions] = useState<ShareOptions>({ files: true, annotations: true });
  const [built, setBuilt] = useState<Built | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [copied, setCopied] = useState(false);
  const root = useRef<HTMLDivElement>(null);
  const field = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (!open) return;
    let cancelled = false;
    setBuilt(null);
    setError(null);
    setCopied(false);
    (async () => {
      const project = await collectProject(engine, store, options);
      const encoded = await encodePayload(project);
      if (!cancelled) setBuilt({ ...encoded, url: shareUrl(encoded.payload) });
    })().catch((e: unknown) => {
      if (!cancelled) setError(e instanceof Error ? e.message : String(e));
    });
    return () => {
      cancelled = true;
    };
  }, [open, options, engine, store]);

  useEffect(() => {
    if (!open) return;
    const onPointer = (event: PointerEvent) => {
      if (!root.current?.contains(event.target as Node)) setOpen(false);
    };
    const onKey = (event: KeyboardEvent) => {
      if (event.key === 'Escape') setOpen(false);
    };
    document.addEventListener('pointerdown', onPointer);
    document.addEventListener('keydown', onKey);
    return () => {
      document.removeEventListener('pointerdown', onPointer);
      document.removeEventListener('keydown', onKey);
    };
  }, [open]);

  const copy = async () => {
    if (!built) return;
    try {
      await navigator.clipboard.writeText(built.url);
      setCopied(true);
    } catch {
      // Clipboard access can be denied; leave the link selected for Ctrl+C.
      field.current?.select();
      setError('Copying was blocked by the browser: press Ctrl+C to copy the selected link.');
    }
  };

  const toggle = (key: keyof ShareOptions) => setOptions((current) => ({ ...current, [key]: !current[key] }));

  const length = built?.url.length ?? 0;

  return (
    <div className="share" ref={root}>
      <button
        type="button"
        className={`btn btn-icon${open ? ' active' : ''}`}
        onClick={() => setOpen(!open)}
        aria-expanded={open}
        aria-haspopup="dialog"
        title="Share a link to this project"
      >
        <i className="bi bi-share" aria-hidden />
        <span className="topbar-link-label">Share</span>
      </button>
      {open && (
        <div className="share-panel card shadow" role="dialog" aria-label="Share this project">
          <div className="card-body">
            <h2 className="share-title">Share this project</h2>
            <p className="share-hint">
              The link holds the LaTeX, the Lua script, the time and the camera
              {options.files || options.annotations ? ', plus the selected extras below' : ''}.
            </p>
            <div className="form-check">
              <input
                className="form-check-input"
                type="checkbox"
                id="share-files"
                checked={options.files}
                onChange={() => toggle('files')}
              />
              <label className="form-check-label" htmlFor="share-files">
                Files ({store.list().length})
              </label>
            </div>
            <div className="form-check">
              <input
                className="form-check-input"
                type="checkbox"
                id="share-annotations"
                checked={options.annotations}
                onChange={() => toggle('annotations')}
              />
              <label className="form-check-label" htmlFor="share-annotations">
                Drawings and labels
              </label>
            </div>
            <div className="input-group input-group-sm share-link">
              <input
                ref={field}
                className="form-control"
                readOnly
                value={built?.url ?? ''}
                placeholder={error ? '' : 'Building the link…'}
                aria-label="Share link"
                onFocus={(event) => event.currentTarget.select()}
              />
              <button type="button" className="btn btn-primary" onClick={copy} disabled={!built}>
                <i className={`bi ${copied ? 'bi-check2' : 'bi-clipboard'}`} aria-hidden /> {copied ? 'Copied' : 'Copy link'}
              </button>
            </div>
            {built && (
              <p className="share-size" data-testid="share-size">
                Link {formatBytes(length)} · project {formatBytes(built.rawSize)}, {formatBytes(built.compressedSize)}{' '}
                compressed
              </p>
            )}
            {built && length > hugeLink && (
              <div className="alert alert-danger share-alert">
                This link is over 2 MB: browsers may refuse to open it. Leave out files to shorten it.
              </div>
            )}
            {built && length > longLink && length <= hugeLink && (
              <div className="alert alert-warning share-alert">
                This link is long: some chat apps and mail clients cut links over 8 KB.
              </div>
            )}
            {error && <div className="alert alert-danger share-alert">{error}</div>}
          </div>
        </div>
      )}
    </div>
  );
}
