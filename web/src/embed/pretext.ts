import { slug } from "../shell/format";
import {
  aspects,
  escapeAttribute,
  escapeText,
  fallbackFrameTitle,
  type Aspect,
} from "./snippet";

/**
 * An XML NCName as PreTeXt takes for `@xml:id`: a letter or underscore, then
 * letters, digits, `-`, `_` or `.`; no spaces or colons. (ASCII only: PreTeXt
 * also builds file names from it.)
 */
const xmlIdPattern = /^[A-Za-z_][A-Za-z0-9._-]*$/;

/** Used when a title gives nothing to slug. */
const fallbackId = "traceability";

/** Whether `id` can be a PreTeXt `@xml:id`. */
export function isXmlId(id: string): boolean {
  return xmlIdPattern.test(id);
}

/** A PreTeXt `@xml:id` from a title: its slug, prefixed when it would start with a digit. */
export function xmlIdFrom(title: string | null | undefined): string {
  const base = slug(title ?? "");
  if (!base) return fallbackId;
  return isXmlId(base) ? base : `tr-${base}`;
}

/** The preview image PreTeXt shows in print and PDF, as a file name in the book's images folder. */
export function previewFileName(id: string): string {
  return `${id}.png`;
}

/** What a PreTeXt interactive says about itself besides the frame. */
export interface PretextText {
  /** `<shortdescription>`: the scene's title. */
  title: string | null;
  /** `<description>`: what the scene shows; omitted when empty. */
  description: string;
  /** `<instructions>`: how to use the embed, one paragraph each. */
  instructions: string[];
}

const paragraphs = (lines: string[], indent: string) =>
  lines.map((line) => `${indent}<p>${escapeText(line)}</p>`).join("\n");

/**
 * The PreTeXt server-iframe interactive embedding `src`: full text width at
 * `aspect`, with `images/<id>.png` as its static preview, and the children
 * the schema gives interactives for accessibility (`<shortdescription>`,
 * `<description>`, `<instructions>`).
 */
export function pretextSnippet(
  id: string,
  src: string,
  aspect: Aspect,
  text: PretextText
): string {
  const [w, h] = aspects[aspect];
  const children = [
    `  <shortdescription>${escapeText(
      text.title?.trim() || fallbackFrameTitle
    )}</shortdescription>`,
  ];
  const description = text.description.trim();
  if (description)
    children.push(
      `  <description>\n${paragraphs([description], "    ")}\n  </description>`
    );
  if (text.instructions.length > 0)
    children.push(
      `  <instructions>\n${paragraphs(
        text.instructions,
        "    "
      )}\n  </instructions>`
    );
  return `<interactive xml:id="${id}" iframe="${escapeAttribute(
    src
  )}" width="100%" aspect="${w}:${h}" preview="images/${previewFileName(
    id
  )}">\n${children.join("\n")}\n</interactive>`;
}
