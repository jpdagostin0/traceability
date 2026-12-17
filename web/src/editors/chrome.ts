import { EditorView } from '@codemirror/view';
import type { Extension } from '@codemirror/state';
import type { ColorMode } from '../theme/colorMode';
import type { Palette } from '../theme/monokai';
import { codeFont } from './font';

function svg(content: string, attrs = 'viewBox="0 0 40 40"'): string {
  return `url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" ${attrs}>${encodeURIComponent(content)}</svg>')`;
}

function underline(color: string): string {
  return svg(
    `<path d="m0 2.5 l2 -1.5 l1 0 l2 1.5 l1 0" stroke="${color}" fill="none" stroke-width=".7"/>`,
    'width="6" height="3"',
  );
}

/**
 * Styles for everything around the text: gutters, tooltips, the completion
 * popup, lint markers, panels and scrollbars. CodeMirror's defaults are light
 * grey boxes that clash with both palettes.
 */
export function chrome(mode: ColorMode, p: Palette): Extension {
  const severity = { error: p.red, warning: p.orange, info: p.cyan, hint: p.muted };
  const control = {
    backgroundColor: p.background,
    color: p.foreground,
    border: `1px solid ${p.border}`,
    borderRadius: '3px',
    font: 'inherit',
  };

  return EditorView.theme(
    {
      // Tooltips and panels live outside the scroller, so the font goes on the root.
      '&': { height: '100%', fontFamily: codeFont, colorScheme: mode },
      '&.cm-focused': { outline: 'none' },
      '.cm-scroller': {
        fontFamily: 'inherit',
        lineHeight: '1.55',
        overflow: 'auto',
        scrollbarColor: `${p.border} transparent`,
        scrollbarWidth: 'thin',
      },
      '.cm-gutters': { borderRight: `1px solid ${p.border}` },
      '.cm-activeLineGutter': { backgroundColor: p.lineHighlight },
      '.cm-foldPlaceholder': { backgroundColor: p.selection, border: 'none', color: p.foreground },
      '.cm-matchingBracket, &.cm-focused .cm-matchingBracket': {
        backgroundColor: 'transparent',
        outline: `1px solid ${p.muted}`,
        color: 'inherit',
      },
      '.cm-nonmatchingBracket, &.cm-focused .cm-nonmatchingBracket': {
        backgroundColor: `${p.red}40`,
        color: 'inherit',
      },
      '.cm-searchMatch': { backgroundColor: `${p.yellow}40`, outline: `1px solid ${p.yellow}80` },
      '.cm-searchMatch.cm-searchMatch-selected': { backgroundColor: `${p.orange}60` },
      '.cm-snippetField': { backgroundColor: `${p.selection}aa` },
      '.cm-snippetFieldPosition': { borderLeftColor: p.foreground },

      '.cm-tooltip': {
        backgroundColor: p.surface,
        color: p.foreground,
        border: `1px solid ${p.border}`,
        borderRadius: '4px',
        boxShadow: `0 4px 12px ${mode === 'dark' ? '#00000066' : '#00000022'}`,
        fontFamily: 'inherit',
        scrollbarColor: `${p.border} transparent`,
        scrollbarWidth: 'thin',
      },
      '.cm-tooltip .cm-tooltip-arrow:before': { borderTopColor: p.border, borderBottomColor: p.border },
      '.cm-tooltip .cm-tooltip-arrow:after': { borderTopColor: p.surface, borderBottomColor: p.surface },
      '.cm-tooltip.cm-tooltip-autocomplete > ul': { fontFamily: 'inherit', maxHeight: '16em' },
      '.cm-tooltip.cm-tooltip-autocomplete > ul > li': { padding: '1px 6px' },
      '.cm-tooltip.cm-tooltip-autocomplete > ul > li[aria-selected]': {
        backgroundColor: p.selection,
        color: p.foreground,
      },
      '.cm-completionMatchedText': { textDecoration: 'none', color: p.green, fontWeight: 'bold' },
      '.cm-completionDetail': { color: p.muted, fontStyle: 'normal', marginLeft: '1em' },
      '.cm-completionIcon': { opacity: '1', color: p.muted },
      '.cm-completionIcon-function, .cm-completionIcon-method': { color: p.green },
      '.cm-completionIcon-keyword': { color: p.red },
      '.cm-completionIcon-variable, .cm-completionIcon-property': { color: p.orange },
      '.cm-completionIcon-namespace, .cm-completionIcon-class, .cm-completionIcon-type': { color: p.cyan },
      '.cm-completionIcon-constant, .cm-completionIcon-enum': { color: p.purple },
      '.cm-completionIcon-snippet': { color: p.yellow },
      '.cm-completionIcon-snippet:after': { content: "'▸'" },
      '.cm-tooltip.cm-completionInfo': { padding: '4px 8px', maxWidth: '32em' },
      '.cm-completionInfo code, .cm-lsp-documentation code': { fontFamily: 'inherit', color: p.orange },
      '.cm-completionInfo pre, .cm-lsp-documentation pre': {
        fontFamily: 'inherit',
        whiteSpace: 'pre-wrap',
        margin: '4px 0',
        padding: '4px 6px',
        backgroundColor: p.background,
        borderRadius: '3px',
      },
      '.cm-completionInfo pre code, .cm-lsp-documentation pre code': { color: 'inherit' },
      '.cm-lsp-documentation hr': { borderColor: p.border, opacity: '1', margin: '4px 0' },
      '.cm-lsp-documentation a': { color: p.cyan },
      '.cm-tooltip-hover': { maxWidth: '40em', maxHeight: '20em', overflow: 'auto' },
      '.cm-lsp-signature-tooltip .cm-lsp-active-parameter': { color: p.orange },

      '.cm-diagnostic': { fontFamily: 'inherit' },
      '.cm-diagnostic-error': { borderLeftColor: severity.error },
      '.cm-diagnostic-warning': { borderLeftColor: severity.warning },
      '.cm-diagnostic-info': { borderLeftColor: severity.info },
      '.cm-diagnostic-hint': { borderLeftColor: severity.hint },
      '.cm-diagnosticSource': { color: p.muted, opacity: '1' },
      '.cm-lintRange-error': { backgroundImage: underline(severity.error) },
      '.cm-lintRange-warning': { backgroundImage: underline(severity.warning) },
      '.cm-lintRange-info': { backgroundImage: underline(severity.info) },
      '.cm-lintRange-hint': { backgroundImage: underline(severity.hint) },
      '.cm-lintRange-active': { backgroundColor: `${p.yellow}30` },
      '.cm-lint-marker-error': {
        content: svg(`<circle cx="20" cy="20" r="14" fill="${severity.error}"/>`),
      },
      '.cm-lint-marker-warning': {
        content: svg(`<path fill="${severity.warning}" stroke-linejoin="round" d="M20 6L36 34L4 34Z"/>`),
      },
      '.cm-lint-marker-info': {
        content: svg(`<rect x="7" y="7" width="26" height="26" rx="3" fill="${severity.info}"/>`),
      },

      '.cm-panels': { backgroundColor: p.surface, color: p.foreground },
      '.cm-panels.cm-panels-top': { borderBottom: `1px solid ${p.border}` },
      '.cm-panels.cm-panels-bottom': { borderTop: `1px solid ${p.border}` },
      '.cm-panel.cm-search': { padding: '4px 24px 4px 6px', fontFamily: 'inherit' },
      '.cm-panel.cm-search label': { color: p.muted, fontSize: '85%' },
      '.cm-panel.cm-search [name=close]': { color: p.muted },
      '.cm-panel.cm-panel-lint ul [aria-selected]': { backgroundColor: p.selection },
      '.cm-panel.cm-panel-lint ul:focus [aria-selected]': { backgroundColor: p.selection, color: p.foreground },
      '.cm-textfield': { ...control, padding: '1px 4px' },
      '.cm-textfield:focus': { outline: `1px solid ${p.cyan}` },
      '.cm-button': {
        ...control,
        backgroundImage: 'none',
        backgroundColor: p.surface,
        padding: '1px 8px',
      },
      '.cm-button:hover': { backgroundColor: p.selection },
      '.cm-button:active': { backgroundImage: 'none', backgroundColor: p.lineHighlight },
      'input[type=checkbox]': { accentColor: p.green },
      '.cm-dialog': { backgroundColor: p.surface, color: p.foreground },
    },
    { dark: mode === 'dark' },
  );
}
