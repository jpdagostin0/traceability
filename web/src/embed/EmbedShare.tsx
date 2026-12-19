import "./shareEmbed.css";
import { useMemo, useRef, useState } from "react";
import { useEngine, useEngineState } from "../engine/react";
import type {
  Engine,
  EngineState,
  StillOptions,
  ViewSpec,
} from "../engine/types";
import { useProjectSession } from "../project/session";
import { copyOrSelect } from "../shell/clipboard";
import { download } from "../shell/download";
import { runWithNotice } from "../shell/notice";
import { StartTimeInput } from "../shell/StartTimeInput";
import { posterPng, renderPoster, svgBlob } from "../poster";
import { getColorMode } from "../theme/colorMode";
import {
  defaultEmbedOptions,
  type EmbedOptions,
  type EmbedTheme,
} from "./options";
import { HostScript } from "./HostScript";
import { isXmlId, pretextSnippet, previewFileName, xmlIdFrom } from "./pretext";
import {
  aspectHeight,
  aspects,
  embedInstructions,
  embedSnippet,
  embedUrl,
  type Aspect,
} from "./snippet";

const flags = [
  ["autoplay", "Autoplay"],
  ["loop", "Loop"],
  ["controls", "Controls"],
  ["interactive", "Orbit"],
  ["params", "Parameters"],
  ["captions", "Subtitles"],
] as const satisfies readonly (readonly [keyof EmbedOptions, string])[];

/** `auto` is whatever the viewer picked (or their system's preference). */
const themeLabels: Record<EmbedTheme, string> = {
  auto: "Auto",
  dark: "Dark",
  light: "Light",
};

/** What the code is for: a web page, or a PreTeXt book's `<interactive>`. */
type Format = "html" | "pretext";

const formats: readonly { id: Format; label: string }[] = [
  { id: "html", label: "HTML" },
  { id: "pretext", label: "PreTeXt" },
];

const minWidth = 160;
const maxWidth = 3840;

const selectCanRender = (s: EngineState) =>
  s.status === "ready" && s.frame !== null && s.camera !== null;
const selectTitle = (s: EngineState) => s.info?.title ?? null;
const selectDescription = (s: EngineState) => s.info?.description ?? "";
const selectHasScript = (s: EngineState) => s.info !== null;

/** Formats of the preview download: a vector poster, or a PNG (PreTeXt's print and PDF output). */
type PreviewFormat = "svg" | "png";

/** The PreTeXt id last used for each project (saved id, or the untitled work), for this page only. */
const rememberedIds = new Map<string, string>();

/** Renders `spec` as the embed would show it: in `theme`, which may differ from the app's. */
async function renderPreview(
  engine: Engine,
  theme: EmbedTheme,
  spec: ViewSpec,
  size: StillOptions
): Promise<Blob> {
  const appDark = getColorMode() === "dark";
  const dark = theme === "auto" ? appDark : theme === "dark";
  if (dark === appDark) return engine.renderStill(spec, size);
  engine.setDark(dark);
  try {
    return await engine.renderStill(spec, size);
  } finally {
    engine.setDark(appDark);
  }
}

/**
 * The preview at the start time from the current camera: SVG always from the
 * poster renderer; PNG from the 3D view when it runs (lighting, textures and
 * labels exactly as the embed shows them), else the poster rasterised.
 */
async function preview(
  engine: Engine,
  format: PreviewFormat,
  theme: EmbedTheme,
  time: number,
  size: StillOptions,
  description: string
): Promise<Blob> {
  const view = engine.captureView();
  if (format === "png" && view && engine.getState().status === "ready")
    return renderPreview(engine, theme, { time, camera: view.camera }, size);
  const mode = theme === "auto" ? getColorMode() : theme;
  const poster = await renderPoster(engine, {
    time,
    camera: view?.camera ?? null,
    ...size,
    mode,
    strokes: engine.getAnnotations().strokes,
    description,
  });
  return format === "svg"
    ? svgBlob(poster.svg)
    : posterPng(poster.svg, size.width, size.height);
}

/** Share > Embed: the embed's settings and size, and the `<iframe>` or PreTeXt code for them. */
export function EmbedShare({ payload }: { payload: string | null }) {
  const engine = useEngine();
  const canRender = useEngineState(selectCanRender);
  const hasScript = useEngineState(selectHasScript);
  const scriptTitle = useEngineState(selectTitle);
  const scriptDescription = useEngineState(selectDescription);
  const session = useProjectSession();
  const projectKey = session.id ?? "untitled";
  // Auto follows each reader's own theme (or the host's colour scheme); the URL still names it.
  const [options, setOptions] = useState<EmbedOptions>(defaultEmbedOptions);
  const [format, setFormat] = useState<Format>("html");
  const [width, setWidth] = useState(640);
  const [aspect, setAspect] = useState<Aspect>("16:9");
  const [idText, setIdText] = useState(
    () =>
      rememberedIds.get(projectKey) ?? xmlIdFrom(session.name ?? scriptTitle)
  );
  const [id, setId] = useState(() =>
    isXmlId(idText) ? idText : xmlIdFrom(null)
  );
  // Null follows the script's `t.description`; an edit travels in the URL.
  const [descriptionEdit, setDescriptionEdit] = useState<string | null>(null);
  const [copied, setCopied] = useState<boolean | null>(null);
  const field = useRef<HTMLTextAreaElement>(null);
  const description = (descriptionEdit ?? scriptDescription).trim();
  const title =
    session.name ?? (scriptTitle !== "Untitled" ? scriptTitle : null);

  const frameWidth = Math.min(
    Math.max(Math.round(width) || minWidth, minWidth),
    maxWidth
  );
  const frameHeight = aspectHeight(frameWidth, aspect);
  const snippet = useMemo(() => {
    if (payload === null) return "";
    const src = embedUrl(payload, {
      ...options,
      description: description === scriptDescription.trim() ? "" : description,
    });
    return format === "pretext"
      ? pretextSnippet(id, src, aspect, {
          title,
          description,
          instructions: embedInstructions(options),
        })
      : embedSnippet(src, frameWidth, frameHeight, title);
  }, [
    payload,
    options,
    format,
    id,
    aspect,
    frameWidth,
    frameHeight,
    title,
    description,
    scriptDescription,
  ]);

  const change = (patch: Partial<EmbedOptions>) => {
    setOptions((current) => ({ ...current, ...patch }));
    setCopied(null);
  };

  const chooseFormat = (next: Format) => {
    setFormat(next);
    setCopied(null);
  };

  // An invalid id shows an error and leaves the code on the last valid one.
  const editId = (text: string) => {
    setIdText(text);
    if (!isXmlId(text)) return;
    setId(text);
    rememberedIds.set(projectKey, text);
    setCopied(null);
  };

  const copy = async () =>
    setCopied(await copyOrSelect(snippet, field.current));

  const savePreview = (format: PreviewFormat) =>
    runWithNotice("Rendering the preview", async () => {
      const blob = await preview(
        engine,
        format,
        options.theme,
        options.start,
        { width: frameWidth, height: frameHeight },
        description
      );
      download(format === "svg" ? `${id}.svg` : previewFileName(id), blob);
    });

  const idValid = isXmlId(idText);

  return (
    <div className="share-embed" data-testid="share-embed">
      <div
        className="btn-group btn-group-sm share-embed-format"
        role="radiogroup"
        aria-label="Code format"
      >
        {formats.map(({ id: value, label }) => (
          <label
            key={value}
            className={`btn btn-outline-secondary${
              format === value ? " active" : ""
            }`}
          >
            <input
              type="radio"
              className="btn-check"
              name="embed-format"
              value={value}
              checked={format === value}
              onChange={() => chooseFormat(value)}
              data-testid={`embed-format-${value}`}
            />
            {label}
          </label>
        ))}
      </div>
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
        <div className="form-check form-check-inline">
          <input
            className="form-check-input"
            type="checkbox"
            id="embed-launch"
            checked={options.launch === "click"}
            onChange={() =>
              change({ launch: options.launch === "click" ? "auto" : "click" })
            }
            data-testid="embed-launch"
          />
          <label
            className="form-check-label"
            htmlFor="embed-launch"
            title="Shows a still of the start time with a play button; the 3D view loads when it is clicked"
          >
            Show a preview until clicked
          </label>
        </div>
      </div>
      <div className="share-embed-fields">
        <div className="share-embed-field">
          <span>Start (s)</span>
          <StartTimeInput
            value={options.start}
            onChange={(start) => change({ start })}
            label="Start (s)"
            testId="embed-start"
          />
        </div>
        <label className="share-embed-field">
          <span>Theme</span>
          <select
            className="form-select form-select-sm"
            value={options.theme}
            onChange={(event) =>
              change({ theme: event.currentTarget.value as EmbedTheme })
            }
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
          <span>{format === "pretext" ? "Preview width" : "Width"}</span>
          <input
            className="form-control form-control-sm"
            type="number"
            min={minWidth}
            max={maxWidth}
            step={10}
            value={Number.isNaN(width) ? "" : width}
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
      {format === "pretext" && (
        <label className="share-embed-field share-embed-id">
          <span>ID</span>
          <input
            className={`form-control form-control-sm${
              idValid ? "" : " is-invalid"
            }`}
            value={idText}
            spellCheck={false}
            onChange={(event) => editId(event.currentTarget.value)}
            aria-invalid={!idValid}
            aria-describedby="embed-id-hint"
            data-testid="embed-id"
          />
          <span
            id="embed-id-hint"
            className={idValid ? "share-hint" : "invalid-feedback d-block"}
            data-testid="embed-id-hint"
          >
            {idValid
              ? "Must be unique in your book."
              : "Start with a letter or _, then letters, digits, - _ or . (no spaces or colons)."}
          </span>
        </label>
      )}
      <label className="share-embed-field share-embed-description">
        <span>Description</span>
        <textarea
          className="form-control form-control-sm"
          rows={2}
          value={descriptionEdit ?? scriptDescription}
          placeholder="What the scene shows, for screen readers"
          onChange={(event) => {
            setDescriptionEdit(event.currentTarget.value);
            setCopied(null);
          }}
          aria-describedby="embed-description-hint"
          data-testid="embed-description"
        />
        <span id="embed-description-hint" className="share-hint">
          {format === "pretext"
            ? "Goes into <description>, read with the title by screen readers."
            : "Read with the title by screen readers inside the frame."}
        </span>
      </label>
      <p className="share-hint share-embed-size">
        {format === "pretext" ? "Preview " : ""}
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
      <div className="share-embed-actions">
        <button
          type="button"
          className="btn btn-sm btn-primary"
          onClick={copy}
          disabled={!snippet}
          data-testid="embed-copy"
        >
          <i
            className={`bi ${copied ? "bi-check2" : "bi-clipboard"}`}
            aria-hidden
          />{" "}
          {copied ? "Copied" : "Copy code"}
        </button>
        {(["svg", "png"] as const).map((kind) => (
          <button
            key={kind}
            type="button"
            className="btn btn-sm btn-outline-secondary"
            onClick={() => void savePreview(kind)}
            disabled={!hasScript}
            title={
              hasScript
                ? `The view at the start time, ${frameWidth} × ${frameHeight}, as ${
                    kind === "svg" ? `${id}.svg` : previewFileName(id)
                  }${
                    kind === "png" && !canRender
                      ? " (drawn without the 3D view)"
                      : ""
                  }`
                : "The scene has not loaded"
            }
            data-testid={`embed-preview-${kind}`}
          >
            <i className="bi bi-image" aria-hidden /> Preview{" "}
            {kind.toUpperCase()}
          </button>
        ))}
      </div>
      {format === "pretext" && (
        <p className="share-hint share-embed-note">
          Put the PNG in your project&apos;s external images folder.
        </p>
      )}
      <HostScript />
      {copied === false && (
        <div className="alert alert-danger share-alert">
          Copying was blocked by the browser: press Ctrl+C to copy the selected
          code.
        </div>
      )}
    </div>
  );
}
