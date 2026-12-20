import { useEffect, useMemo, useRef, useState } from "react";
import { useEngine } from "../engine/react";
import { AnchorSeek } from "../latex/AnchorChip";
import { FigureSceneReady } from "../latex/figureScene";
import { withUnplacedProblems } from "../latex/anchors";
import { GraphicSource } from "../latex/Graphic";
import { Typeset } from "../latex/Typeset";
import { engineLease } from "../project/lease";
import { errorMessage } from "../shell/format";
import { demosHref } from "../shell/route";
import { usePlaybackKeys } from "../shell/usePlaybackKeys";
import { problemsIn, ProblemSource } from "../webwork/source";
import { Breadcrumbs } from "./Breadcrumbs";
import { chapterId, findSeries, loadChapter, neighbours } from "./catalog";
import { OpenInPlayground } from "./OpenInPlayground";
import { ReaderSplit } from "./ReaderSplit";
import { ReaderView } from "./ReaderView";
import { TranscriptButton } from "./TranscriptButton";
import { FollowButton, PauseAtQuestionsButton } from "./FollowControls";
import { useFollowVideo } from "./useFollowVideo";
import { chapterScene } from "./scene";
import { adaptation, license, type Chapter, type ChapterContent } from "./types";

const external = { target: "_blank", rel: "noopener noreferrer" } as const;

/** "Adapted from …": the video, the source files and the licence, under every chapter. */
function Attribution({ chapter }: { chapter: Chapter }) {
  const adapted = adaptation(chapter.meta);
  if (!adapted) {
    return (
      <footer className="demos-attribution" data-testid="demo-attribution">
        <p>
          Written for Traceability (
          <a href={license.url} {...external}>
            {license.name}
          </a>
          ).
        </p>
      </footer>
    );
  }
  const { video, sources } = adapted;
  return (
    <footer className="demos-attribution" data-testid="demo-attribution">
      <p>
        Adapted from 3Blue1Brown's{" "}
        <a href={video.url} {...external}>
          {video.title}
        </a>{" "}
        (
        <a href={license.url} {...external}>
          {license.name}
        </a>
        ) by Grant Sanderson. Scene code:{" "}
        {sources.map((source, i) => (
          <span key={source.file}>
            {i > 0 && ", "}
            <a href={source.url} {...external}>
              <code>{source.file}</code>
            </a>
          </span>
        ))}{" "}
        in 3b1b/videos.{" "}
        {chapter.meta.narration === "video"
          ? "Scene code ported and narration taken from the video's captions; text written for Traceability."
          : "Text and scene rewritten for Traceability."}
      </p>
    </footer>
  );
}

function Neighbours({ chapter }: { chapter: Chapter }) {
  const { previous, next } = neighbours(chapter);
  return (
    <nav className="demos-neighbours" aria-label="Chapters">
      {previous ? (
        <a href={demosHref(previous)} rel="prev">
          <i className="bi bi-arrow-left" aria-hidden /> {previous.meta.title}
        </a>
      ) : (
        <span />
      )}
      {next && (
        <a href={demosHref(next)} rel="next">
          {next.meta.title} <i className="bi bi-arrow-right" aria-hidden />
        </a>
      )}
    </nav>
  );
}

/** The chapter's files once fetched, or why they could not be. */
function useContent(chapter: Chapter): {
  content: ChapterContent | null;
  error: string | null;
} {
  const [state, setState] = useState<{
    chapter: Chapter;
    content: ChapterContent | null;
    error: string | null;
  }>({ chapter, content: null, error: null });
  useEffect(() => {
    let live = true;
    loadChapter(chapter).then(
      (content) => live && setState({ chapter, content, error: null }),
      (error: unknown) =>
        live && setState({ chapter, content: null, error: errorMessage(error) })
    );
    return () => {
      live = false;
    };
  }, [chapter]);
  return state.chapter === chapter ? state : { content: null, error: null };
}

/**
 * `#/textbooks/<series>/<slug>`: the typeset chapter beside its live render.
 * The scene runs in the shared engine through `engineLease`, so the
 * playground's texts and files are never touched.
 */
export function Reader({ chapter }: { chapter: Chapter }) {
  const engine = useEngine();
  const { content, error } = useContent(chapter);
  const text = useRef<HTMLDivElement>(null);
  const rule = useRef<HTMLDivElement>(null);
  usePlaybackKeys(true);
  const follow = useFollowVideo(text, rule, content !== null);
  const tex = useMemo(
    () => (content ? withUnplacedProblems(content.tex, content.files.map((f) => f.path)) : ""),
    [content]
  );

  // The key of the scene the lease has shown (or given up on): figures
  // render once it is this chapter's.
  const [shownScene, setShownScene] = useState<string | null>(null);
  const sceneKey = content ? chapterScene(chapter, content).key : null;
  useEffect(() => {
    if (!content) return;
    const scene = chapterScene(chapter, content);
    engineLease
      .show(engine, scene)
      .catch((e: unknown) =>
        console.warn(`demos/${chapter.slug}:`, errorMessage(e))
      )
      .finally(() => setShownScene(scene.key));
  }, [engine, chapter, content]);

  useEffect(() => {
    text.current?.scrollTo({ top: 0 });
  }, [chapter]);

  const images = content?.images;
  const resolveImage = useMemo(
    () => (path: string) => images?.get(path.replace(/^\.\//, "")) ?? null,
    [images]
  );
  const problems = useMemo(
    () =>
      problemsIn(
        content?.files ?? [],
        String(chapter.meta.order),
        chapterId(chapter)
      ),
    [content, chapter]
  );
  const book = findSeries(chapter.series)!;

  return (
    <ReaderSplit
      text={
        <div className="demos-reader-text" ref={text} data-following={follow.following}>
          <div className="demos-reader-head">
            <Breadcrumbs book={book} chapter={chapter} />
            {chapter.meta.draft && <span className="demos-badge">Draft</span>}
            <div className="demos-reader-actions">
              <PauseAtQuestionsButton />
              <TranscriptButton chapter={chapter} content={content} />
              <OpenInPlayground chapter={chapter} />
            </div>
          </div>
          {error && (
            <div className="alert alert-danger small m-3" role="alert">
              The chapter could not be loaded: {error}
            </div>
          )}
          {content ? (
            <GraphicSource value={resolveImage}>
              <ProblemSource value={problems}>
                <AnchorSeek value={follow.seek}>
                  <FigureSceneReady.Provider value={sceneKey !== null && shownScene === sceneKey}>
                    <Typeset source={tex} />
                  </FigureSceneReady.Provider>
                </AnchorSeek>
              </ProblemSource>
            </GraphicSource>
          ) : (
            !error && (
              <div className="demos-reader-loading">
                <span
                  className="spinner-border spinner-border-sm"
                  aria-hidden
                />{" "}
                Loading the chapter…
              </div>
            )
          )}
          <Attribution chapter={chapter} />
          <Neighbours chapter={chapter} />
          <div className="demos-follow-rule" ref={rule} hidden aria-hidden />
          <FollowButton following={follow.following} onResume={follow.resume} />
        </div>
      }
      render={
        <aside className="demos-reader-render" aria-label="Live render">
          <ReaderView title={chapter.meta.title} description={chapter.meta.description} />
        </aside>
      }
    />
  );
}
