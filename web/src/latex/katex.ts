import katex from 'katex';

/** KaTeX's HTML, or the message of the error that stopped it. */
export type Rendered = { html: string; error?: undefined } | { html?: undefined; error: string };

type Macros = Record<string, unknown>;

/** Renders TeX with KaTeX, returning the error message instead of throwing. */
export function renderTex(tex: string, display: boolean, macros: Macros = {}): Rendered {
  try {
    const html = katex.renderToString(tex, {
      displayMode: display,
      throwOnError: true,
      strict: 'ignore',
      trust: false,
      // A copy, because \gdef and friends write into the object.
      macros: { ...macros } as Record<string, string>,
    });
    return { html };
  } catch (error) {
    if (error instanceof katex.ParseError) return { error: error.rawMessage };
    return { error: error instanceof Error ? error.message : String(error) };
  }
}
