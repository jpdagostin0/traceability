import './shareEmbed.css';
import { useMemo, useRef, useState } from 'react';
import { copyOrSelect } from '../shell/clipboard';
import { getColorMode } from '../theme/colorMode';
import { defaultEmbedOptions, type EmbedOptions, type EmbedTheme } from './options';
import { aspectHeight, aspects, embedSnippet, embedUrl, type Aspect } from './snippet';

const flags = [
  ['autoplay', 'Autoplay'],
  ['loop', 'Loop'],
  ['controls', 'Controls'],
  ['interactive', 'Orbit'],
] as const satisfies readonly (readonly [keyof EmbedOptions, string])[];

/** `auto` is whatever the viewer picked (or their system's preference). */
const themeLabels: Record<EmbedTheme, string> = { auto: 'Auto', dark: 'Dark', light: 'Light' };

const minWidth = 160;
const maxWidth = 3840;

/** Share > Embed: the embed's settings and size, and the `<iframe>` code for them. */
export function EmbedShare({ payload }: { payload: string | null }) {
  // The embed starts in the theme the project is being made in; Auto follows each viewer.
  const [options, setOptions] = useState<EmbedOptions>(() => ({ ...defaultEmbedOptions, theme: getColorMode() }));
  const [width, setWidth] = useState(640);
  const [aspect, setAspect] = useState<Aspect>('16:9');
  const [copied, setCopied] = useState<boolean | null>(null);
  const field = useRef<HTMLTextAreaElement>(null);

  const frameWidth = Math.min(Math.max(Math.round(width) || minWidth, minWidth), maxWidth);
  const frameHeight = aspectHeight(frameWidth, aspect);
  const snippet = useMemo(
    () => (payload === null ? '' : embedSnippet(embedUrl(payload, options), frameWidth, frameHeight)),
    [payload, options, frameWidth, frameHeight],
  );

  const change = (patch: Partial<EmbedOptions>) => {
    setOptions((current) => ({ ...current, ...patch }));
    setCopied(null);
  };

  const copy = async () => setCopied(await copyOrSelect(snippet, field.current));

  return (
    <div className="share-embed" data-testid="share-embed">
      <div className="share-embed-flags">
        {flags.map(([key, label]) => (
          <div className="form-check form-check-inline" key={key}>
            <input
              className="form-check-input"
              type="checkbox"
              id={`embed-${key}`}
              checked={options[key]}
              onChange={() => change({ [key]: !options[key] })}
            />
            <label className="form-check-label" htmlFor={`embed-${key}`}>
              {label}
            </label>
          </div>
        ))}
      </div>
      <div className="share-embed-fields">
        <label className="share-embed-field">
          <span>Start (s)</span>
          <input
            className="form-control form-control-sm"
            type="number"
            min={0}
            step={0.1}
            value={options.start}
            onChange={(event) => change({ start: Math.max(0, event.currentTarget.valueAsNumber || 0) })}
            data-testid="embed-start"
          />
        </label>
        <label className="share-embed-field">
          <span>Theme</span>
          <select
            className="form-select form-select-sm"
            value={options.theme}
            onChange={(event) => change({ theme: event.currentTarget.value as EmbedTheme })}
            data-testid="embed-theme"
          >
            {Object.entries(themeLabels).map(([value, label]) => (
              <option key={value} value={value}>
                {label}
              </option>
            ))}
          </select>
        </label>
        <label className="share-embed-field">
          <span>Width</span>
          <input
            className="form-control form-control-sm"
            type="number"
            min={minWidth}
            max={maxWidth}
            step={10}
            value={Number.isNaN(width) ? '' : width}
            onChange={(event) => {
              setWidth(event.currentTarget.valueAsNumber);
              setCopied(null);
            }}
            data-testid="embed-width"
          />
        </label>
        <label className="share-embed-field">
          <span>Shape</span>
          <select
            className="form-select form-select-sm"
            value={aspect}
            onChange={(event) => {
              setAspect(event.currentTarget.value as Aspect);
              setCopied(null);
            }}
            data-testid="embed-aspect"
          >
            {Object.keys(aspects).map((name) => (
              <option key={name} value={name}>
                {name}
              </option>
            ))}
          </select>
        </label>
      </div>
      <p className="share-hint share-embed-size">
        {frameWidth} × {frameHeight} px
      </p>
      <textarea
        ref={field}
        className="form-control share-embed-code"
        readOnly
        rows={4}
        value={snippet}
        placeholder="Building the code…"
        aria-label="Embed code"
        onFocus={(event) => event.currentTarget.select()}
        data-testid="embed-code"
      />
      <button type="button" className="btn btn-sm btn-primary share-embed-copy" onClick={copy} disabled={!snippet} data-testid="embed-copy">
        <i className={`bi ${copied ? 'bi-check2' : 'bi-clipboard'}`} aria-hidden /> {copied ? 'Copied' : 'Copy code'}
      </button>
      {copied === false && <div className="alert alert-danger share-alert">Copying was blocked by the browser: press Ctrl+C to copy the selected code.</div>}
    </div>
  );
}
