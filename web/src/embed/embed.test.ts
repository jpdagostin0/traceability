import { describe, expect, it } from "vitest";
import { parseRoute } from "../shell/route";
import {
  defaultEmbedOptions,
  embedHash,
  parseEmbedOptions,
  type EmbedOptions,
} from "./options";
import {
  aspectHeight,
  embedInstructions,
  embedSnippet,
  embedUrl,
  hostScriptTag,
} from "./snippet";

const at = (href: string) => new URL(href) as unknown as Location;

describe("parseEmbedOptions", () => {
  it("defaults to autoplay, loop, controls and orbit on, start 0, the viewer theme", () => {
    expect(parseEmbedOptions("")).toEqual({
      autoplay: true,
      loop: true,
      controls: true,
      start: 0,
      theme: "auto",
      interactive: true,
      params: true,
      captions: true,
      launch: "click",
      description: "",
    });
  });

  it("reads flags in several spellings and ignores bad values", () => {
    expect(
      parseEmbedOptions("autoplay=false&loop=no&controls=1&interactive=yes")
    ).toMatchObject({
      autoplay: false,
      loop: false,
      controls: true,
      interactive: true,
    });
    expect(parseEmbedOptions("autoplay=maybe&t=-3&theme=solarized")).toEqual(
      defaultEmbedOptions
    );
    expect(parseEmbedOptions("t=abc").start).toBe(0);
    expect(parseEmbedOptions("t=1.25&theme=dark")).toMatchObject({
      start: 1.25,
      theme: "dark",
    });
  });

  it("starts on a click unless start=auto", () => {
    expect(parseEmbedOptions("start=auto").launch).toBe("auto");
    expect(parseEmbedOptions("start=click").launch).toBe("click");
    expect(parseEmbedOptions("start=later").launch).toBe("click");
  });
});

describe("embedHash", () => {
  it("writes the theme always, the rest only where it differs from the defaults", () => {
    expect(embedHash(defaultEmbedOptions)).toBe("#/embed?theme=auto");
    expect(embedHash({ ...defaultEmbedOptions, theme: "dark" })).toBe(
      "#/embed?theme=dark"
    );
    expect(
      embedHash({
        ...defaultEmbedOptions,
        loop: false,
        start: 1.5,
        theme: "light",
      })
    ).toBe("#/embed?loop=0&t=1.5&theme=light");
    expect(embedHash({ ...defaultEmbedOptions, params: false })).toBe(
      "#/embed?theme=auto&params=0"
    );
    expect(embedHash({ ...defaultEmbedOptions, launch: "auto" })).toBe(
      "#/embed?theme=auto&start=auto"
    );
    expect(
      embedHash({ ...defaultEmbedOptions, description: " A torus. " })
    ).toBe("#/embed?theme=auto&desc=A+torus.");
  });

  it("round-trips through the route", () => {
    const options: EmbedOptions = {
      autoplay: false,
      loop: false,
      controls: false,
      start: 3,
      theme: "dark",
      interactive: false,
      params: false,
      captions: false,
      launch: "auto",
      description: "A ring & its axis",
    };
    expect(parseRoute(embedHash(options))).toEqual({ page: "embed", options });
    expect(parseRoute(embedHash(defaultEmbedOptions))).toEqual({
      page: "embed",
      options: defaultEmbedOptions,
    });
    for (const theme of ["auto", "dark", "light"] as const) {
      expect(parseRoute(embedHash({ ...defaultEmbedOptions, theme }))).toEqual({
        page: "embed",
        options: { ...defaultEmbedOptions, theme },
      });
    }
  });
});

describe("embed snippet", () => {
  it("puts the share payload before the embed route, whatever page the menu is on", () => {
    const url = embedUrl(
      "AbC_-9",
      { ...defaultEmbedOptions, autoplay: false, theme: "light" },
      at("https://tr.example.dev/app/?x=1#/docs")
    );
    expect(url).toBe(
      "https://tr.example.dev/app/?s=AbC_-9#/embed?autoplay=0&theme=light"
    );
  });

  it("builds the iframe with escaped attributes and the scene's title", () => {
    const src = "https://tr.example.dev/?s=AbC#/embed?loop=0&t=2";
    expect(embedSnippet(src, 640, 360, 'Ring "R" & axis')).toBe(
      '<iframe src="https://tr.example.dev/?s=AbC#/embed?loop=0&amp;t=2" title="Ring &quot;R&quot; &amp; axis" width="640" height="360" style="border:0" allow="fullscreen" loading="lazy"></iframe>'
    );
    expect(embedSnippet(src, 640, 360)).toContain(
      'title="Traceability 3D scene"'
    );
  });

  it("tells how to use the embed, by its options", () => {
    const all = embedInstructions(defaultEmbedOptions).join(" ");
    expect(all).toContain("play button");
    expect(all).toContain("arrow keys turn the camera");
    expect(all).toContain("Space plays or pauses");
    const still = embedInstructions({
      ...defaultEmbedOptions,
      interactive: false,
      launch: "auto",
    }).join(" ");
    expect(still).not.toContain("play button");
    expect(still).not.toContain("arrow keys");
  });

  it("sizes the frame from the aspect presets", () => {
    expect(aspectHeight(640, "16:9")).toBe(360);
    expect(aspectHeight(640, "4:3")).toBe(480);
    expect(aspectHeight(500, "1:1")).toBe(500);
    expect(aspectHeight(1000, "16:9")).toBe(563);
  });
});

describe("hostScriptTag", () => {
  it("loads embed.js from the folder the app is served from", () => {
    expect(hostScriptTag(at("https://tr.example.dev/app/?s=x#/embed"))).toBe(
      '<script src="https://tr.example.dev/app/embed.js" defer></script>'
    );
  });
});
