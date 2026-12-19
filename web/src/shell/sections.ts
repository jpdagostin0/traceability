import type { TimelineSection } from '../engine/types';

/** The section (`t.timeline.sections`, sorted by time) playing at `time`, if any. */
export function sectionAt(sections: readonly TimelineSection[], time: number): TimelineSection | null {
  let found: TimelineSection | null = null;
  for (const section of sections) {
    if (section.time <= time + 1e-6) found = section;
    else break;
  }
  return found;
}
