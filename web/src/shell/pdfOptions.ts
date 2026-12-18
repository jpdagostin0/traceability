import { useSyncExternalStore } from 'react';
import type { PdfOptions } from './pdf';

// Not persisted: every session starts without answers, so a student copy never
// picks up an answer key left on from an earlier export.
let options: PdfOptions = { answers: false };
const listeners = new Set<() => void>();

/** The options the next PDF export uses. */
export const pdfOptions = (): PdfOptions => options;

/** Turns the answer key of the PDF export on or off. */
export function setPdfAnswers(answers: boolean) {
  options = { ...options, answers };
  for (const listener of listeners) listener();
}

const subscribe = (listener: () => void) => {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
};

/** The PDF export options, re-rendering when they change. */
export const usePdfOptions = (): PdfOptions => useSyncExternalStore(subscribe, pdfOptions, pdfOptions);
