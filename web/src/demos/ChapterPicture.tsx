import {
  useEffect,
  useRef,
  useState,
  type ReactNode,
  type RefObject,
} from "react";
import { useEngine } from "../engine/react";
import { useColorMode } from "../theme/colorMode";
import { thumbnail } from "./thumbnails";
import type { Chapter } from "./types";

type Picture =
  | { kind: "loading" }
  | { kind: "ready"; url: string }
  | { kind: "none" };

/** Whether `ref` has come near the viewport; stays true once it has. */
function useSeen(ref: RefObject<HTMLElement | null>): boolean {
  const [seen, setSeen] = useState(false);
  useEffect(() => {
    if (seen) return;
    const observer = new IntersectionObserver(
      (entries) => entries.some((e) => e.isIntersecting) && setSeen(true),
      { rootMargin: "200px" }
    );
    observer.observe(ref.current!);
    return () => observer.disconnect();
  }, [ref, seen]);
  return seen;
}

/** The chapter's thumbnail once its card is visible (a poster without WebGPU); `none` when the scene fails. */
function usePicture(
  chapter: Chapter,
  seen: boolean,
  signal: AbortSignal
): Picture {
  const engine = useEngine();
  const dark = useColorMode() === "dark";
  const [picture, setPicture] = useState<Picture>({ kind: "loading" });
  useEffect(() => {
    if (!seen) return;
    let live = true;
    setPicture({ kind: "loading" });
    thumbnail(engine, chapter, dark, signal).then(
      (url) => live && setPicture({ kind: "ready", url }),
      () => live && setPicture({ kind: "none" })
    );
    return () => {
      live = false;
    };
  }, [engine, chapter, dark, seen, signal]);
  return picture;
}

/**
 * A signal that aborts when the calling page closes, so thumbnails still
 * queued then are not rendered; null until mounted.
 */
export function usePageSignal(): AbortSignal | null {
  const [signal, setSignal] = useState<AbortSignal | null>(null);
  useEffect(() => {
    const controller = new AbortController();
    setSignal(controller.signal);
    return () => controller.abort();
  }, []);
  return signal;
}

/**
 * A chapter's 16:9 thumbnail, rendered once it nears the viewport; without
 * one (no WebGPU, a failing scene) `placeholder`, by default the chapter
 * number, on a faint grid.
 */
export function ChapterPicture({
  chapter,
  signal,
  placeholder,
}: {
  chapter: Chapter;
  signal: AbortSignal;
  placeholder?: ReactNode;
}) {
  const ref = useRef<HTMLDivElement>(null);
  const seen = useSeen(ref);
  const picture = usePicture(chapter, seen, signal);
  return (
    <div ref={ref} className="demos-card-picture" data-state={picture.kind}>
      {picture.kind === "ready" ? (
        <img src={picture.url} alt="" draggable={false} />
      ) : (
        <span className="demos-card-placeholder" aria-hidden>
          {picture.kind === "loading" ? (
            <span className="spinner-border spinner-border-sm" />
          ) : (
            placeholder ?? chapter.meta.order
          )}
        </span>
      )}
    </div>
  );
}
