// The strokes and labels the user drew, kept across reloads.
import type { Stroke } from './strokes';

export interface UserLabel {
  u: number;
  v: number;
  text: string;
  color: string;
}

export interface UserAnnotations {
  strokes: Stroke[];
  labels: UserLabel[];
}

const key = 'sample-pipeline.annotations';

export function loadAnnotations(): UserAnnotations {
  try {
    const stored = JSON.parse(localStorage.getItem(key) ?? 'null') as Partial<UserAnnotations> | null;
    if (stored && Array.isArray(stored.strokes) && Array.isArray(stored.labels)) {
      // JSON has no NaN: pen lifts are stored as null.
      const strokes = stored.strokes.map((stroke) => ({
        ...stroke,
        points: stroke.points.map((p) => (typeof p === 'number' ? p : Number.NaN)),
      }));
      return { strokes, labels: stored.labels };
    }
  } catch {
    // A corrupt entry is dropped.
  }
  return { strokes: [], labels: [] };
}

export function saveAnnotations(annotations: UserAnnotations) {
  try {
    if (annotations.strokes.length === 0 && annotations.labels.length === 0) localStorage.removeItem(key);
    else localStorage.setItem(key, JSON.stringify(annotations));
  } catch {
    // Storage may be full or disabled; annotations then last for the session.
  }
}
