import { formats, maxFps, qualities, sizePresets, type QualityPreset, type VideoFormat, type VideoSize } from './settings';

/** What the dialog's fields hold; numbers stay text while being edited. */
export interface VideoForm {
  whole: boolean;
  start: string;
  end: string;
  fps: string;
  /** `WxH` of a preset, or `viewport`. */
  size: string;
  format: VideoFormat;
  quality: QualityPreset;
  annotations: boolean;
}

/** The `size` field value of a preset. */
export const sizeKey = ({ width, height }: VideoSize) => `${width}x${height}`;

interface Props {
  form: VideoForm;
  onChange(patch: Partial<VideoForm>): void;
  duration: number;
  viewport: VideoSize;
  /** Formats the browser can encode, or null while that is being checked. */
  encodable: VideoFormat[] | null;
}

/** The render settings: range, frame rate, size, format, quality, annotations. */
export function VideoFields({ form, onChange, duration, viewport, encodable }: Props) {
  return (
    <div className="video-fields">
      <span className="form-label video-range-label">Range</span>
      <div className="video-range" role="radiogroup" aria-label="Range">
        <div className="form-check">
          <input
            className="form-check-input"
            type="radio"
            id="video-whole"
            checked={form.whole}
            onChange={() => onChange({ whole: true })}
          />
          <label className="form-check-label" htmlFor="video-whole">
            Whole timeline (0 – {duration} s)
          </label>
        </div>
        <div className="form-check video-range-custom">
          <input
            className="form-check-input"
            type="radio"
            id="video-part"
            checked={!form.whole}
            onChange={() => onChange({ whole: false })}
          />
          <label className="form-check-label" htmlFor="video-part">
            From
          </label>
          <input
            className="form-control form-control-sm"
            type="number"
            min={0}
            max={duration}
            step="any"
            value={form.start}
            disabled={form.whole}
            aria-label="Start (seconds)"
            onChange={(e) => onChange({ start: e.target.value })}
          />
          <span>to</span>
          <input
            className="form-control form-control-sm"
            type="number"
            min={0}
            max={duration}
            step="any"
            value={form.end}
            disabled={form.whole}
            aria-label="End (seconds)"
            onChange={(e) => onChange({ end: e.target.value })}
          />
          <span>s</span>
        </div>
      </div>

      <label className="form-label" htmlFor="video-fps">
        Frame rate
      </label>
      <div className="input-group input-group-sm">
        <input
          className="form-control"
          id="video-fps"
          type="number"
          min={1}
          max={maxFps}
          step={1}
          value={form.fps}
          onChange={(e) => onChange({ fps: e.target.value })}
        />
        <span className="input-group-text">fps</span>
      </div>

      <label className="form-label" htmlFor="video-size">
        Resolution
      </label>
      <select className="form-select form-select-sm" id="video-size" value={form.size} onChange={(e) => onChange({ size: e.target.value })}>
        {sizePresets.map((size) => (
          <option key={sizeKey(size)} value={sizeKey(size)}>
            {size.width} × {size.height}
          </option>
        ))}
        <option value="viewport">
          Viewport size ({viewport.width} × {viewport.height})
        </option>
      </select>

      <label className="form-label" htmlFor="video-format">
        Format
      </label>
      <select
        className="form-select form-select-sm"
        id="video-format"
        value={form.format}
        onChange={(e) => onChange({ format: e.target.value as VideoFormat })}
      >
        {(Object.keys(formats) as VideoFormat[]).map((format) => (
          <option key={format} value={format} disabled={encodable !== null && !encodable.includes(format)}>
            {formats[format].label}
            {encodable !== null && !encodable.includes(format) ? ' – not supported here' : ''}
          </option>
        ))}
      </select>

      <label className="form-label" htmlFor="video-quality">
        Quality
      </label>
      <select
        className="form-select form-select-sm"
        id="video-quality"
        value={form.quality}
        onChange={(e) => onChange({ quality: e.target.value as QualityPreset })}
      >
        {(Object.keys(qualities) as QualityPreset[]).map((quality) => (
          <option key={quality} value={quality}>
            {qualities[quality]}
          </option>
        ))}
      </select>

      <div className="form-check video-annotations">
        <input
          className="form-check-input"
          type="checkbox"
          id="video-annotations"
          checked={form.annotations}
          onChange={(e) => onChange({ annotations: e.target.checked })}
        />
        <label className="form-check-label" htmlFor="video-annotations">
          Include annotations
        </label>
      </div>
    </div>
  );
}
