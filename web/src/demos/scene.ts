import type { LeasedScene } from '../project/lease';
import type { SharedProject } from '../project/types';
import { chapterId } from './catalog';
import type { Chapter, ChapterContent } from './types';

/** The chapter's scene as the engine lease shows it; the reader and the thumbnails share the key. */
export function chapterScene(chapter: Chapter, content: ChapterContent): LeasedScene {
  return { key: `demo:${chapterId(chapter)}`, lua: content.lua, files: content.files };
}

/**
 * The chapter as a playground project: its text, scene and other files at
 * the start of the timeline. The attribution travels in the header comments
 * of `chapter.tex` and `scene.lua` (checked by `npm test`).
 */
export function chapterProject(content: ChapterContent): SharedProject {
  return {
    latex: content.tex,
    lua: content.lua,
    files: content.files,
    annotations: { strokes: [], labels: [] },
    time: 0,
    camera: null,
    params: {},
  };
}
