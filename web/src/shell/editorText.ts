import { defaultLatex, defaultLua, storageKeys } from './defaults';
import { StoredText } from './storage';

/**
 * The editors' texts. Module-level so a shared project can replace them before
 * the playground renders and the Share button can read them from the top bar.
 */
export const editorText = {
  latex: new StoredText(storageKeys.latex, defaultLatex),
  lua: new StoredText(storageKeys.lua, defaultLua),
};
