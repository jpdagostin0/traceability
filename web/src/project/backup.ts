import { del, get, set } from 'idb-keyval';
import type { ProjectFile } from '../engine/types';

/** The user's own work, kept while a shared project replaces it. */
export interface Backup {
  latex: string;
  lua: string;
  files: ProjectFile[];
  /** Identifies the shared project that replaced this work. */
  replacedBy: string;
}

const textKey = 'traceability.backup';
const filesKey = 'traceability.backup-files';

interface StoredBackup {
  latex: string;
  lua: string;
  replacedBy: string;
}

/** A short fingerprint of a share payload, so a reload of the same link keeps the first backup. */
export function fingerprint(payload: string): string {
  // FNV-1a: no secure context needed, unlike crypto.subtle.
  let hash = 0x811c9dc5;
  for (let i = 0; i < payload.length; i++) hash = Math.imul(hash ^ payload.charCodeAt(i), 0x01000193);
  return `${payload.length.toString(36)}-${(hash >>> 0).toString(36)}`;
}

function readText(): StoredBackup | null {
  try {
    const stored = JSON.parse(localStorage.getItem(textKey) ?? 'null') as StoredBackup | null;
    return stored && typeof stored.latex === 'string' && typeof stored.lua === 'string' ? stored : null;
  } catch {
    return null;
  }
}

/** Which shared project the stored backup was taken for, without loading its files. */
export function backupOwner(): string | null {
  return readText()?.replacedBy ?? null;
}

/** Keeps one backup: texts in localStorage, files in IndexedDB. */
export async function saveBackup(backup: Backup) {
  const { files, ...text } = backup;
  localStorage.setItem(textKey, JSON.stringify(text));
  try {
    await set(filesKey, files);
  } catch {
    // Without IndexedDB (private windows in some browsers) only the texts come back.
    await del(filesKey).catch(() => undefined);
  }
}

/** The stored backup, or null. */
export async function loadBackup(): Promise<Backup | null> {
  const text = readText();
  if (!text) return null;
  const files = (await get<ProjectFile[]>(filesKey).catch(() => undefined)) ?? [];
  return { ...text, files };
}

/** Deletes the stored backup. */
export async function clearBackup() {
  localStorage.removeItem(textKey);
  await del(filesKey).catch(() => undefined);
}
