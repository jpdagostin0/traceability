import { describe, expect, it } from "vitest";
import { defaultEmbedOptions } from "../embed/options";
import { demosHref, parseRoute, seriesHref } from "./route";

describe("parseRoute", () => {
  it("reads the playground and docs routes", () => {
    expect(parseRoute("")).toEqual({ page: "playground" });
    expect(parseRoute("#/")).toEqual({ page: "playground" });
    expect(parseRoute("#/docs/Pass")).toEqual({ page: "docs", target: "Pass" });
  });

  it("reads the textbooks home, book and chapter routes", () => {
    expect(parseRoute("#/textbooks")).toEqual({
      page: "demos",
      series: null,
      chapter: null,
    });
    expect(parseRoute("#/textbooks/")).toEqual({
      page: "demos",
      series: null,
      chapter: null,
    });
    expect(parseRoute("#/textbooks/calculus")).toEqual({
      page: "demos",
      series: "calculus",
      chapter: null,
    });
    expect(parseRoute("#/textbooks/calculus/")).toEqual({
      page: "demos",
      series: "calculus",
      chapter: null,
    });
    expect(parseRoute("#/textbooks/calculus/02-derivative")).toEqual({
      page: "demos",
      series: "calculus",
      chapter: { series: "calculus", slug: "02-derivative" },
    });
    expect(parseRoute("#/textbooksx")).toEqual({ page: "playground" });
  });

  it("keeps the old #/demos addresses", () => {
    expect(parseRoute("#/demos")).toEqual({
      page: "demos",
      series: null,
      chapter: null,
    });
    expect(parseRoute("#/demos/linear-algebra")).toEqual({
      page: "demos",
      series: "linear-algebra",
      chapter: null,
    });
    expect(
      parseRoute("#/demos/linear-algebra/03-linear-transformations")
    ).toEqual({
      page: "demos",
      series: "linear-algebra",
      chapter: { series: "linear-algebra", slug: "03-linear-transformations" },
    });
  });

  it("reads the embed route and its options", () => {
    expect(parseRoute("#/embed")).toEqual({
      page: "embed",
      options: defaultEmbedOptions,
    });
    expect(parseRoute("#/embed/")).toEqual({
      page: "embed",
      options: defaultEmbedOptions,
    });
    expect(
      parseRoute(
        "#/embed?autoplay=0&loop=off&controls=false&t=2.5&theme=light&interactive=0&params=0&start=auto&desc=A%20ring"
      )
    ).toEqual({
      page: "embed",
      options: {
        autoplay: false,
        loop: false,
        controls: false,
        start: 2.5,
        theme: "light",
        interactive: false,
        params: false,
        captions: true,
        launch: "auto",
        description: "A ring",
      },
    });
    expect(parseRoute("#/embedded")).toEqual({ page: "playground" });
  });

  it("round-trips textbook links", () => {
    const chapter = { series: "calculus", slug: "01-the-essence" };
    expect(parseRoute(demosHref(chapter))).toEqual({
      page: "demos",
      series: "calculus",
      chapter,
    });
    expect(parseRoute(seriesHref("calculus"))).toEqual({
      page: "demos",
      series: "calculus",
      chapter: null,
    });
    expect(parseRoute(demosHref())).toEqual({
      page: "demos",
      series: null,
      chapter: null,
    });
  });
});
