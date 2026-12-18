import { useEffect, useMemo, useRef, useState } from 'react';
import { EmbedShare } from '../embed/EmbedShare';
import { useEngine } from '../engine/react';
import { encodePayload } from '../project/codec';
import { collectProject, type ShareOptions } from '../project/collect';
import { useProject } from '../project/context';
import { shareUrl } from '../project/link';
import { useColorMode } from '../theme/colorMode';
import { copyOrSelect } from './clipboard';
import { errorMessage } from './format';
import { StartTimeInput } from './StartTimeInput';
import { usePopover } from './usePopover';

/** Above this, some chat apps and mail clients truncate links. */
const longLink = 8 * 1024;
/** Above this, browsers may refuse to open the link. */
const hugeLink = 2 * 1024 * 1024;


type Tab = 'link' | 'embed';

const tabs: readonly { id: Tab; label: string; icon: string }[] = [
  { id: 'link', label: 'Link', icon: 'bi-link-45deg' },
  { id: 'embed', label: 'Embed', icon: 'bi-code-slash' },
];

/** "Share": builds a link holding the whole project and copies it, or the code embedding its Render view. */
export function ShareButton() {
  const engine = useEngine();
  const { store } = useProject();
  // Links open in the sharer's theme.
  const mode = useColorMode();
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  const [tab, setTab] = useState<Tab>('link');
  const [options, setOptions] = useState<ShareOptions>({ files: true, annotations: true });
  const [payload, setPayload] = useState<string | null>(null);
  // Off: the link opens at the time the project is at when it is shared.
  const [startAt, setStartAt] = useState({ on: false, time: 0 });
  const [error, setError] = useState<string | null>(null);
  const [copied, setCopied] = useState(false);
  const field = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (!open) return;
    let cancelled = false;
    setPayload(null);
    setError(null);
    setCopied(false);
    (async () => {
      const project = await collectProject(engine, store, options);
      const { payload } = await encodePayload(project);
      if (!cancelled) setPayload(payload);
    })().catch((e: unknown) => {
      if (!cancelled) setError(errorMessage(e));
    });
    return () => {
      cancelled = true;
    };
  }, [open, options, engine, store]);

  const url = useMemo(
    () => (payload === null ? null : shareUrl(payload, { theme: mode, start: startAt.on ? startAt.time : undefined })),
    [payload, mode, startAt],
  );

  const copy = async () => {
    if (!url) return;
    if (await copyOrSelect(url, field.current)) setCopied(true);
    else setError('Copying was blocked by the browser: press Ctrl+C to copy the selected link.');
  };

  const toggle = (key: keyof ShareOptions) => setOptions((current) => ({ ...current, [key]: !current[key] }));

  const length = url?.length ?? 0;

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
        <div className="share-panel card" role="dialog" aria-label="Share this project">
          <div className="card-body">
            <h2 className="share-title">Share this project</h2>
            <div className="share-tabs" role="tablist" aria-label="Share as">
              {tabs.map(({ id, label, icon }) => (
                <button
                  key={id}
                  type="button"
                  role="tab"
                  aria-selected={tab === id}
                  className={`share-tab${tab === id ? ' is-active' : ''}`}
                  onClick={() => setTab(id)}
                  data-testid={`share-tab-${id}`}
                >
                  <i className={`bi ${icon}`} aria-hidden /> {label}
                </button>
              ))}
            </div>
            <p className="share-hint">
              {tab === 'link'
                ? 'The link always holds the LaTeX, the Lua script, the time and the camera.'
                : 'The embed shows only the Render view of this project, from its camera, with play and scrubber.'}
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
                Files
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
            {tab === 'link' && (
              <>
                <div className="share-start">
                  <div className="form-check">
                    <input
                      className="form-check-input"
                      type="checkbox"
                      id="share-start"
                      checked={startAt.on}
                      onChange={() => {
                        setStartAt((current) => ({ ...current, on: !current.on }));
                        setCopied(false);
                      }}
                      data-testid="share-start-on"
                    />
                    <label className="form-check-label" htmlFor="share-start">
                      Start at (s)
                    </label>
                  </div>
                  <StartTimeInput
                    value={startAt.time}
                    disabled={!startAt.on}
                    onChange={(time) => {
                      setStartAt({ on: true, time });
                      setCopied(false);
                    }}
                    label="Start at (s)"
                    testId="share-start"
                  />
                </div>
                <div className="input-group input-group-sm share-link">
                  <input
                    ref={field}
                    className="form-control"
                    readOnly
                    value={url ?? ''}
                    placeholder={error ? '' : 'Building the link…'}
                    aria-label="Share link"
                    onFocus={(event) => event.currentTarget.select()}
                  />
                  <button type="button" className="btn btn-primary" onClick={copy} disabled={!url}>
                    <i className={`bi ${copied ? 'bi-check2' : 'bi-clipboard'}`} aria-hidden /> {copied ? 'Copied' : 'Copy link'}
                  </button>
                </div>
                {url && length > hugeLink && (
                  <div className="alert alert-danger share-alert">
                    This link is too long for some browsers to open. Leave out files to shorten it, or use File &gt; Export.
                  </div>
                )}
                {url && length > longLink && length <= hugeLink && (
                  <div className="alert alert-warning share-alert">This link is long: some chat apps and mail clients cut long links.</div>
                )}
              </>
            )}
            {/* Stays mounted on the Link tab, so its settings survive a look at the link. */}
            <div hidden={tab !== 'embed'}>
              <EmbedShare payload={payload} />
            </div>
            {error && <div className="alert alert-danger share-alert">{error}</div>}
          </div>
        </div>
      )}
    </div>
  );
}
