import type { FileEntry, FileStore } from '../files/types';
import { fileHistory, fileKey, type HistoryKey } from '../files/history';
import { editorText } from './editorText';
import type { StoredText } from './storage';

/** An editor's text becomes a revision after this long without typing, or when the editor loses focus. */
const idle = 2000;

const editors: [HistoryKey, StoredText][] = [
  ['editor:main.tex', editorText.latex],
  ['editor:main.lua', editorText.lua],
];

const encoder = new TextEncoder();
const timers = new Map<HistoryKey, number>();
let started = false;

/** Records the editor text `key` now instead of after the idle delay. */
function flushEditor(key: HistoryKey) {
  window.clearTimeout(timers.get(key));
  timers.delete(key);
  const text = editors.find(([k]) => k === key)?.[1];
  if (text) void fileHistory.record(key, encoder.encode(text.get()));
}

/** Records every pending editor text, for example when focus leaves an editor. */
export function flushEditorHistory() {
  for (const key of [...timers.keys()]) flushEditor(key);
}

/**
 * Keeps revisions of the editor texts and of every project file: the current
 * content when first seen, then each change (identical content is skipped).
 */
export function startHistory(store: FileStore) {
  if (started) return;
  started = true;

  for (const [key, text] of editors) {
    void fileHistory.record(key, encoder.encode(text.get()));
    text.subscribe(() => {
      window.clearTimeout(timers.get(key));
      timers.set(key, window.setTimeout(() => flushEditor(key), idle));
    });
  }
  document.addEventListener('focusout', (event) => {
    if ((event.target as Element | null)?.closest?.('.cm-editor')) flushEditorHistory();
  });
  window.addEventListener('pagehide', flushEditorHistory);

  const seen = new Map<string, FileEntry>();
  const scan = () => {
    for (const entry of store.list()) {
      const before = seen.get(entry.path);
      if (before && before.modified === entry.modified && before.size === entry.size) continue;
      seen.set(entry.path, entry);
      void store.read(entry.path).then(
        (data) => fileHistory.record(fileKey(entry.path), data),
        () => undefined,
      );
    }
  };
  void store.ready.then(() => {
    scan();
    store.subscribe(scan);
  });
}

/** Puts back an editor's text or a file's content; the change is recorded as a revision of its own. */
export async function restoreRevision(store: FileStore, key: HistoryKey, data: Uint8Array) {
  const editor = editors.find(([k]) => k === key);
  if (editor) {
    editor[1].set(new TextDecoder().decode(data));
    flushEditor(key);
  } else {
    await store.write(key.slice('file:'.length), data);
  }
}
