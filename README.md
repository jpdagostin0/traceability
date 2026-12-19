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

## Narration

A project or chapter with a `narration.vtt` (WebVTT cues on the scene's
timeline, format in [demos/README.md](demos/README.md)) is narrated wherever
it plays: a voice reads each cue in step with the scene, holding the scene
when it needs longer, and the cue shows as a subtitle (CC button or C). The
cues are also in the page as a hidden transcript, so the browser's translator
translates the subtitles while the voice reads the English. Video export
mixes in the voice and the subtitles.

The voice runs in the browser: [Piper](https://github.com/rhasspy/piper)
`en_US-libritts_r-medium` ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/),
rhasspy/piper-voices, served by the site from `web/public/voices/`, which `web/scripts/voice.mjs` fills at build time, and cached on first use), on
ONNX Runtime Web (MIT) with WebGPU or WebAssembly, phonemes from
[phonemizer](https://github.com/xenova/phonemizer.js) (Apache-2.0), which bundles
espeak-ng (GPL-3.0); the worker is adapted from
[clowerweb/piper-tts-web-demo](https://github.com/clowerweb/piper-tts-web-demo).
The default voices' pitch is reshaped to sound closer to 3Blue1Brown's
narrator (Voice menu, "Grant-like pitch") with the
[WORLD](https://github.com/mmorise/World) vocoder (modified BSD, built from the
`rsworld-sys` crate, MIT) compiled to WebAssembly; its licence ships as `web/public/licenses/world.txt`.
Those components keep their own licences; the rest of the code is MIT.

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
(`play`, `pause`, `seek`, `setTheme`, `setCamera`, `setParam`,
`setCaptions`, `setVoice`, `getState`, `on`). The `captions=0` option starts
a narrated embed with its subtitles off.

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
just wasm       # the wasm modules -> web/src/wasm/
just dev        # dev server with the lua-language-server bridge
just check      # Rust tests, API docs check, web typecheck
just check-stills  # stills on software WebGPU, against a running dev server
just deploy     # static site -> Cloudflare (wrangler.jsonc)
```

`just --list` shows every recipe. `web/dist` from `just site` is a plain
static site and deploys as-is to Cloudflare Pages (`just deploy-pages`).
