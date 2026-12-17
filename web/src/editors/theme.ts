import { createTheme } from '@uiw/codemirror-themes';
import { tags as t } from '@lezer/highlight';
import type { Extension } from '@codemirror/state';
import { useTheme, type ColorMode, type Theme } from '../theme/colorMode';
import type { Palette } from '../theme/monokai';
import { chrome } from './chrome';
import { codeFont } from './font';

function monokai(mode: ColorMode, p: Palette): Extension {
  return [
    createTheme({
      theme: mode,
      settings: {
        background: p.background,
        foreground: p.foreground,
        caret: p.foreground,
        selection: p.selection,
        selectionMatch: `${p.selection}aa`,
        lineHighlight: p.lineHighlight,
        gutterBackground: p.surface,
        gutterForeground: p.muted,
        gutterActiveForeground: p.foreground,
        gutterBorder: p.border,
        fontFamily: codeFont,
        fontSize: '13px',
      },
      styles: [
        { tag: [t.comment, t.lineComment, t.blockComment], color: p.comment, fontStyle: 'italic' },
        { tag: [t.keyword, t.controlKeyword, t.operatorKeyword, t.operator], color: p.red },
        { tag: [t.string, t.special(t.string)], color: p.yellow },
        { tag: [t.number, t.bool, t.null, t.atom], color: p.purple },
        { tag: [t.standard(t.variableName), t.tagName], color: p.cyan },
        { tag: [t.typeName, t.className], color: p.cyan, fontStyle: 'italic' },
        { tag: [t.function(t.variableName), t.definition(t.variableName)], color: p.green },
        { tag: t.special(t.variableName), color: p.orange },
        { tag: [t.variableName, t.propertyName], color: p.foreground },
        { tag: [t.bracket, t.punctuation], color: p.muted },
        { tag: t.heading, color: p.green, fontWeight: 'bold' },
        { tag: t.emphasis, fontStyle: 'italic' },
        { tag: t.strong, fontWeight: 'bold' },
        { tag: t.link, color: p.cyan, textDecoration: 'underline' },
        { tag: t.invalid, color: p.red, textDecoration: `underline wavy ${p.red}` },
      ],
    }),
    chrome(mode, p),
  ];
}

const built = new Map<string, Extension>();

function editorTheme(theme: Theme): Extension {
  let extension = built.get(theme.id);
  if (!extension) {
    extension = monokai(theme.mode, theme.palette);
    built.set(theme.id, extension);
  }
  return extension;
}

/** The editor theme built from the active UI theme's palette. */
export function useEditorTheme(): Extension {
  return editorTheme(useTheme());
}
