/** The shape of web/src/generated/api.json, written by crates/docgen. */
export interface ApiDocs {
  /** One reference per language: the Lua scripting API and the Rust crates. */
  references: ApiReference[];
}

/** The reference of one language. */
export interface ApiReference {
  id: 'lua' | 'rust';
  title: string;
  /** Markdown. */
  summary: string;
  sections: ApiSection[];
}

/** A Lua module or class (`pipeline.timeline`, `Pass`) or a Rust crate. */
export interface ApiSection {
  id: string;
  title: string;
  /** Markdown. */
  summary: string;
  items: ApiItem[];
  /** lua-language-server operator annotations of a class, e.g. `add(Matrix): Matrix`. */
  operators?: string[];
}

/** What an entry documents. */
export type ApiItemKind = 'callback' | 'function' | 'method' | 'field' | 'struct' | 'enum' | 'trait' | 'type';

/** One documented entry. */
export interface ApiItem {
  /** Unique within the document; usable as a URL fragment. */
  id: string;
  /** `pass:surface`, `pipeline.timeline.track`, `Runtime::frame`. */
  name: string;
  kind: ApiItemKind;
  /** The full signature as written in source, e.g. `pass:surface(fn, opts)`. */
  signature: string;
  /** One line, plain text. */
  brief: string;
  /** Markdown body: everything after the brief, including examples. */
  description: string;
  params: ApiParam[];
  returns: ApiReturn[];
  source: { file: string; line: number };
}

/** A parameter of an entry. */
export interface ApiParam {
  name: string;
  type: string;
  optional: boolean;
  /** Markdown. */
  description: string;
}

/** A return value of an entry. */
export interface ApiReturn {
  type: string;
  /** Markdown. */
  description: string;
}
