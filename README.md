# Traceability

A browser playground: write LaTeX and Lua on the left, see the compiled page
and a Bevy WebGPU render on the right. The Lua script defines a 3D model
parametrically, animates it along a timeline, and annotates its surface.

Live at <https://tr.jpld001.workers.dev>. See [docs/ERD.md](docs/ERD.md) for
the design.

## Textbooks

The **Textbooks** tab turns 3Blue1Brown's videos into textbook chapters, each
with its scene running live beside the text; any chapter opens in the
Playground as a project. Chapters live in [demos/](demos/README.md), one
folder each (`meta.json`, `chapter.tex`, `scene.lua`, extra files), and are
picked up by the build on their own. They adapt
[3b1b/videos](https://github.com/3b1b/videos) and are licensed
[CC BY-NC-SA 4.0](demos/LICENSE); the rest of the repository is MIT.

## Dyslexia-friendly font

The theme menu's **Dyslexia-friendly font** switch sets the typeset text (the
Compiled tile, textbook chapters, PDF export) in
[OpenDyslexic](https://github.com/antijingoist/opendyslexic) (OFL 1.1); math
keeps its own glyphs and code stays monospace. The font is downloaded only
once the switch is on.

## Embedding

Share > Embed copies an `<iframe>`, or a PreTeXt `<interactive>` with a
downloadable preview (SVG or PNG), that shows the project's Render view on
any page, with play, scrubber and an "Open in Traceability" link. Options
(autoplay, loop, controls, start time, theme, orbit, click-to-start) are URL
parameters of the `#/embed` route; see [docs/ERD.md](docs/ERD.md) section
12. By default an embed shows an SVG poster of its start time with a play
button and loads the 3D view only when clicked. Share links carry the theme
too, and optionally a start time (`t`).

Embeds are accessible: the iframe has a `title`, the scene's description
(`t.description` in `pipeline.conf`, editable in Share > Embed) is read by
screen readers, and the PreTeXt code carries it as `<description>` with
`<instructions>`. The focused render takes the keyboard (arrows orbit,
Shift+arrows pan, +/- zoom, 1-7 camera presets, Space, `,` `.` `[` `]` for
playback); the Keyboard button lists the keys.

Host pages can drive embeds through a postMessage API, or add the helper
script once before `</body>`:

```html
<script src="https://tr.jpld001.workers.dev/embed.js" defer></script>
<script>
  // Called with each embed's player once it is ready (or name a function in data-listeners).
  window.traceabilityListeners = function (player) {
    player.on('timeupdate', function (e) { console.log(player.id, e.time); });
    player.seek(2);
  };
</script>
```

It lazy-loads iframes given as `data-src`, pauses embeds scrolled out of
view, keeps `theme=auto` embeds in the page's light or dark mode (PreTeXt's
included), and `Traceability.get('my-iframe-id')` returns a player
(`play`, `pause`, `seek`, `setTheme`, `setCamera`, `setParam`, `getState`,
`on`).

WebGPU only works in secure contexts: the page embedding the iframe must be
served over https (or localhost), else the embed shows its poster with a
note saying so. Headless screenshot tools: launch Chromium with
`--enable-unsafe-webgpu --enable-unsafe-swiftshader
--use-webgpu-adapter=swiftshader` to render the 3D view in software.

## Build

Requires Rust with the `wasm32-unknown-unknown` target, `wasm-bindgen-cli`
0.2.130, [just](https://github.com/casey/just) and Node.js. With Nix,
`nix develop` provides all of them, plus flatc and the WASI SDK.

```sh
just tools      # flatc, WASI SDK, lua-language-server -> .tools/
just wasm       # both wasm stages -> web/src/wasm/
just dev        # dev server with the lua-language-server bridge
just check      # Rust tests, API docs check, web typecheck
just check-stills  # stills on software WebGPU, against a running dev server
just deploy     # static site -> Cloudflare (wrangler.jsonc)
```

`just --list` shows every recipe. `web/dist` from `just site` is a plain
static site and deploys as-is to Cloudflare Pages (`just deploy-pages`).
