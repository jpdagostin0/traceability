import { describe, expect, it } from "vitest";
import { defaultEmbedOptions } from "./options";
import { isXmlId, pretextSnippet, previewFileName, xmlIdFrom } from "./pretext";
import { embedUrl } from "./snippet";

const at = (href: string) => new URL(href) as unknown as Location;

describe("PreTeXt ids", () => {
  it("accept what PreTeXt takes as xml:id", () => {
    for (const id of ["torus", "Breathing-torus", "_x", "a.b_c-1", "fig.3"])
      expect(isXmlId(id), id).toBe(true);
  });

  it("refuse spaces, colons, leading digits and punctuation, and the empty id", () => {
    for (const id of [
      "",
      "two words",
      "a:b",
      "1torus",
      "-torus",
      ".torus",
      "é",
      "a/b",
      'a"b',
    ])
      expect(isXmlId(id), id).toBe(false);
  });

  it("come from the project title as a slug", () => {
    expect(xmlIdFrom("Breathing torus")).toBe("breathing-torus");
    expect(xmlIdFrom("  The Möbius strip: a tour!  ")).toBe(
      "the-m-bius-strip-a-tour"
    );
    expect(xmlIdFrom("3D waves")).toBe("tr-3d-waves");
    expect(xmlIdFrom("")).toBe("traceability");
    expect(xmlIdFrom(null)).toBe("traceability");
    for (const title of ["Breathing torus", "3D waves", "!!!", "a:b c"])
      expect(isXmlId(xmlIdFrom(title))).toBe(true);
  });
});

describe("PreTeXt snippet", () => {
  const src = embedUrl(
    "AbC",
    { ...defaultEmbedOptions, loop: false, start: 2, theme: "light" },
    at("https://tr.example.dev/")
  );

  const text = {
    title: "Breathing torus",
    description: "A torus whose tube swells & shrinks.",
    instructions: ["Drag to turn the camera.", "Space plays or pauses."],
  };

  it("is a server-iframe interactive with an escaped URL, the shape, the preview and its text", () => {
    expect(pretextSnippet("breathing-torus", src, "16:9", text)).toBe(
      [
        '<interactive xml:id="breathing-torus" iframe="https://tr.example.dev/?s=AbC#/embed?loop=0&amp;t=2&amp;theme=light" width="100%" aspect="16:9" preview="images/breathing-torus.png">',
        "  <shortdescription>Breathing torus</shortdescription>",
        "  <description>",
        "    <p>A torus whose tube swells &amp; shrinks.</p>",
        "  </description>",
        "  <instructions>",
        "    <p>Drag to turn the camera.</p>",
        "    <p>Space plays or pauses.</p>",
        "  </instructions>",
        "</interactive>",
      ].join("\n")
    );
    expect(pretextSnippet("x", src, "4:3", text)).toContain('aspect="4:3"');
  });

  it("leaves out an empty description and names an untitled scene", () => {
    const snippet = pretextSnippet("x", src, "1:1", {
      title: null,
      description: " ",
      instructions: [],
    });
    expect(snippet).not.toContain("<description>");
    expect(snippet).not.toContain("<instructions>");
    expect(snippet).toContain(
      "<shortdescription>Traceability 3D scene</shortdescription>"
    );
  });

  it("escapes the text for XML", () => {
    const snippet = pretextSnippet("x", src, "16:9", {
      title: "a < b",
      description: "x > 0 & y",
      instructions: [],
    });
    expect(snippet).toContain("<shortdescription>a &lt; b</shortdescription>");
    expect(snippet).toContain("<p>x &gt; 0 &amp; y</p>");
  });

  it("names the preview file and the snippet after the id", () => {
    for (const id of ["torus", "fig.3", "my_scene-2"]) {
      expect(previewFileName(id)).toBe(`${id}.png`);
      const snippet = pretextSnippet(id, src, "1:1", text);
      expect(snippet).toContain(`xml:id="${id}"`);
      expect(snippet).toContain(`preview="images/${previewFileName(id)}"`);
    }
  });
});
