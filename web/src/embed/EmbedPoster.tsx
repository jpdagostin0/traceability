import type { ReactNode } from "react";

/**
 * The scene's poster filling the embed: before the 3D view starts (with a
 * play button and the title), or in place of a view that cannot run (with
 * why, as a caption). `url` is null until the poster is drawn.
 */
export function EmbedPoster({
  url,
  title,
  description,
  onStart,
  startLabel,
  caption,
}: {
  url: string | null;
  title: string | null;
  /** What the scene shows: the image's text alternative with the title. */
  description: string | null;
  /** Starts the view; absent when it cannot start. */
  onStart?: () => void;
  startLabel?: string;
  caption?: ReactNode;
}) {
  return (
    <div className="embed-poster" data-testid="embed-poster">
      {url && (
        <img
          className="embed-poster-image"
          src={url}
          alt={[title ? `${title}: preview` : "Scene preview", description]
            .filter(Boolean)
            .join(". ")}
          draggable={false}
          data-testid="embed-poster-image"
        />
      )}
      {title && <div className="embed-poster-title">{title}</div>}
      {onStart && (
        <button
          type="button"
          className="embed-poster-play"
          onClick={onStart}
          title={startLabel}
          aria-label={startLabel}
          data-testid="embed-start"
        >
          <i className="bi bi-play-fill" aria-hidden />
        </button>
      )}
      {caption && (
        <div
          className="embed-poster-caption"
          role="status"
          data-testid="embed-poster-caption"
        >
          {caption}
        </div>
      )}
    </div>
  );
}
