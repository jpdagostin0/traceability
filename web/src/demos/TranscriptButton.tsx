import { useMemo } from 'react';
import { transcriptText } from '../narration/transcript';
import { parseNarration } from '../narration/vtt';
import { download } from '../shell/download';
import type { Chapter, ChapterContent } from './types';

/** "Transcript": the chapter's narration as a plain-text download; nothing for chapters without one. */
export function TranscriptButton({ chapter, content }: { chapter: Chapter; content: ChapterContent | null }) {
  const cues = useMemo(() => {
    const file = content?.files.find((f) => f.path === 'narration.vtt');
    return file ? parseNarration(new TextDecoder().decode(file.data)).cues : [];
  }, [content]);
  if (cues.length === 0) return null;
  const save = () =>
    download(`${chapter.slug}-transcript.txt`, new Blob([transcriptText(chapter.meta.title, cues)], { type: 'text/plain;charset=utf-8' }));
  return (
    <button
      type="button"
      className="btn btn-sm btn-outline-secondary demos-open"
      onClick={save}
      title="Download the narration's transcript"
      aria-label="Transcript"
      data-testid="demo-transcript"
    >
      <i className="bi bi-file-earmark-text" aria-hidden /> <span className="demos-open-label">Transcript</span>
    </button>
  );
}
