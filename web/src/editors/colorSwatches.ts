import { colorTheme } from '@uiw/codemirror-extensions-color';
import type { Extension } from '@codemirror/state';
import { Decoration, EditorView, MatchDecorator, ViewPlugin, WidgetType, type DecorationSet, type ViewUpdate } from '@codemirror/view';

/**
 * How a colour is written in one language. `@uiw/codemirror-extensions-color`
 * finds colours through CSS syntax nodes (`ColorLiteral`, `rgb()` calls), which
 * Lua's and LaTeX's stream parsers never produce, and knows no `0xRRGGBB`; so
 * the literals are matched here and drawn with its widget styles.
 */
export interface ColorSyntax {
  /** Global regex; group `hex` holds the six hex digits. */
  pattern: RegExp;
  /** Writes `hex` (six lowercase digits) back in the matched literal's style. */
  write: (hex: string, matched: string) => string;
}

/** Keeps the case of the digits the user wrote. */
const sameCase = (hex: string, matched: string) => (/[A-F]/.test(matched) && !/[a-f]/.test(matched) ? hex.toUpperCase() : hex);

/** Lua: `0xa6e22e` integers and `'#a6e22e'` strings (a bare `#name` is the length operator). */
export const luaColors: ColorSyntax[] = [
  {
    pattern: /\b0[xX](?<hex>[0-9a-fA-F]{6})\b/g,
    write: (hex, matched) => `${matched.slice(0, 2)}${sameCase(hex, matched.slice(2))}`,
  },
  {
    pattern: /(?<=["'])#(?<hex>[0-9a-fA-F]{6})(?=["'])/g,
    write: (hex, matched) => `#${sameCase(hex, matched.slice(1))}`,
  },
];

/** LaTeX: xcolor's `{HTML}{A6E22E}` and `#a6e22e`. */
export const latexColors: ColorSyntax[] = [
  {
    pattern: /(?<=\{HTML\}\s*\{)(?<hex>[0-9a-fA-F]{6})(?=\})/g,
    write: (hex, matched) => sameCase(hex, matched),
  },
  {
    pattern: /#(?<hex>[0-9a-fA-F]{6})\b/g,
    write: (hex, matched) => `#${sameCase(hex, matched.slice(1))}`,
  },
];

class SwatchWidget extends WidgetType {
  constructor(
    readonly hex: string,
    readonly syntax: number,
  ) {
    super();
  }

  eq(other: SwatchWidget) {
    return other.hex === this.hex && other.syntax === this.syntax;
  }

  toDOM() {
    const wrapper = document.createElement('span');
    const picker = document.createElement('input');
    picker.type = 'color';
    picker.title = 'Pick a colour';
    picker.dataset.syntax = String(this.syntax);
    wrapper.appendChild(picker);
    this.updateDOM(wrapper);
    return wrapper;
  }

  /** Reuses the element, so an open native picker survives the edit it makes. */
  updateDOM(dom: HTMLElement) {
    const picker = dom.firstElementChild as HTMLInputElement;
    picker.value = `#${this.hex}`;
    // A title alone is not a form label for screen readers.
    picker.setAttribute('aria-label', `Colour #${this.hex}: pick another`);
    picker.dataset.syntax = String(this.syntax);
    dom.dataset.color = `#${this.hex}`;
    dom.style.backgroundColor = `#${this.hex}`;
    dom.className = 'cm-color-swatch';
    return true;
  }

  /** The picker's `input` events must reach the plugin's handler. */
  ignoreEvent() {
    return false;
  }
}

/** The literal of `syntax` that starts at `pos`, if it is still there. */
function literalAt(view: EditorView, syntax: ColorSyntax, pos: number) {
  const line = view.state.doc.lineAt(pos);
  for (const match of line.text.matchAll(new RegExp(syntax.pattern.source, syntax.pattern.flags))) {
    const from = line.from + match.index;
    if (from === pos) return { from, to: from + match[0].length, text: match[0] };
  }
  return null;
}

/** Swatches before colour literals; picking a colour rewrites the literal in its own notation. */
export function colorSwatches(syntaxes: ColorSyntax[]): Extension {
  const combined = new RegExp(syntaxes.map((s, i) => `(?<s${i}>${s.pattern.source.replaceAll('(?<hex>', `(?<h${i}>`)})`).join('|'), 'g');
  const decorator = new MatchDecorator({
    regexp: combined,
    // A widget is a point decoration, so it is added at the literal's start rather than over it.
    decorate: (add, from, _to, match) => {
      const index = syntaxes.findIndex((_, i) => match.groups?.[`s${i}`] !== undefined);
      const hex = match.groups![`h${index}`].toLowerCase();
      add(from, from, Decoration.widget({ widget: new SwatchWidget(hex, index), side: -1 }));
    },
  });

  const plugin = ViewPlugin.fromClass(
    class {
      decorations: DecorationSet;
      constructor(view: EditorView) {
        this.decorations = decorator.createDeco(view);
      }
      update(update: ViewUpdate) {
        this.decorations = decorator.updateDeco(update, this.decorations);
      }
    },
    {
      decorations: (plugin) => plugin.decorations,
      eventHandlers: {
        input(event, view) {
          const picker = event.target as HTMLInputElement;
          if (picker.type !== 'color' || !picker.parentElement?.classList.contains('cm-color-swatch')) return false;
          const syntax = syntaxes[Number(picker.dataset.syntax)];
          const literal = syntax && literalAt(view, syntax, view.posAtDOM(picker.parentElement));
          if (!literal) return false;
          const insert = syntax.write(picker.value.slice(1).toLowerCase(), literal.text);
          if (insert !== literal.text) {
            view.dispatch({ changes: { from: literal.from, to: literal.to, insert }, userEvent: 'input.color' });
          }
          return true;
        },
      },
    },
  );

  return [plugin, colorTheme];
}
