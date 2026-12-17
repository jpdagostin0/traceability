import { StreamLanguage } from '@codemirror/language';
import { lua } from '@codemirror/legacy-modes/mode/lua';
import { stex } from '@codemirror/legacy-modes/mode/stex';

/** Lua 5.1 highlighting. */
export const luaLanguage = StreamLanguage.define(lua);

/** LaTeX highlighting. */
export const latexLanguage = StreamLanguage.define(stex);
