import { useEffect, useState, type RefObject } from "react";
import type { Engine } from "../engine/types";
import { renderPoster, svgBlob } from "../poster";
import type { SharedProject } from "../project/types";
import type { ColorMode } from "../theme/themes";

/** Quiet milliseconds after a resize before the poster is drawn again for the new shape. */
const resizeSettle = 150;

/** The size of `ref`'s element in CSS pixels, following resizes once they settle. */
function useSettledSize(
  ref: RefObject<HTMLElement | null>
): { width: number; height: number } | null {
  const [size, setSize] = useState<{ width: number; height: number } | null>(
    null
  );
  useEffect(() => {
    const element = ref.current;
    if (!element) return;
    let timer = 0;
    const measure = () => {
      const width = Math.round(element.clientWidth);
      const height = Math.round(element.clientHeight);
      if (width > 0 && height > 0)
        setSize((old) =>
          old?.width === width && old.height === height
            ? old
            : { width, height }
        );
    };
    measure();
    const observer = new ResizeObserver(() => {
      window.clearTimeout(timer);
      timer = window.setTimeout(measure, resizeSettle);
    });
    observer.observe(element);
    return () => {
      observer.disconnect();
      window.clearTimeout(timer);
    };
  }, [ref]);
  return size;
}

/**
 * An object URL of the SVG poster of `project` at `time`, sized to `ref`'s
 * element and in `mode`'s colours; null until drawn or when the script
 * fails. Only the script stage runs, so it works without the 3D view.
 */
export function usePoster(
  engine: Engine,
  project: SharedProject | null,
  time: number,
  mode: ColorMode,
  ref: RefObject<HTMLElement | null>,
  enabled: boolean
): string | null {
  const size = useSettledSize(ref);
  const [url, setUrl] = useState<string | null>(null);
  useEffect(() => {
    if (!enabled || !project || !size) return;
    let live = true;
    renderPoster(engine, {
      time,
      camera: project.camera,
      width: size.width,
      height: size.height,
      mode,
      strokes: project.annotations.strokes,
    }).then(
      (poster) => live && setUrl(URL.createObjectURL(svgBlob(poster.svg))),
      // The script's own error shows in the embed's status.
      () => undefined
    );
    return () => {
      live = false;
    };
  }, [engine, project, time, mode, size, enabled]);
  useEffect(() => () => void (url && URL.revokeObjectURL(url)), [url]);
  return url;
}
