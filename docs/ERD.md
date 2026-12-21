# Traceability: engineering requirements

A browser playground with tiled panels. On the left you write; on the right you
see the result.

| | Left (source) | Right (output) |
|---|---|---|
| Top | LaTeX editor | **Compiled**: the typeset document (KaTeX, Computer Modern) |
| Bottom | Lua editor | **Render**: the Bevy WebGPU viewport |

A Lua 5.1 script defines a 3D model parametrically. The model changes along a
timeline, the app measures it (volume, area) at every frame, and annotations
rendered from HTML are drawn onto its surface.

## 1. Requirements

### Layout
- R1. Tiled, resizable panels (react-mosaic): LaTeX editor, Lua editor,
  Compiled (LaTeX output) and Render (viewport) by default, plus Console,
  Files and Timeline shown from the Windows menu. Layout survives a reload.
- R2. Top toolbar: **Playground**, **Docs**, **Textbooks** (section 11), **Code**
  (link to `https://github.com/jpdagostin0/traceability`), **Projects** (open,
  rename, delete; section 10), **Share** and a theme menu.
- R3. Bottom toolbar: a bar of drop-up menus (**Windows**, **File**,
  **Render**, **Compiled**, **LaTeX**, **Camera**, **Annotate**,
  **Stats/Timeline**; section 10), play/pause, time readout, the timeline
  scrubber, and the readouts Stats/Timeline turns on (measured volume and
  area with track values; frame stats).
- R4. Themes (Monokai Dark, Monokai Light) across Bootstrap, both editors,
  the typeset page, the viewport background and the docs. JetBrains Mono for
  UI and code, Computer Modern for the typeset page, or OpenDyslexic when the
  theme menu's dyslexia-friendly font switch is on (section 8). Square corners
  everywhere.

### LaTeX
- R5. CodeMirror editor with LaTeX highlighting and command completion.
- R6. Live typeset output: document structure (title, sections, lists,
  emphasis, equations, `align`) through unified-latex, math through KaTeX.
- R7. A default document that reads well: title block, numbered sections and
  equations, and an explanation of the default model.
- R8. Math macros bound to the running scene: `\ptime`, `\pvolume`, `\parea`
  and `\ptrack{name}` expand to the current values.

### Lua
- R9. CodeMirror editor with Lua highlighting, `@codemirror/autocomplete`
  completions for the pipeline API, and `@codemirror/lsp-client` connected to
  lua-language-server when the dev server provides it.
- R10. Scripts run on real Lua 5.1 (PUC-Rio, through mlua) compiled to wasm.
  Anything valid in 5.1 runs unchanged.
- R11. The script API is modelled on LÖVR: callbacks on a global table, a
  `conf` step, and a `pl` object (a `Pass`) that records what to draw (section 4).
- R12. Runtime errors show in the editor on the offending line and never take
  the page down. A runaway script can be stopped.
- R12a. A built-in `manim` library (`require 'manim'`, section 4) ports the
  manim animation library: scenes of mobjects and animations evaluated at any
  time, for turning 3Blue1Brown scenes into textbook figures.

### Model and timeline
- R13. The model is a set of parametric surfaces `(u, v) -> (x, y, z)`
  tessellated on a grid.
- R14. The timeline is random access: any time can be evaluated directly, so
  the scrubber can jump anywhere.
- R15. Scripts declare keyframed tracks (for example a target volume) and read
  them back while drawing.
- R16. The enclosed volume and the surface area are measured from the mesh for
  every frame, and sampled across the whole timeline for the scrubber.
- R17. Export of the current frame as Wavefront OBJ (positions, UVs, normals).
- R17a. Scenes declare parameters (`t.params`: numbers, booleans, choices)
  that the page shows as a Parameters panel over the render (Playground
  Render tile, Textbooks reader, embeds): sliders with a number field,
  checkboxes and choices, plus Reset. Changing one evaluates the frame
  again without reloading the script. The values travel with saved projects,
  `.trace` files, share links and embeds.
  The panel (`web/src/viewport/ParamsPanel.tsx`) is React DOM over the
  canvas rather than Bevy UI: native inputs are keyboard and screen-reader
  accessible, add nothing to the view wasm, work before the 3D view has
  loaded (or without WebGPU) and look the same on every page. It sits top
  left, collapses to its title, and shows only when the scene declares
  parameters; choices of up to four options are a button row, longer ones a
  drop-down; the number field snaps to the step when committed. Values ride
  inside the share payload (`Project.params`), not as URL parameters, so an
  embed's code holds the values set when it was made.

### Viewport and annotations
- R18. Bevy renders through WebGPU only. Without WebGPU the panel says so.
- R19. Orbit, pan and zoom camera. The Camera menu holds reset, front / side
  / top / isometric presets, fit, and "Add Position to Timeline", which
  writes the pose as a `t.camera` keyframe; the view follows those keyframes
  during playback and scrubbing. The drawing tools (Text, Draw, Label,
  Eraser, pen colour) are in the Annotate menu; the Render tile has no
  toolbars of its own.
- R19a. The render is keyboard operable and described wherever it appears
  (Playground Render tile, Textbooks reader, embeds; `web/src/viewport/access/`).
  The element holding the canvas is focusable (`tabindex=0`, a `--focus-ring`
  drawn inside it), `role="application"` named by the scene's title and
  described by its description (`t.description`, a chapter's
  `meta.json` `description`, or an embed's `desc`) and a one-line key
  summary; key actions are announced politely in a live region (time,
  playback, presets, tools), never per frame. Keys on the focused render
  (`renderKeys.ts`, a pure map from keys to engine calls): arrows orbit
  15 degrees (pan in scenes with `t.view.orbit = false`), Shift+arrows pan a
  tenth of the distance, `+`/`-`/PageUp/PageDown zoom by 1.25, Home/`0`
  reset, `1`-`7` front, side, top, isometric, back, left, bottom (2D scenes
  reset instead), Space play/pause, `,`/`.` step a frame, `[`/`]` seek a
  second, Esc leaves the view; in the playground D, L, T toggle the
  Draw/Label/Text tools, E erases annotations, and Esc first returns to
  orbiting. Handled keys are consumed, so the page-wide playback keys
  (`usePlaybackKeys`: Space, arrows step, Home/End) apply elsewhere. Camera
  keys go through `Engine.setCamera(pose, smooth)` / `setCameraView(view,
  smooth)`; with `prefers-reduced-motion` they jump instead of easing. A
  Keyboard button (Render tile bar, reader and embed control bars) opens the
  list.
- R20. An HTML layer covering the model's UV square is rasterised into the
  texture mapped on the model ("HTML texture"). It holds:
  - labels declared by the script (`pl:label`), typeset with KaTeX;
  - strokes declared by the script (`pl:stroke`);
  - freehand strokes and labels the user draws or places on the model, which
    are written into the script as `pl:stroke` / `pl:label` calls (section 6).
  The Text tool writes a `pl:callout` at the clicked world point instead and
  selects its text in the Lua editor for typing.
  Annotations live in UV space, so they follow the surface as it deforms.
- R20a. Callouts (`pl:callout`, automatic annotations) float beside the model
  as HTML over the canvas: camera-facing text joined by a leader line to a
  world-space anchor, nudged apart when they overlap.
- R20b. Hovering the model shows a tooltip: the shape's name and dimensions,
  the UV and world position, and the nearest label or callout, which is
  highlighted.
- R20c. World-space drawings: thick lines, filled polygons, dots, arrows and
  text with TeX, sized in world units, translucent where asked, and part of
  stills, PDF figures and video. `t.view = '2d'` gives a flat orthographic
  front view (pan and zoom, no orbit, no grid) with unlit colours painted in
  order, for diagrams; `t.view.background` replaces the theme background.

### Docs
- R21. The Docs page is generated: Doxygen comments in the Rust sources are
  converted with `doxygen-bindgen` into the Lua and Rust API reference.
- R22. The same data feeds editor completion and the lua-language-server
  definition file, so the three cannot drift apart.

### Embedded views and PDF
- R23. A `\pview` command in the LaTeX document shows the scene at a given
  time from a given camera, rendered live from the running script, as a
  figure image (section 9).
- R24. An "Embed view" button inserts a figure with a `\pview` holding the
  current time and camera at the LaTeX editor's cursor.
- R25. Clicking an embedded view moves the playhead and the viewport camera to
  it.
- R26. "Download PDF" saves the typeset document, embedded views included, as
  an A4 PDF file.

### Files, sharing and export
- R27. A Files panel imports files into the project (drag and drop or a file
  picker): images, data, Lua modules, TeX fragments. They live in a ZenFS file
  system on IndexedDB and survive reloads. Scripts read them with `require`
  and `pipeline.fs`; the document shows images with `\includegraphics`.
- R28. A reload starts with clean annotations. Opening a share link restores
  the shared project.
- R29. "Share" copies a link holding the whole project: LaTeX, Lua, files,
  annotations, time, camera and scene parameter values. The payload is a `schema/project.fbs`
  `Project`, Brotli-compressed, unpadded base64url, in the `s` query
  parameter. The panel shows the link, Copy, the files / annotations options
  and a plain warning for long links, no sizes. The link also carries the
  sharer's theme (`theme=dark|light`, shown without being stored) and, with
  "Start at", a `t` (seconds) the playground opens at, paused, over the
  payload's own time; both leave the address bar with the payload.
- R29a. File > Export downloads the same `Project` buffer, Brotli-compressed
  (the payload's bytes before base64url), as a `.trace` file; File > Import
  opens one through the share link's apply path, asking before discarding
  unsaved changes.
- R29b. Share > Embed gives the `<iframe>` code, or a PreTeXt
  `<interactive>`, for an embed of the project
  (`?s=<payload>#/embed?<options>`, section 12): only the Render view,
  annotations included, with a play / clock / scrubber overlay and an "Open
  in Traceability" link, at a chosen width and shape (16:9, 4:3, 1:1). Its
  options are autoplay, loop, controls, start time, theme, orbit and
  click-to-start; a preview (SVG or PNG) of the view at the start time can
  be downloaded. An embed never reads or writes the visitor's saved work,
  and other sites may frame the page.
- R29c. Scene posters: the scene at a time can be drawn as an SVG without
  the 3D view or a GPU (section 12, Posters), framed like the view. Embeds
  show one until clicked (default) and in place of a view that cannot run;
  Textbooks thumbnails use them without WebGPU.
- R29d. Embeds answer a versioned postMessage player API from their parent
  page, and `embed.js`, a script host pages add once, gives them lazy
  loading, pausing out of view, theme sync and GeoGebra-style listeners.
- R30. "Export PNG" saves the current view, annotations included.
- R31. The site is static: `npm run build` output deploys as-is to Cloudflare
  Pages or Workers static assets (every file under 25 MiB).
- R32. "Render video" renders the timeline as seen in the viewport to an MP4
  (H.264) or WebM (VP9) file in the browser, at a chosen range, frame rate
  (default 24 fps), resolution and quality, with or without annotations,
  showing progress and allowing cancel (section 9).

### Textbooks
- R33. A **Textbooks** page (`#/textbooks`; `#/demos` still opens it) lists textbook chapters adapted from
  3Blue1Brown's videos by series (Essence of Linear Algebra, Essence of
  Calculus, Multivariable Calculus), each card with a still of its scene,
  its number, title, summary, a draft label and the source it adapts.
- R34. A chapter (`#/demos/<series>/<slug>`) reads like a textbook: the
  typeset chapter beside its scene running live in the Render view, with play,
  time and scrubber; `\pview` figures jump the render to their view; the
  previous and next chapters are linked; an attribution footer names the
  video, the source scene files and the licence.
- R35. Reading a chapter never changes the playground's work (texts, files,
  annotations, view). "Open in Playground" replaces the work with the chapter
  as a new project, asking before discarding unsaved changes.
- R36. Chapters are folders under `demos/` (CC BY-NC-SA 4.0, separate from the
  MIT code), bundled into the static site; `cargo test` runs every scene and
  `npm test` checks every chapter's files and attribution.
- R37. Chapter exercises are WeBWorK problems (`problems/<name>.pg`, a subset
  of PG/PGML that a real WeBWorK server also accepts) placed with
  `\pgproblem{name}`: answer blanks with a live typeset preview, Check (per
  blank correct, incorrect, partial or the parse error), Show hint, Show
  answer and New version (new random numbers). The same works in the
  Playground from the project files. The PDF prints them as a hardcopy of
  the version on screen, optionally with an answer key at the end. Anything outside the subset is an error
  naming the line, and `npm test` runs every problem with many seeds.
- R38. Narrated scenes: a project file (or chapter file) `narration.vtt`
  holds WebVTT cues on the scene's timeline. Wherever the scene plays (the
  reader, the Playground's Render tile, embeds) a text-to-speech voice
  speaks each cue at its start time, in the browser, and the cue shows as a
  subtitle (on by default, CC button or C toggles it). The voice may speed
  up to 1.15x to fit a cue; if it still runs past the cue's end the scene
  holds there until it finishes. Seeking or pausing stops the voice. Every
  cue is also in the page as a visually hidden transcript, so the browser's
  translator translates it, and the subtitle shows the translated text while
  the voice speaks the English. A voice menu picks one of 8 curated voices (the first four closest to
  3Blue1Brown's narrator by speaker-embedding similarity; default 549)
  or any of the 904, the speed and voice on/off, stored per browser, and
  credits the voice (Piper libritts_r, CC BY 4.0). The voice model (78 MB,
  then cached) loads only when a narrated scene first plays with the voice
  on. Narrated chapters are marked on their cards, and the reader offers the
  transcript as a text download. Video export mixes the voice into the file,
  holds included, with the subtitles as a WebVTT track (and a `.vtt`
  download). `npm test` checks the format and `cargo test` that cues end
  within the scene.

## 2. Architecture

```
            ScriptRequest                    ViewCommand / Frame
  +--------+ ----------> +---------------+ ----------> +-------------+
  | React  |             | script worker |             |  Bevy view  |
  | engine | <---------- | Lua 5.1 wasm  |             |  WebGPU     |
  +--------+ ScriptResponse +------------+ <---------- +-------------+
       ^                                    ViewEvent         |
       |  HTML layer -> RGBA -> SetTexture -------------------+
```

Two wasm modules, one schema:

- **Script stage** (`crates/script`, runs in a Web Worker). Owns the Lua
  state. Turns a script and a time into a mesh, labels and measurements.
  Running in a worker keeps the UI responsive and lets the engine terminate
  a script that never returns.
- **View stage** (`crates/view`, main thread). A Bevy app drawing into a
  canvas. Receives frames and the annotation texture, reports pointer hits on
  the model in UV space.
- **Engine** (`web/src/engine`). TypeScript glue: owns the worker, the view,
  the playback clock and the annotation layer, and exposes one store to React.

Every message that crosses a wasm boundary is a FlatBuffer defined in
`schema/` (section 3). The `Frame` produced by the worker is passed to the
view as the same bytes, without re-encoding.

### Repository layout

```
schema/            FlatBuffers schemas (the contract)
crates/proto/      generated Rust bindings
crates/script/     script stage: Lua runtime, tessellation, measurements, OBJ
crates/view/       view stage: Bevy app
crates/docgen/     API reference generator (doxygen-bindgen)
lua/examples/      example scripts; default.lua is the playground default
lua/examples/manim/ manim library examples
lua/library/       lua-language-server definitions: pipeline.lua generated,
                   manim.lua written by hand
crates/script/lua/ built-in Lua modules (the manim library)
demos/             Demos chapters (CC BY-NC-SA 4.0; demos/README.md)
lua/.luarc.json    lua-language-server settings
justfile           build recipes (`just --list`)
web/               Vite + React app
  plugins/         Vite plugins (lua-language-server bridge)
  src/proto/       generated TypeScript bindings
  src/wasm/        wasm-bindgen output (not committed)
  src/generated/   generated API reference (api.json)
  src/engine/      engine, worker, WASI shim
  src/viewport/    viewport panel, annotation layer, HTML texture
  src/editors/     CodeMirror editors, completion, LSP client
  src/latex/       LaTeX to HTML typesetter
  src/webwork/     WeBWorK problems (`\pgproblem`): PG/PGML subset, checker
  src/files/       project files (ZenFS) and their history
  src/project/     share links, saved projects
  src/embed/       embed page (`#/embed`), its player API and Share > Embed
  src/poster/      SVG scene posters drawn without the view
  public/embed.js  host-page script for embeds (served as-is)
  src/video/       video export
  src/docs/        Docs page
  src/demos/       Demos page: gallery, chapter reader, thumbnails
  src/theme/       Monokai palettes, themes
  src/styles/      app CSS
  src/shell/       bars and menus, mosaic layout, tiles, timeline, PDF export
```

### Build

| Command | Result |
|---|---|
| `just tools` | flatc, WASI SDK and lua-language-server in `.tools/` |
| `just proto` | regenerates `crates/proto/src/generated`, `web/src/proto` |
| `just wasm [dev\|release]`, `just wasm-script`, `just wasm-view`, `just wasm-voice` | `web/src/wasm/{script,view,voice}` |
| `just docs` | `web/src/generated/api.json`, `lua/library/pipeline.lua` |
| `cargo run --release -p pipeline-script --example bench [script]` | Evaluate timings of a script |
| `just dev` | dev server with the lua-language-server bridge |
| `just check` | `cargo test`, `just docs --check`, web typecheck |
| `just site` / `just deploy` | release static site in `web/dist` / deployed to Cloudflare |
| `npm run dev` / `npm run build` (in `web/`) | dev server / static site in `web/dist` |

Generated bindings and the API reference are committed, so the web app builds
with only the wasm packages missing.

The script stage links Lua (C) against WASI libc while targeting
`wasm32-unknown-unknown`: `just wasm-script` points `cc` at the WASI SDK and adds
the libc link flags, Rust allocates through libc (`allocator.rs`), and the
browser provides the WASI imports through `@bjorn3/browser_wasi_shim`
(`web/src/engine/wasi.ts`, aliased as `wasi_snapshot_preview1`). After
instantiating the module the worker must set `wasi.inst = { exports }` so the
shim can reach linear memory. Lua errors unwind with wasm exceptions.

The narration voice's pitch reshaping (`crates/voice`, `pipeline-voice`) is
built the same way by `just wasm-voice`: `rsworld-sys` compiles the WORLD
vocoder (C++) with the WASI SDK's clang++, linked against WASI libc and the
no-exceptions libc++abi (`lib/wasm32-wasip1/noeh`); `allocator.rs` routes Rust
allocations through libc as in the script stage. The Piper worker loads it
and sets `wasi.inst` likewise.

## 3. Wire contract

`schema/script.fbs` and `schema/view.fbs` are the source of truth; read them
alongside this section.

### Script stage

wasm-bindgen surface:

```ts
class ScriptHost {
  constructor();
  handle(request: Uint8Array): Uint8Array; // ScriptRequest -> ScriptResponse
}
```

The worker protocol is the same bytes: `postMessage(Uint8Array)` in, one
`postMessage(Uint8Array)` out per request, matched by `id`. Before the first
response the worker posts the string `"ready"`.

| Request | Response | Notes |
|---|---|---|
| `LoadScript` | `ScriptInfo` | New Lua state; runs the chunk, `conf`, `load`; carries tracks and `t.camera` keyframes |
| `Evaluate` | `Frame` | `update(time)`, `draw(pl)`, `annotate(pl)`, automatic annotations |
| `SampleTimeline` | `TimelineSamples` | `samples` evenly spaced times, ends included |
| `ExportObj` | `ObjFile` | Same evaluation as `Evaluate` |

`ScriptInfo.description` carries `t.description` (empty when unset), the
render's text alternative. `ScriptInfo.params` lists the `t.params` declarations (`Param`: name, label,
kind, range and step or choices, default). `Evaluate`, `SampleTimeline` and
`ExportObj` carry the page's values as `params: [ParamValue]` (name, kind and
the matching `number`, `flag` or `choice`); the stage keeps no parameter
state between requests, so a restarted worker, stills and the volume graph
all use the values they are sent. Values of the wrong kind, unknown choices
and unknown names fall back to the defaults; numbers are clamped and snapped
to the step.

Any request can be answered with `ScriptError`. `logs` carries what the script
printed while the request ran.

A `Frame` carries two meshes: `mesh`, the model (surfaces and solids: picked,
measured, textured with the annotations, exported to OBJ), and `drawing`
(lines, polygons, dots, arrows and text from `pl:line` and friends: none of
that, UVs all zero). `Frame.view` is `t.view`, so the view and stills render
every frame the way its script asks.

`pl:text` needs TeX outlines while Lua runs, synchronously: the worker puts a
MathJax 4 typesetter (`web/src/engine/tex.ts`, SVG output with the New
Computer Modern font) on its global scope as `pipelineTex`, and the script
stage calls `pipelineTex.toPaths(tex)` through a wasm-bindgen import
(`crates/script/src/host.rs`). It answers one line per glyph or rule, an SVG
matrix into em units (y up, baseline at 0), a tab and the path data; lyon
fills them with the non-zero rule and the shapes are cached per text. MathJax
loads rarer glyph ranges on demand; the worker preloads the usual ones
(double-struck, calligraphic, script, fraktur, arrows, symbols, accents)
before it reports ready, and a text that hits another range is drawn once
its glyphs arrived, at the next evaluation. Outside the browser (`cargo
test`) there is no renderer: text measures by an estimate and draws nothing.

### View stage

wasm-bindgen surface:

```ts
function run(canvas: string, onEvent: (event: Uint8Array) => void, lowPower: boolean): void;
function frame(response: Uint8Array): void;  // ScriptResponse holding a Frame
function command(command: Uint8Array): void; // ViewCommand
function render_scale(scale: number): void;  // canvas pixels / host device pixels (<= 1)
```

GPU use (`web/src/engine/gpu.ts`): the view and the narration voice ask for
the `low-power` adapter (the integrated GPU on hybrid laptops; `?gpu=high-performance`
or localStorage `traceability.gpu` switch). The view renders at most 1.5
device pixels per CSS pixel and 3 Mpx (`?dpr=<n>` overrides): `ViewHost`
puts the canvas in a box shrunk by that scale and CSS-scaled back up, and
the view scales mouse orbit/pan sensitivity by it. Playback asks for at most
60 frames a second, 30 on battery (`?fps=<n>`). A frame showing the same
picture as the one before (same meshes, view options and keyframed camera)
does not wake the view. With readback presentation, a frame is not sent
while the one rendered before still waits for its copy (`Presenter.backlogged`),
and frames for a stage that is off screen or in a hidden tab wait until it
shows again.

- `SetCamera` moves the interactive camera, at once or, with `smooth`,
  easing there the short way round (keyboard moves); the view answers every settled
  camera movement (user drags, `ResetCamera`, `SetCamera`) with
  `CameraChanged`, and sends one right after `ViewReady`.
- `RenderStill` renders `frame` from `camera` into an off-screen target of
  `width` x `height` with the current texture, theme and lighting, and answers
  with `Still`. The interactive view does not change. Stills are rendered one
  at a time, in order.
- `SetTexture` replaces the annotation texture: the base colour texture of the
  model, sampled with the mesh UVs. It multiplies the vertex colours.
- `SetTool` selects what pointer input does. In `Orbit` the camera owns the
  pointer. In `Draw` and `Label` the primary button reports `Pick` events and
  the camera keeps the other buttons and the wheel. The page's Text tool
  sends `Label` and uses `Pick.position`.
- `Pick.uv` is interpolated from the hit triangle; `Pick.triangle` is its index
  in the frame mesh (`Frame.shapes` maps it to a shape). `hit = false` means
  the ray missed (reported for `Move` and `Up` so strokes can end).
- With no button held the view sends `Hover` picks whenever the pointer
  moves, in every tool, and one `hit = false` pick when it leaves the model.
- `ResetCamera` eases to frame the model: from `angles` (yaw, pitch) when
  given, else from the default three-quarter view, or from the current angle
  with `keep_angles` ("fit"); `instant` jumps there (reduced motion).
- `CameraMoved` (pose, vertical field of view, `orthographic`) is sent for
  every rendered frame in which the camera moved, so overlays (callouts) can
  follow it.
- Frames are drawn as up to six meshes (`crates/view/src/parts.rs`): model,
  lit drawing and unlit drawing (`Mesh.unlit` ranges), each split into
  opaque triangles and translucent ones (any vertex alpha below 1), the
  translucent ones alpha-blended without depth writes. In lit views the
  translucent model triangles are sorted back to front for the camera the
  frame is shown (or a still rendered) from, so translucent surfaces show
  the surfaces and folds behind them, like manim's depth-sorted 3D
  drawing. Unlit drawings in lit
  views get the colours tone mapping (Khronos PBR Neutral) turns back into
  theirs, as far as it can: saturated colours top out a little darker. Drawings use untextured materials with a depth bias, so a line on a
  surface wins over it. Flat shading (`t.view.shading = 'flat'`) blends
  everything, unlit and in index order: later triangles paint over earlier
  ones as in a 2D canvas, with tone mapping off so colours stay exact.
- `t.view` (`crates/view/src/style.rs`) switches the camera projection: an
  orthographic camera shows `2 radius tan(fov / 2)` from top to bottom (the
  orbit camera sets its scale to the radius), what the perspective camera
  shows at its focus, so the same pose frames the same. `orbit = false` turns
  orbiting off (pan and zoom stay) and, without camera keys, faces the camera
  down `-z`. `grid` hides the ground grid; `background` replaces the theme's
  clear colour. `frameAspect` (width / height) widens the field of view on a
  canvas narrower than it, so a frame of that shape stays whole (the page
  overlay projects with the field of view the view reports). Stills read the
  same options from their frame.

### Engine (TypeScript)

`web/src/engine/types.ts` defines `Engine` and `EngineState`; React reads them
through `useEngine()` and `useEngineState(select)`. The UI talks to nothing
else. Behaviour the UI relies on:

- `setSource` loads the script, then requests the frame at the current time
  and a `SampleTimeline`. On error `state.problem` is set and the last good
  frame stays on screen.
- While playing, the engine advances `time` from `requestAnimationFrame`,
  wraps or stops at `duration` according to `looping` (or `setLoop(loop)`,
  which embeds use to override it; `null` follows the script again), and
  never queues more than one `Evaluate`: a newer time replaces a pending one.
- The engine owns the canvas element; `mount(host)` moves it into a panel so
  the Bevy app survives layout changes and page switches.
- `setAnnotationSink(sink)`: finished strokes, placed labels and Text-tool
  callouts go to `sink` as Lua lines (`{ kind: 'add', select? }`; `select`
  is the text to select for typing); `clearAnnotations()` sends
  `{ kind: 'clear' }`, which removes the `pl:stroke`, `pl:label` and
  `pl:callout` lines of `pipeline.annotate`. The viewport connects it to the Lua editor. Without a
  sink, or when it returns false, they stay session annotations
  (`getAnnotations`, still carried by share links).
- Camera keyframes (`ScriptInfo.camera`, from `t.camera`): the script stage
  puts the pose for each frame's time in `Frame.camera`
  (`crates/script/src/camera_path.rs`): a cubic Hermite spline through every
  key with Catmull-Rom tangents on yaw, pitch, radius and focus, zero
  tangents at the end keys (easing in and out), yaw the short way round, end
  poses held outside the keys. The view moves the camera there whenever a
  frame's time differs from the last one's and no pointer button holds the
  camera, so playback and scrubbing follow the path while a reload at the
  same time leaves an orbited camera alone; it reports the pose back as
  `CameraChanged`. Sending `SetCamera` from the playback tick stalled the
  view's rendering, which is why the path travels with the frames.
  `web/src/engine/cameraPath.ts` mirrors the spline for stills and video
  (`keyframedCamera(time)`).
- `state.frameTime` is the script time of the last frame on screen, for the
  frame stats.
- `hold(at)`: while playing, the clock stops when it reaches `at` (at once
  when already past it) with `playing` still true and `state.held` set,
  until `hold(null)`, `seek` or `pause`. The narration holds the scene with
  it while a voice runs past its cue (section 9, Narration).
- `state.narration` is the text of the files' `narration.vtt` (from
  `setFiles`), or null; whatever scene the engine shows (playground, leased
  chapter, embed) brings its own.
- Scene parameters: `setParam(name, value)` and `setParams(values)` (`{}`
  resets) keep the values set on the page by name, also across reloads of the
  script; `state.params` holds what they give the loaded script's
  `info.params` (`engine/params.ts` `resolveParams`, the same clamping and
  snapping as the stage), and `getParams()` returns both. A change bumps
  `sceneRevision`, requests the frame at the current time and, 250 ms after
  the last change, the timeline samples. The engine lease saves and restores
  the playground's values, and every leased scene starts from its defaults.

## 4. Lua API

A script is a Lua 5.1 chunk. It talks to the pipeline through the global table
`pipeline`, the way a LÖVR project talks to `lovr`.

```lua
function pipeline.conf(t)
  t.title = 'Breathing torus'
  t.timeline.duration = 8
end

function pipeline.load()
  volume = pipeline.timeline.track('volume', {
    { 0, 1.5 }, { 4, 4.0, 'smooth' }, { 8, 1.5, 'smooth' },
  }, { unit = 'u³' })
end

function pipeline.draw(pl)
  local R = 1.2
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))
  pl:setColor(0xa6e22e)
  pl:torus(0, 0, 0, R, r)
  pl:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
end
```

### Callbacks

| Callback | When |
|---|---|
| `pipeline.conf(t)` | Once, before anything else. Fill in the config table. |
| `pipeline.load()` | Once, after `conf`. Declare tracks, precompute. |
| `pipeline.update(time)` | Before each `draw`. `time` in seconds. |
| `pipeline.draw(pl)` | Once per evaluated frame. Required. |
| `pipeline.annotate(pl)` | After `draw`, with the transform and colour reset. Optional; the viewport writes into it. |

Frames are evaluated in any order, so `update` and `draw` must depend only on
the time, not on how many times they have run.

Config table defaults:

```lua
t.title = 'Untitled'
t.description = ''            -- what the render shows, for screen readers and embeds
t.timeline.duration = 10      -- seconds
t.timeline.fps = 30
t.timeline.loop = true
t.surface.segments = { 64, 32 } -- default tessellation (u, v)
t.annotations.auto = false    -- automatic callouts every frame
t.annotations.limit = 6       -- most shapes labelled, largest first
t.annotations.volume = true   -- also a callout with the total volume
t.annotations.bounds = false  -- add bounding box sizes
t.annotations.unit = ''       -- '' = first track's unit without ²/³
t.camera = {}                 -- camera keyframes, see below
t.view = { projection = 'perspective', orbit = true, grid = true, shading = 'lit' }
-- t.view = '2d': orthographic, no orbit, no grid, flat shading
-- t.view.background = 0x000000 replaces the theme background
```

`t.params` declares scene parameters, one table per parameter in the order
the Parameters panel lists them, the name first (Lua tables keep no key
order, so this list is the only form):

```lua
t.params = {
  { 'R', label = 'Ring radius', min = 0.6, max = 2, step = 0.05, default = 1.2 },
  { 'formulas', label = 'Formulas', default = true },              -- checkbox
  { 'color', choices = { 'green', 'blue', 'orange' }, default = 'green' },
}
```

A table with `choices` is a choice (`default` one of them, the first when
missing), one with a boolean `default` a checkbox, anything else a number
needing `min` < `max` (`step` a hundredth of the range and `default` `min`
when missing). Scripts read `pipeline.params.R` in `update`, `draw` and
`annotate`, every frame; `pipeline.load` sees the defaults. Bad
declarations are reported like other config errors
(`t.params[1] ('R').max must be greater than min, got 0 and 1`).

`t.camera` lists camera poses pinned at times, one table per keyframe:
`{ time = 1.5, focus = { 0, 0, 0 }, yaw = 0.6, pitch = 0.45, radius = 6 }`
(`focus` optional, `pitch` within plus or minus pi/2, `radius` positive). They
are validated and sorted by time when `pipeline.conf` returns; errors in any
config field are reported on the line of `function pipeline.conf`, since the
table is read after the function has run. Camera > Add Position to Timeline
writes the current pose at the current time into this list, one keyframe per
line, replacing one at the same time (to 1 ms) and keeping the list sorted;
it creates the list, or `pipeline.conf` itself, when missing.

The default script turns `t.annotations.auto` on, so a new project shows its
dimensions without writing any annotation; it stays off for scripts that do
not ask for it.

### `pipeline.timeline`

| Function | Returns |
|---|---|
| `getTime()` | Current time in seconds |
| `getDuration()` | Timeline length in seconds |
| `getProgress()` | `time / duration`, 0 to 1 |
| `track(name, keyframes, opts)` | A `Track`. `keyframes` is a list of `{ time, value, easing }`; `opts.unit` is a display string |
| `get(name, time)` | Value of a track; `time` defaults to the current time |

`Track` methods: `track:get(time)`, `track:getName()`.

Easing names describe how a keyframe is approached from the previous one:
`'linear'` (default), `'step'`, `'smooth'`, `'in'`, `'out'`. Before the first
and after the last keyframe the track holds its end value.

### `pipeline.math`

`lerp(a, b, t)`, `clamp(x, lo, hi)`, `smoothstep(lo, hi, x)`,
`remap(x, a, b, c, d)`.

### `pipeline.fs` and `require`

Uploaded project files are read-only to scripts.

| Function | Returns |
|---|---|
| `pipeline.fs.read(path)` | The file's contents as a string; errors when missing |
| `pipeline.fs.exists(path)` | Whether the file exists |
| `pipeline.fs.list(dir)` | Sorted paths of the files under `dir` (default: all) |

`require 'a.b'` loads `a/b.lua` or `a/b/init.lua` from the project files,
once per script load, like Lua 5.1's `require` with a single loader. A module
the project does not have comes from the built-in modules
(`crates/script/src/api/builtin.rs`, sources in `crates/script/lua/`): today
`manim` and its parts `manim.*`. Project files come first, so a project can
carry a modified copy of a built-in module under the same name.

### `pipeline.text`

`pipeline.text.measure(text, size)` returns the width and height of the text
`pl:text` would draw at `size` (one em in world units, 0.5 by default), for
layouts computed before drawing.

### `mat` and `Matrix`

A global `mat` module brings dense real matrices with MATLAB semantics,
backed by faer (`crates/script/src/api/mat/`). A `Matrix` is a userdata
holding a column-major `faer::Mat<f64>`; every `mat` function taking a
matrix first is also a method (`A:inv()` is `mat.inv(A)`), and anywhere a
matrix is expected a number or a table of rows works too.

- Construction: `mat{{1, 2}, {3, 4}}` (= `mat.new`; a flat list is a column,
  tables of matrices concatenate blocks), `zeros ones eye rand randn diag
  linspace range/colon repmat reshape horzcat vertcat meshgrid magic
  fromPoints copy`. `rand`/`randn` are seeded identically on every load;
  `mat.seed(n)` reseeds.
- Indexing (1-based): `A:get(i, j)`, `A(i, j)`, `A[k]` (column-major),
  `A:set`, `A[k] = x`, `A:row(i)`, `A:col(j)`, `A:sub(rows, cols)` /
  `A(rows, cols)` with numbers, lists, vectors or `':'`, `A:setsub`, `size
  rows cols numel length isempty totable tolist points`, `A.T`.
- Operators: `+`, `-` and `%` broadcast scalars and singleton dimensions, `*` is
  the matrix product, `A / B` solves `A * inv(B)`, `A ^ k` is the matrix
  power, `==` compares exactly (`A:equals(B, tol)` with a tolerance). The
  element-wise forms are `emul ediv epow mod rem atan2 map` and the scalar
  functions `abs sqrt exp log log2 log10 sin cos tan asin acos atan sinh
  cosh tanh floor ceil round fix sign`.
- Reductions along `dim` (1 = down the columns by default, the first
  non-singleton for vectors, which reduce to a number): `sum prod mean
  median std var min max` (with indices), `cumsum cumprod any all`, plus
  `norm dot cross trace det rank cond`.
- Linear algebra: `solve`/`mldivide` (LU; least squares by column-pivoted
  QR for tall systems, minimum norm for wide ones), `inv pinv lu qr chol svd
  eig null orth expm kron`. `eig` of a symmetric matrix returns real
  eigenvalues (ascending) and orthonormal eigenvectors; otherwise it returns
  the real and imaginary parts of the eigenvalues and eigenvectors as four
  matrices.
- Utilities: `find sort unique fliplr flipud circshift trapz cumtrapz diff
  interp1 polyfit polyval roots` (companion matrix eigenvalues, real and
  imaginary parts).
- `tostring(A)` prints like MATLAB's `format short`: aligned columns,
  integers without decimals, a common `1.0e+05 *` factor for very large or
  small values, and corners only for matrices over 20x10.
- `mat.globals()` copies the functions into globals (`magic(4)`, `inv(A)`)
  without replacing existing ones; off by default.

Errors name the function and the sizes involved
(`mat.mul: inner dimensions 3x2 and 3x2 do not agree`). Allocations count
against no Lua memory limit, so constructors cap a matrix at 2^24 elements.
faer runs single-threaded; its wasm build carries SIMD128 code paths that
stay disabled at run time, so `just wasm-opt` enables SIMD validation.

### `Pass`

| Method | Effect |
|---|---|
| `pl:setColor(r, g, b, a)` / `pl:setColor(hex)` | Colour of what follows; components 0 to 1, or `0xRRGGBB` |
| `pl:push()` / `pl:pop()` | Save / restore the transform |
| `pl:origin()` | Reset the transform |
| `pl:translate(x, y, z)` | |
| `pl:rotate(angle, ax, ay, az)` | Radians about an axis |
| `pl:scale(x, y, z)` | `y` and `z` default to `x` |
| `pl:transform(M)` | Compose a 4x4 (column vectors, translation in the last column) or 3x3 matrix |
| `pl:surface(fn, opts)` | Tessellate `fn(u, v) -> x, y, z` |
| `pl:sphere(x, y, z, radius)` | |
| `pl:torus(x, y, z, radius, thickness)` | Ring radius and tube radius |
| `pl:cube(x, y, z, size)` | Centred, axis-aligned |
| `pl:box(x, y, z, width, height, depth)` | Centred, axis-aligned |
| `pl:cylinder(x, y, z, radius, height)` | Centred, closed, along y |
| `pl:cone(x, y, z, radius, height)` | Base centre at `x, y, z`, apex up |
| `pl:capsule(x, y, z, radius, length)` | `length` between the cap centres |
| `pl:plane(x, y, z, width, depth)` | Flat, in xz, facing up; no volume |
| `pl:rect(x, y, z, width, height)` | Flat, in xy, facing +z; no volume |
| `pl:label(u, v, text, opts)` | Annotation at a UV position; `$...$` is typeset as TeX |
| `pl:stroke(points, opts)` | Freehand line `{ u1, v1, u2, v2, ... }` in UV space |
| `pl:callout(x, y, z, text, opts)` | Floating label with a leader line to a world point |
| `pl:autoAnnotate(opts)` | Callouts with each shape's name and dimensions, and the volume |
| `pl:line(x1, y1, z1, x2, y2, z2, opts)` | Thick line in world space |
| `pl:polyline(points, opts)` | Thick line through points (`closed` joins the ends) |
| `pl:polygon(points, opts)` | Filled polygon (non-zero rule), optional outline |
| `pl:dot(x, y, z, opts)` | Disc facing the camera (2D) or ball (3D) |
| `pl:arrow(x1, y1, z1, x2, y2, z2, opts)` | Shaft and tip; the tip ends at the second point |
| `pl:text(x, y, z, text, opts)` | Text with `$...$` TeX as filled glyphs in world space; `\color` and `\textcolor` colour parts |
| `pl:clip(x0, y0, x1, y1)` | Clips later drawings to a rectangle in the transform's xy plane until `pl:pop` |

Every shape takes a trailing `opts` table with `name` (shown on hover and in
automatic annotations). Solids are built from patches with analytic normals,
so edges stay sharp; their UVs follow a lathe-like layout: `u` runs around the
y axis (to the right seen from outside), `v` from the top down over the top
cap / face, the sides and the bottom, each piece taking a band in proportion
to its profile length, so labels read the right way round from outside.

`pl:label` options: `color`. `pl:stroke` options: `color` (`0xRRGGBB` or
`'#rrggbb'`, pink by default) and `width` (texture pixels, 8). `pl:callout`
options: `offset = { dx, dy, dz }` (world units; without it the text sits up
and right of the anchor on screen) and `color`. `pl:autoAnnotate` takes the
`t.annotations` fields, or `false` to switch automatic annotation off for the
frame.

`pl:surface` options: `u = { min, max }` and `v = { min, max }` (default
`{ 0, 1 }`), `segments = { nu, nv }`, `name`, and `color`, a function
`(u, v, x, y, z)` giving each vertex a colour (blended across faces). Mesh UVs are the parameters remapped to
0..1 whatever the ranges are. Normals are smooth, including across a seam
where the surface closes on itself, and point outwards for a closed surface.

Drawings (`pl:line`, `pl:polyline`, `pl:polygon`, `pl:dot`, `pl:arrow`,
`pl:text`; `crates/script/src/drawing/`) go into `Frame.drawing`, apart from
the model: they are not picked, measured, annotated or exported to OBJ, and
take no annotation texture. Sizes are world units and follow the transform
(scaled by its mean scale). Options: `width` (0.04), `color` (`0xRRGGBB`,
`'#rrggbb'` or `{ r, g, b, a }`; the current colour by default), `opacity`
(multiplies alpha; below 1 the triangles blend), and `style`: `'flat'`
ribbons with mitred joins facing the keyframed camera (down `-z` without
keys), or `'tube'`s (octagonal, capped) that read from every side. The
default is flat when `t.view.orbit` is off and tubes otherwise. `pl:polygon`
fills with the current colour or `fill` (`false` for none) at `fillOpacity`
and outlines with `stroke`; points are flattened onto their best-fit plane
and filled with lyon's non-zero rule. `pl:arrow` takes `tipLength` (0.35, at
most `maxTipRatio` 0.25 of the arrow) and `tipWidth`; tubes get a cone tip.
Flat drawings (ribbons, discs, polygon fills, text) are listed in
`Mesh.unlit` and keep their exact colours in lit views; tubes, balls and
cones are lit like the model.
`pl:dot` takes `radius` (0.08). `pl:text` takes `size` (one em, 0.5),
`anchor` (`'center'`, words of `left right top bottom`, or `{ ax, ay }` as
fractions of the text box) and `billboard` (face the keyframed camera rather
than lie in the transform's xy plane; on by default while the camera can
orbit). Points are `{ x1, y1, z1, ... }`, `{ { x, y, z }, ... }` (z optional)
or an n x 3 (or n x 2) `Matrix`.
`pl:clip` cuts the finished triangles of every later drawing (Sutherland-
Hodgman per triangle, attributes interpolated, `drawing/clip.rs`) to the
rectangle, a slab through any z of the current transform's xy plane; nested
clips keep the overlap and `pl:pop` ends those set since its `pl:push`.
Surfaces and solids are not clipped.

`print` is captured and shown in the Console. `io` and `os` are not
available; files come from the project through `pipeline.fs` and `require`.

### Measurements

Volume is the divergence-theorem sum over all triangles (meaningful when the
surfaces are closed) except those of flat shapes (`pl:plane`, `pl:rect`),
which enclose nothing; area is the sum of all triangle areas. Both are
reported in script units. `Frame.shapes` lists every shape with its triangle
range, dimensions, bounds and own volume. Drawings are not part of either.

### The `manim` library

`local m = require 'manim'` loads manim-lite, a reimplementation of the manim
animation library (https://github.com/3b1b/manim, MIT) in Lua, MIT like the
rest of the code (`crates/script/lua/manim/`, LuaLS definitions in
`lua/library/manim.lua`). Names, colours (`m.BLUE` is `0x58C4DD`, `m.BLUE_E`,
..., `m.GREY`/`m.GRAY`), directions (`m.UP`, `m.DL`, `m.OUT`, ...), buffers,
rate functions and defaults follow manimgl; methods keep manim's snake_case
names. Examples: `lua/examples/manim/` (a linear map of the plane, the
derivative as a slope, a surface with its gradient and a camera move).

```lua
local m = require 'manim'
local scene = m.Scene({ title = 'A quarter turn', description = 'A grid and a vector turn a quarter turn.' })
local plane = m.NumberPlane()
local v = m.Vector({ 1, 2 }, { color = m.YELLOW })
scene:play(m.Create(plane), m.GrowArrow(v))
scene:play(m.ApplyMatrix({ { 0, -1 }, { 1, 0 } }, plane), m.ApplyMatrix({ { 0, -1 }, { 1, 0 } }, v),
  { run_time = 2 })
scene:wait()
scene:install()                        -- defines pipeline.conf and pipeline.draw
```

Model. A scene is described once, at chunk level, like manim's `construct`:
`scene:add`, `scene:play(anim, ..., { run_time, rate_func, lag_ratio })`,
`scene:wait(s)`, `scene:remove`. Each `play` lets its animations capture the
start (and end) states of their mobjects, then sets the mobjects to their end
states, as manim does, and advances the scene clock. Every play, wait, add and
remove is a checkpoint: the scene records which mobjects are on screen and a
snapshot of every mobject that changed since the last one. Drawing at time
`t` then reads the checkpoint in effect at `t`, takes each mobject's snapshot
at `t`, and lets the animations running at `t` draw their mobjects from their
captured states at their progress. Nothing replays, so frames evaluate in any
order and a frame costs the same at any time. `scene:evaluate(t, f)` runs `f`
with mobject queries answering for time `t`, for numbers in the text.

- Mobjects are polylines (flat point arrays, curves sampled finely), dots,
  arrows, text boxes and surfaces, grouped with `m.VGroup`. Shapes: `Dot`,
  `Line`, `DashedLine`, `Arrow`, `Vector`, `DoubleArrow`, `Arc`, `Circle`,
  `Ellipse`, `Annulus`, `Square`, `Rectangle`, `Polygon`, `RegularPolygon`,
  `Triangle`, `SurroundingRectangle`, `BackgroundRectangle`, `VMobject`,
  `FunctionGraph`, `ParametricCurve`. Text: `Text`/`TexText` (with `$...$`),
  `Tex`/`MathTex`, `DecimalNumber`, `Integer`, `Brace` (with
  `get_text`/`get_tex`). Matrices: `Matrix`, `IntegerMatrix`,
  `DecimalMatrix`, `MobjectMatrix` (entries made by `element_to_mobject`
  with `element_to_mobject_config`, at manim's `v_buff`/`h_buff` pitches
  widened for wide entries, between drawn brackets; `get_columns`,
  `get_rows`, `set_column_colors`, `set_row_colors`, `get_entries`,
  `get_mob_matrix`, `get_brackets`; `font_size` scales the whole matrix). Coordinates: `NumberLine` (`n2p`, `p2n`,
  `add_numbers`), `Axes` (`c2p`, `p2c`, `plot`, `i2gp`, `get_v_line`,
  `get_axis_labels`, `get_secant_slope_group`, `get_riemann_rectangles`,
  `get_area_under_graph`, `get_contours`; `plot{ clip = true }` cuts a
  graph where it leaves the y range), `NumberPlane`/`ComplexPlane` (faint
  grid, bright axes, `add_coordinates`, `get_vector`), `m.Contours(f,
  levels)` (level curves by marching squares). Axes keep `x_range`,
  `y_range` (and `z_range`). 3D: `Surface` (`set_fill_by_value(axes,
  colorscale, axis)`, `set_color_by_function(f)` colour its vertices),
  `Sphere`, `Arrow3D`, `Line3D`, `ThreeDAxes`. `mob[i]` is submobject `i`;
  `mob:len()` counts them (manim's `len`). `#mob` cannot: Lua 5.1 takes a
  table's array length without asking `__len` (only userdata get it, and
  mobjects stay tables for `pairs`, `rawget` and fields), so it is 0; use
  `mob:len()` or `#mob.submobjects`. `__len` is set for a later Lua.
  A `BackgroundRectangle` draws right under its mobject, over everything
  drawn before it, whatever the order it was grouped in;
  `mob:add_background_rectangle(opts)` adds one as the first submobject.
- Methods: `shift move_to next_to to_edge to_corner align_to arrange
  arrange_in_grid scale stretch rotate flip set_width set_height
  apply_matrix apply_function apply_complex_function
  prepare_for_nonlinear_transform set_color set_stroke set_fill set_opacity
  fade set_z_index copy generate_target save_state restore
  put_start_and_end_on`, queries `get_center get_top ... get_width
  get_start get_end point_from_proportion`, and `mob:animate()`, which
  records chained calls into an animation.
- Animations: `Create`/`ShowCreation` (stroke drawn along its length, fill
  fading in), `Write`, `Uncreate`, `DrawBorderThenFill`, `FadeIn`/`FadeOut`
  (`shift`, `scale`), `Transform`, `ReplacementTransform`,
  `TransformFromCopy`, `MoveToTarget`, `Restore`, `ApplyMethod`,
  `ApplyMatrix`, `ApplyFunction`, `ApplyPointwiseFunction`,
  `ApplyComplexFunction`, `Rotate` (along arcs), `GrowArrow`,
  `GrowFromCenter`, `GrowFromPoint`, `GrowFromEdge`, `SpinInFromNothing`,
  `Indicate`, `Flash`, `UpdateFromFunc`, `UpdateFromAlphaFunc`,
  `ChangeValue`, `AnimationGroup`, `LaggedStart`, `LaggedStartMap`,
  `Succession`, `Wait`. Transforms resample both paths to the same number of
  points by arc length (surfaces to the finer grid) and pad the shorter
  family with collapsed copies; text cannot morph glyph by glyph, so it
  slides and cross-fades. `path_arc` (and `path_arc_axis`) moves points
  along arcs. Removing animations (`FadeOut`, `Uncreate`, ...) and
  `scene:remove` take out the whole family, members added on their own
  included.
- `m.Parameter(name, default)` is a tracker whose `get_value()` is
  `pipeline.params[name]` (`default` before there is one), and
  `scene:param(name, spec)` declares the parameter for `t.params` (`spec`
  is the entry without the name) and returns such a tracker; builders of
  `m.always_redraw` that read it follow the panel. `set_value` on it is an
  error. Example: `lua/examples/manim/parameters.lua`.
- `m.ValueTracker(v)` with `ChangeValue` and `m.always_redraw(f)` replace
  manim's updaters: the builder runs whenever the mobject is drawn, and every
  query inside it (`get_value`, `get_center`, ...) answers for the time
  being drawn; its bounds are those of what it builds, so `next_to` works
  against it while building.
- Rate functions: `linear smooth rush_into rush_from slow_into double_smooth
  there_and_back there_and_back_with_pause wiggle lingering
  exponential_decay squish_rate_func`; colours: `interpolate_color`,
  `color_gradient`.
- Scene options `title` and `description` (or `scene:describe(text)`) are
  written to `t.title` and `t.description` by `configure`/`install`.
- `m.Scene` is a 2D scene: `t.view = '2d'` style (orthographic, flat
  shading), manim's 14.22 x 8 frame (`frame_width`, `frame_height`) as a
  single camera key, background `m.BLACK` unless `background` says
  otherwise (`false` keeps the theme). The camera keys frame the height;
  with `fit = 'contain'` the scene also sets `t.view.frameAspect`, so a
  canvas narrower than the frame (the reader's portrait column, 4:3
  figures) shows more above and below instead of cropping the sides. 2D
  scenes contain by default unless the script frames the camera itself
  (`set_camera_orientation`, `move_camera`, or its own `t.camera`);
  `fit = 'height'` opts out.
  `m.ThreeDScene` is perspective and orbitable, z up (manim coordinates map
  to the view's y-up world as `(x, z, -y)`), lines as tubes, text facing the
  camera; `set_camera_orientation{ phi, theta, zoom, focus }`,
  `move_camera{ ..., run_time, added_anims }` and
  `begin_ambient_camera_rotation(rate)` / `stop_ambient_camera_rotation()`
  become `t.camera` keys sampled 15 times a second where the camera moves,
  so playback, `\pview` figures and video follow the same path.
  A stopped ambient rotation keeps the angle it turned, and later moves end
  at the angles they give. `scene:add_fixed_in_frame_mobjects` (or
  `mob:fix_in_frame()`) keeps mobjects on screen over the 3D content, in
  frame coordinates at any zoom or distance (`to_edge`/`to_corner` work),
  drawn in order (a backing under its text). In 2D scenes fixed mobjects
  follow the camera's focus and zoom, so HUD panels stay put while
  `move_camera` pans or zooms. Axis tips (`Axes`,
  `ThreeDAxes`) fade out where they point (nearly) at or away from the eye
  (cosine 0.9 to 0.97), so a top-down view shows no blob over the z axis;
  user arrows and vectors always draw.
- `m.LinearTransformationScene(opts)` follows manim's: a grey background
  plane, a moving plane, i-hat and j-hat (`show_basis_vectors`,
  `show_coordinates`, `leave_ghost_vectors`, plane kwargs);
  `add_vector`, `get_vector`, `add_transformable_mobject`,
  `add_moving_mobject` (moves without deforming), and `apply_matrix`,
  `apply_inverse`, `apply_transposed_matrix`, `apply_function` play the
  map on all of them (3 seconds by default, `added_anims`).
- `m.ZoomedScene(opts)` follows manim's: `scene.zoomed_camera.frame` is a
  rectangle in the scene marking the zoomed region (move, scale or animate
  it), `scene.zoomed_display` the inset (an opaque backing in the scene's
  background plus `display_frame`, its border) at `zoomed_display_center` or
  `zoomed_display_corner` (UR), `zoomed_display_width`/`height` 3, frame
  `zoom_factor` (0.15) times the display's size, starting at
  `zoomed_camera_frame_starting_position`. `activate_zooming{ animate }`
  adds both (in the foreground; animated, the frame shrinks from the whole
  screen and the display pops out of it); `get_zoom_in_animation`,
  `get_zoomed_display_pop_out_animation` and `get_zoom_factor` are manim's.
  The display draws the scene a second time, mapped from the frame onto the
  display (stretched if their aspects differ, strokes and dots magnified)
  and cut to it with `pl:clip`; displays and frames leave themselves out.
  Extension (manim has one zoomed camera): `scene:add_zoomed_camera(opts)`
  returns another `camera, display` pair, its options defaulting to the
  scene's; `activate_zooming`, `get_zoom_in_animation` and
  `get_zoomed_display_pop_out_animation` take it as `{ camera = c }`,
  `get_zoom_factor(c)` as an argument, and `display.camera` names it.
  `scene.zoomed_cameras` lists every camera. Calculus chapter 12 shows an
  input window above its image this way.
- `scene:install()` defines `pipeline.conf` (duration = the scene's length,
  no looping, view, camera keys) and `pipeline.draw`; a `conf` or `draw` the
  script already defined runs after the scene's. `scene:configure(t)` and
  `scene:draw(pl, t)` do the same by hand.
- Stroke widths are manim's (4 is 0.04 world units at zoom 1) and stay the
  same on screen as the camera zooms, like manim's pixel widths; arrow tips
  and `Arrow3D` shafts are geometry and zoom with the scene, as in manim.
  Animations in one `play` keep their own run times (a `play` run time
  sets all of them), as in manim. Backings blend so they hide what is
  under them as manim's sRGB blending does; font size
  48 is 2/3 of a unit per em. Text and flat shapes keep their exact colours
  in 3D scenes (see `pl:line`); surfaces and tubes are lit.

Performance: evaluating a frame looks up states and draws; with the dev
build of the script stage, the linear map example evaluates in about 2.5 ms
per frame, the derivative one in 2.4 ms and the 3D surface in 8.4 ms (40 x 40
surface, 49 tube arrows) in headless Chromium.

## 5. API reference generation

Documentation lives in Rust doc comments written with Doxygen commands, on the
Rust items that implement each Lua entry point:

```rust
/// @brief Tessellates a parametric surface.
///
/// The function is called once per grid vertex.
///
/// @lua pl:surface(fn, opts)
/// @param fn `fun(u: number, v: number): number, number, number` Maps parameters to a point.
/// @param opts `table?` Ranges and tessellation.
/// @code{.lua}
/// pl:surface(function(u, v) return u, v, 0 end)
/// @endcode
```

- `@lua <signature>` marks an item as part of the Lua API and gives its
  signature. The part before `.` or `:` in the name selects the section
  (`pipeline`, `pipeline.timeline`, `pipeline.math`, `Pass`, `Track`).
- `@param <name> `<type>` <text>`: the type is a lua-language-server type
  between backticks; a trailing `?` marks the parameter optional.
- `@return `<type>` <text>` likewise.
- `//! @luamodule <name>` in a module doc comment gives a section its summary.
- Public Rust items with doc comments and no `@lua` tag form the Rust
  reference, one section per crate.

`crates/docgen` parses the sources with `syn`, splits out the tags above, and
passes the remaining Doxygen text through `doxygen_bindgen::transform` to get
Markdown. It writes:

- `web/src/generated/api.json` (`web/src/docs/types.ts` describes the shape);
- `lua/library/pipeline.lua`, a `---@meta` definition file for
  lua-language-server.

## 6. Annotation layer

The layer is a square HTML element (default 1024 px) standing for the UV
square, `v` running top to bottom. It contains a `<canvas>` for strokes and
absolutely positioned labels typeset with KaTeX.

Rasterising: where the browser has HTML-in-Canvas
(`CanvasRenderingContext2D.drawElementImage`, the layer inside a
`<canvas layoutsubtree>`), draw the element directly. Elsewhere fall back to
`html-to-image`. The pixels are read back and sent with `SetTexture`.

The layer is rasterised when its content changes (labels changed, stroke
extended, theme switched), at most once per animation frame, never on every
timeline frame.

Script labels and strokes come from `Frame.labels` and `Frame.strokes`.

Annotations as code: finishing a stroke or placing a label inserts the
equivalent Lua into the script, in a dedicated `pipeline.annotate(pl)`
callback rather than inside `pipeline.draw`: it runs with a reset transform
(so UV and world positions are absolute), keeps hand-drawn marks apart from
the geometry, and is trivial to find (`function pipeline.annotate(` at the
start of a line, closed by the first `end` at column 0). When missing it is
appended to the script. Each insertion is one undo step in the Lua editor; a
stroke becomes one `pl:stroke` line per pen-down piece, coordinates rounded to
3 decimals and thinned to steps of at least 0.004. Until the reloaded script
draws them, inserted marks show as pending in the layer. The eraser removes
the `pl:stroke` / `pl:label` lines of `pipeline.annotate` (one undo step).
When no Lua editor is mounted, marks fall back to session annotations kept by
the engine until `clearAnnotations()`; share links still carry those.

## 7. Language server

`web/plugins/luaLanguageServer.ts` is a Vite plugin for the dev and preview
servers. On a WebSocket upgrade at `/lua-ls` it spawns `lua-language-server`
(from `LUA_LANGUAGE_SERVER`, `.tools/lua-language-server/bin/`, or `PATH`) with
`lua/` as the workspace, and relays JSON-RPC between the socket (one message
per frame) and the process (Content-Length framing, `vscode-jsonrpc`).

In dev builds the editor asks `/lua-ls/info` whether a server is there. With
one it uses `@codemirror/lsp-client` for completion, hover, signature help and
diagnostics. Without one (a static build) it falls back to
`@codemirror/autocomplete` over `api.json`. The static completions stay on in
both cases for the pipeline API snippets.

## 8. Theme

`web/src/theme/themes.ts` is the theme registry: each theme has an id, a
label, a mode (dark or light) and a palette from `monokai.ts`; the top bar's
theme menu lists them all. `colorMode.ts` stores the chosen id in
`traceability.color-mode` (the old `dark`/`light` values map to the Monokai
themes), mirrors the theme to `<html data-theme data-bs-theme>` and to
`--mk-*` CSS variables, and exposes `useTheme()`, `useColorMode()` and
`usePalette()`. An inline script in `index.html` repeats each theme's id, mode
and background so the first paint has the stored theme (a test keeps it in
step with the registry). Bootstrap's variables are mapped onto `--mk-*` in
CSS; CodeMirror themes are built per theme from its palette, the viewport
follows the theme's mode.

Under the themes, the menu's **Dyslexia-friendly font** switch
(`theme/dyslexicFont.ts`, stored as `on` in `traceability.dyslexic-font`)
puts `font-dyslexic` on `<html>`; the `index.html` script sets it before the
first paint too. Turning it on (or starting with it on) imports
`styles/dyslexia.css`, a separate chunk with `@fontsource/opendyslexic`, which
sets `.tex-page` text in OpenDyslexic with a little more leading and ragged
lines. Math keeps its KaTeX/MathJax glyphs and code its monospace font. The
PDF export rasterises a clone of the page, so it follows the switch.

Corners are square: `--bs-border-radius*` are 0 (Bootstrap's
`$enable-rounded: false` at runtime) and one rule in `styles/theme.css` zeroes
the radii no variable reaches (libraries, pseudo-elements, scrollbar thumbs).

Both editors show a colour swatch before colour literals; picking a colour
rewrites the literal in its own notation. `@uiw/codemirror-extensions-color`
only recognises CSS syntax nodes, so `editors/colorSwatches.ts` matches the
literals itself and reuses the package's widget styles: Lua `0xRRGGBB` and
quoted `'#rrggbb'`, LaTeX `{HTML}{RRGGBB}` and `#rrggbb`. The Docs page ends
with the active palette (name, hex, Lua literal; a click copies).

## 9. Embedded views

A view is written in the document as

```latex
\begin{figure}
  \centering
  \pview[time=2.500, yaw=0.785, pitch=0.524, radius=4.20, focus={0, 0, 0}, width=0.8]
  \caption{The torus at $t = 2.5$ s.}
  \label{fig:torus}
\end{figure}
```

- Keys: `time` (seconds), `yaw`, `pitch` (radians), `radius`, `focus`
  (`{x, y, z}`) and `width` (fraction of the text width, default `0.8`).
  Missing camera keys come from the script's camera keyframes at that time
  when it has any (`engine.keyframedCamera`), else from the view's camera
  when the figure was laid out; a missing `time` means 0.
- The typesetter renders `\pview` as an image from
  `engine.renderStill(spec, { width, height })` at 4:3 and twice the display
  size, cached by spec, size and `state.sceneRevision`. Until the image
  arrives a placeholder of the same size is shown; a failed render shows the
  error in place.
- `figure` numbers its `\caption` ("Figure 1."), `\label` + `\ref` work
  for figures as for equations.
- Clicking the image calls `engine.showView(spec)`.
- LaTeX > Embed View calls `engine.captureView()` and
  inserts the figure above at the LaTeX editor's last cursor position, on its own lines,
  with a fresh `fig:viewN` label. Values are written with 3 decimals.

### PDF

"Download PDF" (Compiled > Export PDF, and the Compiled tile bar) builds the
PDF in the browser with jsPDF from the typeset page: A4, 20 mm margins, the
page rendered at print resolution and split into pages only between blocks
(never through a line, equation or figure). Embedded views are rendered at their full still
resolution. The file name is the slugged `\title`.

WeBWorK problems print like a WeBWorK hardcopy (`web/src/webwork/print.tsx`,
styles in `print.css`): the statement in the version on screen (each shown
problem registers its seeded run under the `data-pg-shown` id of its section,
`webwork/shown.ts`), every answer blank a line as wide as its input (numbered
when the problem has several), and no inputs, buttons, previews, verdicts or
hint. Compiled > Include answers (a check item, off on every page load, not
stored; the tile-bar button follows it and says so in its tooltip) ends the
document with an "Answers" section: per exercise, by its number, the correct
answers in blank order and the solution. Hints never print.

### Video

Render > Export Video (`web/src/video/`) opens a dialog: range (whole
timeline or start/end seconds, end exclusive), frame rate (default 24),
resolution (1280 x 720, 1920 x 1080 by default, 3840 x 2160, or the viewport
tile in device pixels, rounded to even sides), format (MP4/H.264 or
WebM/VP9; formats `VideoEncoder.isConfigSupported` rejects at that size are
disabled), quality preset and "Include annotations".

- Frames are taken at exactly `start + i / fps`, `i < round((end - start) *
  fps)`, independent of how long each takes, from the script's keyframed
  camera at each frame's time when it has camera keyframes, else from the
  camera on screen when the render starts.
- Each frame comes from `engine.renderStillPixels(spec, size)`: the same
  off-screen path as `renderStill`, returning the read-back RGBA as
  `ImageData` instead of a PNG, so nothing is PNG-encoded per frame. The
  next frame renders while the previous one encodes.
- WebCodecs encodes; mediabunny muxes into an in-memory MP4 (fast start) or
  WebM. The download is the slugged script title.
- Without annotations, the user's strokes and labels are taken off the
  texture for the render and put back afterwards; script labels stay as they
  are at the start. Playback pauses; the playhead ends where it was.
- The dialog shows the frame count, a progress bar and the time left;
  Cancel stops after the frame in flight and discards the file.
- With a `narration.vtt` the dialog offers "Narration: voice and
  subtitles" (on). The voice first speaks every utterance in the range
  (`video/narration.ts`, grouped and paced as live), `narration/plan.ts` lays
  them out: an utterance's voice starts at its first cue's start (or the
  utterance pause after the previous voice), each cue's subtitle shows from
  when the voice says it, and where the voice is still on a cue at its end
  (or the range's end) the scene holds there until it moves on, so the video
  is longer than the range. Frames are taken at `sceneTime(plan, i
  / fps)`; held frames reuse the previous still. The voices are mixed in an
  `OfflineAudioContext` at 48 kHz into one mono track, encoded as AAC or
  Opus (the first the browser and container take; Chromium has only Opus)
  through mediabunny's `AudioBufferSource`; the subtitles, re-timed for the
  holds, go in as a WebVTT track (`TextSubtitleSource`) in both MP4 and
  WebM, and the finished dialog offers them as a `.vtt` download.

### Narration

`web/src/narration/`: a scene's voice and subtitles from its
`narration.vtt` (format in demos/README.md; `vtt.ts` parses it with
`webvtt-parser` and lists problems for `npm test`).

- Voice: `piper.worker.ts` runs Piper `en_US-libritts_r-medium` (904
  speakers, 22050 Hz, rhasspy/piper-voices, CC BY 4.0), adapted from
  clowerweb/piper-tts-web-demo: the site serves the voice itself
  (`web/scripts/voice.mjs`, run before `vite` and `vite build`, downloads it
  from Hugging Face at a pinned revision, checks its SHA-256 and writes it to
  `public/voices/` in 20 MiB parts under the static asset limit, with a
  manifest; fetching it cross-origin at run time failed in some browsers),
  and the worker joins the parts into the Cache API
  (`traceability-piper-v2`; progress during the first 78 MB download), text becomes phonemes with `phonemizer`
  (Apache-2.0, bundling espeak-ng compiled to wasm, GPL-3.0) and ONNX Runtime
  Web (MIT) runs the model. The text goes through Piper's own frontend steps
  (`utterance.ts`): espeak's IPA output drops punctuation, so the worker
  splits the text at clause marks itself, phonemises each clause and puts its
  mark (`,` `.` `?` `!` `:` `;`) back as a phoneme, the model's cue for
  pauses and intonation; each sentence is one model run (BOS, phonemes each
  followed by the pad, EOS) and sentences are joined with 0.2 s of silence
  (divided by the speed), as Piper does; with the model's own edges a
  sentence pause measures about 0.4 s. Inference scales are the
  voice's own (`noise_scale` 0.333, `length_scale` 1, `noise_w` 0.333, as
  Piper uses them). The model runs on
  `onnxruntime-web/jspi` with the WebGPU execution provider when the browser
  has JSPI and a WebGPU adapter, else `onnxruntime-web/wasm` on the CPU, one
  thread (the site sends no COOP/COEP headers, so no SharedArrayBuffer).
  Only those two ort wasm files ship (17.9 and 14.8 MB, under the 25 MiB
  asset limit). Measured on the reference laptop: model load 4.8 s from the
  cache, about 0.1 s per sentence on WebGPU and about 1 s on the CPU.
- Grant-like pitch (`pitch.ts`, `crates/voice`): after `session.run` the
  worker reshapes the utterance's pitch to 3Blue1Brown's narrator's, keeping
  the words and timing. WORLD (M. Morise, modified BSD, compiled to wasm from
  the `rsworld-sys` crate's copy; the site serves its licence at
  `licenses/world.txt`, linked from the voice menu's credit) analyses it, F0 by Harvest (60-400 Hz,
  5 ms frames), spectral envelope by CheapTrick, aperiodicity by D4C, and
  resynthesises it from the remapped F0: per voiced frame, in semitones,
  `st' = target median + (st - speaker median) * k`, i.e.
  `f0' = target * (f0 / speaker)^k`; peaks over full scale are scaled down,
  the length is unchanged. The constants are fixed per speaker (short cues
  give unstable statistics), measured with Harvest: the target over 150 s of
  the video (median 127.9 Hz, 10-90% range 12.89 semitones), each speaker over
  the same six sentences (549: 132.2 Hz, 9.59 semitones, so k = 1.344). Only
  the curated voices within a few semitones of the target are calibrated
  (549, 442, 758, 848, 253); the higher voices would need a 5-9 semitone drop
  with their formants left in place, so they keep their pitch and the menu's
  "Grant-like pitch" switch is disabled for them and for uncurated speakers.
  Cost per second of audio (reference laptop, under load): Harvest about
  0.2 s, Dio + StoneMask about 0.07 s; Piper itself about 0.035 s on WebGPU
  and 0.35-0.4 s on the CPU. The worker uses Harvest with the WebGPU backend
  and Dio + StoneMask with the CPU one, so the voice stays ahead of the scene
  either way. Measured on 218 s of chapter 1's narration spoken in the browser
  (Harvest): Sage 133.6 Hz / 9.8 semitones becomes 131.0 Hz / 13.5 semitones.
  Video export speaks through the same worker and settings, so exported
  narration is reshaped too.
- `voice.ts` `Voice`: one shared worker per page (`sharedVoice()`), started
  by the first request, one utterance at a time; queued requests are dropped
  when their `AbortSignal` fires.
- `narrator.ts` `Narrator` (pure logic over an injected clock, voice and
  audio output; `narrator.test.ts` runs it on fake clocks) speaks
  utterances, not cues: `utterances(cues)` joins a cue that stops
  mid-sentence (no `.`, `?` or `!` at its end) with the cues finishing the
  sentence (at most four, gaps up to 1 s), since a cue spoken on its own ends
  with sentence-final intonation and the next starts afresh. The worker gets
  the utterance's cue texts and returns one audio buffer plus `marks`, where
  each cue's words begin (by phoneme count within its sentence). Every
  utterance is spoken at the listener's speed: no per-cue speed fitting, so
  the rate stays steady; the scene absorbs timing differences instead. The
  narrator synthesises the next utterance and the two after it ahead of the
  playhead and schedules one on the Web Audio clock when the playhead is
  within 0.1 s of its first cue's start, at `audio.now() + (start - time)`,
  but at least `utterancePause` (0.25 s, divided by the speed; about 0.4 s of silence with the model's edges) after the
  previous voice ended, so sentences keep a pause when a voice ran past its
  cue. While it speaks, the subtitle is the cue the voice is on (by
  `marks`; an `AudioOut.wake` alarm advances it while the engine's clock
  stands still) and the narrator asks the engine to `hold` at that cue's end;
  when the voice ends it releases the hold. So the scene waits for the voice
  at every cue it overruns, and within a joined sentence the voice may run
  ahead of the scene by the slack of the cues before. When the next
  utterance's speech is not ready by its start it holds at the start (the
  first play waits there for the model, with "Loading the voice x%" over the
  render). A pause, a seek or a jump of more than 0.3 s stops the voice; the
  cursor moves to the first utterance starting at or after the playhead, so
  skipped cues are not spoken late, and speech prepared for utterances
  outside the new window is aborted. A failed utterance is skipped. Without
  a voice the subtitle is the cue the playhead is in.
- `session.ts` `narrationFor(engine)`: one narrator per engine, following
  `state.narration` and the settings, with a lazily created `AudioContext`
  (created in the click that starts playback). Voiced only when the scene
  has cues and the voice is on, so the model never loads elsewhere.
- `settings.ts`: speaker, speed (0.75-1.5), voice on/off, subtitles and the
  Grant-like pitch (on by default) in localStorage (`traceability.narration`);
  `voiceChoice(settings)` is what the narrator and video export ask the worker
  for (speaker and pitch mapping); `preset` changes them for the page
  only (embed options, player API). The 8 curated voices were picked by
  synthesising the same sentences with all 904 speakers on the GPU and
  keeping the best noise floor to speech level without clipping and a
  median pace, four higher and four lower voices.
- `NarrationOverlay.tsx`: `NarrationOverlay` renders, inside a narrated
  render (reader, Render tile, embed), the transcript (`lang="en"`, each
  cue its own `<p data-start data-end>`, clipped to 1 px, not
  `display: none`, so translators see it) and the subtitle
  (`translate="no"`), whose text is read from the transcript's element for
  the active cue at render time and again on every DOM mutation of the
  transcript (MutationObserver). `NarrationControls` puts the CC toggle and
  the voice menu (surfaces style, credit line) in the control bars.
- `transcript.ts` writes the plain-text transcript and WebVTT; `plan.ts`
  lays out narrated video exports (section Video above).

## 10. Workspace tiles, projects and history

Tiles: LaTeX, Lua, Compiled (`typeset`), Render (`viewport`), Console,
Files and Timeline; ids stay stable across renames. The default layout shows
LaTeX over Lua on the left and Compiled over Render on the right; the others
start hidden.

The layout (`shell/layout.ts`) holds the shown tiles only. It is stored in
localStorage (`traceability.layout`) as `{ version: 2, layout }`. Version 1
was the bare mosaic tree, and tiles it lacked were added back on load; now a
tile absent from a stored layout stays hidden, and a version 1 tree is read
as is (its tiles shown, the rest hidden). Unknown or duplicated tiles make a
stored layout unusable, which falls back to the default.

The Timeline tile charts every track, the volume and the area over the whole
timeline (each scaled to its own range) with the camera keyframes and the
playhead; clicking or dragging seeks.

### Bottom menu bar

Bootstrap drop-ups (`shell/menus/`), opening upward, in the ARIA menubar
pattern (menubar > menuitem toggles with `aria-haspopup`/`aria-expanded` >
menu > menuitem/menuitemcheckbox/menuitemradio). The bar is one Tab stop
(roving tabindex on the last menu focused); arrow keys move between items
and, left and right, between menus, Home/End to the first/last; Escape, Tab,
an outside click or choosing an item close them. Items that cannot run are
disabled (no view yet, tile hidden). Outcomes and progress of menu actions
show as a short notice at the end of the bar.

| Menu | Items |
|---|---|
| Windows | a check item per tile (hiding removes it from the mosaic, showing puts it back beside its usual neighbour, e.g. Console below Lua); Reset layout |
| File | Export… (`.trace`), Import…, Save Project (asks for a name the first time), Copy Project… (save as a new project under a new name and continue in it), New Project |
| Render | Export PNG (1920 x 1440), Export OBJ, Export Video… |
| Compiled | Export PDF, Include answers (WeBWorK answer key at the end of the PDF; off by default, not stored) |
| LaTeX | Packages… (what the KaTeX-based typesetter supports, with buttons adding `\usepackage` for amsmath, amssymb, graphicx), Embed View |
| Camera | Add Position to Timeline, Reset, Front, Side, Top, Isometric, Fit |
| Annotate | Text, Draw, Label (checked when active; choosing it again returns to orbit), Eraser (clears the viewport's lines in `pipeline.annotate`), pen colour swatches |
| Stats/Timeline | Measurements, Timeline curve (behind the scrubber), Frame stats (fps, script ms per frame, triangles), Timeline tile; persisted in `traceability.bar` |

The scrubber marks camera keyframes with cyan ticks along its top.

The Console tile shows `print` output by level (lines starting `error:` or
`warning:` are raised to that level; a level filter sits in the tile bar),
clears the lines seen so far (until the next script run) and shows the last
script error, which jumps to its line in the Lua editor when clicked.

### Projects

File > Save Project, Copy Project and New Project, and the top bar's
Projects menu (Open with name, modified date and size; rename, delete), keep
the work in the browser. A saved project is
its share payload (`Project` FlatBuffer, Brotli, base64url) stored with
idb-keyval in IndexedDB under `traceability.project.<id>`; the index of names,
dates and sizes lives in localStorage (`traceability.projects`), since
localStorage holds only about 5 MB. The top bar shows the current project and
a dot for unsaved changes (`traceability.current-project`); Open, New and
Import ask before discarding them.

### File history

Every project file and the two editor documents (`main.tex`, `main.lua`)
keep revisions in the `traceability-history` IndexedDB database (idb-keyval:
`index:<doc>` lists a document's revisions, `data:<id>` holds the bytes). A
revision is taken when a document is first seen and whenever its content
changes: files on each write, editor texts after 2 s without typing or when
the editor loses focus. Identical content is skipped; files over 4 MB keep no
history ("too large for history"). The number of revisions is not capped.
Renaming a file carries its history along. The History view (a Files row
action, LaTeX and Lua tile bars) lists revisions with time and size, previews them,
shows a line diff (jsdiff) against the current content, and restores one,
which itself becomes a new revision.

## 11. Textbooks

Chapters adapt 3Blue1Brown's videos (Grant Sanderson; scene code in
[3b1b/videos](https://github.com/3b1b/videos), CC BY-NC-SA 4.0). The text is
written anew in a textbook voice and the scenes are reimplemented for the
current Lua API, but they are adaptations, so `demos/` carries its own
`LICENSE` (CC BY-NC-SA 4.0) and every chapter its attribution; the rest of
the repository is MIT. `demos/README.md` is the authors' guide.

### Chapter format

```
demos/series.json                 the books in order: [{ id, title, description,
                                  intro, credit, cover?, playlist? }]
demos/<series>/<nn-slug>/
  meta.json                       title, series, order, summary, description,
                                  level,
                                  sources [{ file, url }], video { title, url },
                                  thumbnail { time, camera? }, draft?
  chapter.tex                     the text (the dialect LaTeX > Packages lists),
                                  no abstract; passages anchored to the scene
  scene.lua                       the scene
  ...                             modules, images, data: project files
```

Series ids: `linear-algebra`, `calculus`, `multivariable`,
`differential-equations` (adapted, with a
`credit`) and `engineering` (written for Traceability: no `credit`, and its
chapters have no `sources` or `video`). The folder's two
digits are `order`. `chapter.tex` and `scene.lua` begin with an attribution
comment, so it travels with a chapter opened as a project. Other files in the
folder are the scene's project files by their path relative to it (`require
'plane'` loads `plane.lua`); `\includegraphics` finds images there.

`web/src/demos/types.ts` holds the `meta.json` and `series.json` schemas
(zod). `crates/script/tests/demos.rs` loads every `scene.lua` with its folder
as project files and evaluates it across its timeline;
`web/src/demos/content.test.ts` checks the licence, every folder's metadata
against the schema and the folder name, the two files and their attribution,
that the bundle lists exactly the folders on disk, and that every book has
chapters, a two- or three-sentence `intro` and a `cover` naming one of its
chapters.

### Bundling

`web/src/demos/catalog.ts` reads `demos/` with Vite's `import.meta.glob`:
`meta.json` files eagerly (the gallery needs them all), every other file
lazily, text as `?raw` and images as `?url`, so each chapter is its own small
chunk of the Demos page, which itself is a lazy chunk. A chapter folder that
fails the schema is left out of the gallery with a console error rather than
breaking the page. Adding a chapter needs no registration.

### Home, book pages and reader

Each series is a book. `#/textbooks` (the home) shows one card per book in
`series.json` order (cover, title, chapter count, `description`), then a
compact list of every chapter by book. `#/textbooks/<series>` is the book's
landing page: breadcrumbs, title, `intro`, "Start reading" (chapter 1), the
chapter count and playlist, the chapter cards (number, level, title, summary,
sources) and an attribution line built from `credit` and the licence. The old
`#/demos/...` addresses still open the same pages.

A card's picture (a book's cover is the thumbnail of its `cover` chapter, or
of its first) is a still of the chapter's scene at `meta.thumbnail.time`, from
`meta.thumbnail.camera` or else the scene's camera keyframes at that time,
rendered with `Engine.renderStill` once the card scrolls near the viewport.
Stills render one at a time and are cached in IndexedDB
(`traceability-demos`/`thumbnails`, idb-keyval) under a SHA-256 of the scene,
its files, the thumbnail spec, the size and the colour mode; a card without
WebGPU, or whose scene fails, keeps its placeholder.

`#/textbooks/<series>/<slug>` shows the chapter with the Compiled renderer
(`Typeset`, a 40 rem page in Computer Modern) in a scrolling column beside
the Render view, which takes the engine's canvas while the reader is open and
puts it back into the playground's Render tile on leaving. Below the render:
play/pause, the clock, the scrubber, a camera reset and the Keyboard help;
Space and the arrow keys work as in the playground, and the focused render
takes the render keys (R19a). The render is named by the chapter title and
described by `meta.json` `description` (one sentence on what the scene
shows; required, at most 240 characters, checked by the content test). The head bar holds breadcrumbs (Textbooks ›
book › Chapter N: title, a `nav` labelled Breadcrumb with links to the home
and the book page and `aria-current` on the chapter); the chapter's foot links
the previous and next chapters in reading order.

#### Following the video

`\at{<scene seconds>}` and `\atsection{<timeline section>}` (case and
spacing ignored; `\atsection[n]{...}` is the n-th section of that name)
tie the passage they start to the scene: the typesetter
(`latex/anchors.ts`, `outline.ts`) turns each into a time chip, an anchor
written right after a sectioning command into a chip in the heading. A
passage runs from its anchor's top-level block (or the heading just above it)
to the next anchor's, or to an earlier `\section`/`\subsection` heading
without an anchor: text under such headings (proofs, exercise sets, anything
the video does not cover) belongs to no passage and is skipped while
following. A chapter without anchors uses its figures' times. In
the reader (`demos/useFollowVideo.ts`, `passages.ts`, pure mapping in
`follow.ts`) the text pane follows the scene's time: the current passage's
top sits just under the head bar, a passage taller than the pane scrolls
through in step with the scene until the next one starts, and a bar in the
page's left margin (`--app-accent`) marks it, gliding between passages.
Scrolls are smooth, or instant under `prefers-reduced-motion`; seeks scroll
too. The wheel, touch, PageUp/PageDown and arrow keys in the pane, its
scrollbar, an in-page link or a text selection stop following; "Follow
video" (floating at the bottom of the pane) resumes, and clicking a time
chip seeks the scene there and resumes. Anchors that go backwards (a recap)
are skipped by the mapping. "Pause at questions" (a toggle in the head bar,
off by default, `traceability.reader.v1` in localStorage) pauses playback
when the scene reaches the first passage after a question (`\pgproblem`,
`exercise`) and scrolls the question into view. `cargo test --test demos`
checks every anchor against the scene (known section, within the duration,
never backwards in document order) and every figure time;
`just chapter-check <series>/<slug>` reports sections, anchors, figures,
theorem-like blocks, questions, structure counts and the video sections the
anchors reach for the authors.

Chapter text uses the amsthm environments, built into the typesetter
(`latex/theorems.ts`): `definition`, `theorem`, `proposition`, `lemma`,
`corollary` and `example` numbered per section with one shared counter
(starred forms unnumbered), `remark`, `note` and `proof` (ending with ∎)
unnumbered; an optional `[note]` goes into the head (a proof's replaces it),
a `\label` inside names the block. `\newtheorem` and `\theoremstyle` are
accepted and ignored.

Text and render are panes of a react-resizable-panels group: a divider with a
grip that takes the mouse, touch and the arrow keys (it is a focusable ARIA
separator), with minimum sizes for both panes; a double-click resets it to
58/42. The ratio is kept in localStorage per orientation
(`react-resizable-panels:traceability-reader-horizontal|vertical`), saved only
on the user's own moves. Up to 800 px wide the panes stack, text above
render, with the same divider between them, and the head bar drops the
chapter title and the button label to stay on one line. "Open in Playground" builds a project from the chapter (text, scene,
other files, time 0) and opens it through `openProject`, the path File >
Import takes, after the same unsaved-changes question, then switches to the
playground.

### Exercises (WeBWorK problems)

PreTeXt books embed WeBWorK problems written in PG, so chapter exercises are
authored in real PG/PGML that can be copied to a WeBWorK server, and run here
by a small in-browser engine (`web/src/webwork/`). `\pgproblem{name}` (one
mandatory argument) reads `problems/<name>.pg` relative to the document:
in the reader from the chapter folder (`ProblemSource`, provided by
`Reader.tsx` from the loaded chapter files), in the playground from the
project files (re-read when they change). Problems are numbered in document
order, `Exercise <chapter>.<n>` in the reader and `Exercise <n>` in the
playground. They sit in the flow of the text, after the passage that
prepares them; problem files a chapter does not place are appended under
"More exercises" (`withUnplacedProblems`), and the content test lists them
as a warning. The `exercise` environment is a question box without answer
blanks, numbered with the problems, holding collapsed `hint` and `solution`
environments (left out of the PDF). The engine and math.js load as a lazy chunk only when a page
shows a problem.

- `perl.ts` tokenizes and parses the Perl subset (scalar and array
  assignments with optional `my`, element assignment, `if`/`elsif`/`else`
  blocks, numbers, `'...'`/`"..."` strings with `$name`/`${name}`/`$a[i]`
  interpolation, `+ - * / % ** .`, comparisons, `&& || ! ?:`, lists, ranges,
  `[...]` array references, calls with positional and `key => value`
  arguments, `->` method chains); `interpreter.ts` runs it (scalars and arrays
  in separate maps, list context flattening arrays in calls).
- `pgml.ts` parses PGML blocks into paragraphs; `problem.ts` splits a file into
  code and `BEGIN_PGML`/`BEGIN_PGML_HINT`/`BEGIN_PGML_SOLUTION` blocks, runs
  them in order with a seeded mulberry32 generator and returns the text, hint,
  solution and answer blanks.
- `math.ts` parses formulas with math.js (`mathjs/number`: no units,
  matrices or complex numbers), rewrites juxtaposition the way WeBWorK reads
  it (a non-function name before parentheses is a product, `x(x+1)`; an
  unknown name made of known ones is their product, `xy`; numbers side by side
  multiply), whitelists node types, functions and context
  variables, evaluates the tree itself and makes TeX with math.js `toTex`
  (always valid TeX: a space after every control word that precedes a letter;
  variables italic as in WeBWorK, `{dr}`, `x_{1}`, Greek names as letters).
- `reduce.ts` is `->reduce`: WeBWorK's common reduction rules on the math.js
  tree (`0*x`, `1*x`, `x^1`, `x+0`, `x + -y`, `x - -y`, `-1*x`, ...).
- `values.ts` holds the MathObjects (Real, Formula, List, Interval, Vector,
  Point, Matrix) and contexts (Numeric: `x`; Interval: `x`; Vector and
  Matrix: `x, y, z`). Matrices are typed `[[1, 2], [3, 4]]` (or `[1, 2]`, one
  row), checked entry by entry and typeset as `bmatrix`; `matrix.ts` has the
  numeric arithmetic the Perl side offers (sums, products, transpose, det,
  inverse). In
  the Vector context `(a, b)` is a Point (so a vector typed with round
  brackets gets "Your answer isn't a vector (it looks like a point)") and
  `3i - 2j + k` is a Vector (i, j, k unless declared; checked to be linear).
- `check.ts` grades like MathObjects: reals with relative tolerance 0.001
  (absolute 1e-12 below 1e-14; `tolType => 'absolute'` supported; values
  below `zeroLevelTol` are 0, also when shown); formulas
  at 5 random points per variable in [-2, 2], skipping points where the
  correct formula is undefined, the same points on every check; lists in any
  order with partial credit (matched / larger length); intervals by brackets
  and endpoints; vectors by dimension and coordinates. Answers of the wrong
  kind get WeBWorK's "Your answer isn't a number (it looks like a formula)".
  Shown numbers have WeBWorK's six significant digits, or as many as the
  context's tolerance needs for the shown answer to check correct.
- `ProblemView.tsx` shows the problem with KaTeX, inputs (Enter checks),
  the live preview of what was typed, per-blank feedback and a score.
  `ProblemText.tsx` renders the PGML: an input carries only a small verdict
  mark, and its preview and verdict go under the paragraph, so text after a
  blank (`[_] m/s`) stays next to it; inline math or a blank and the
  punctuation after it share a nowrap span (KaTeX may still break inside);
  inputs turn font ligatures off (`<-2` is not an arrow). The
  seed lives in `sessionStorage` per document and problem, so a reload keeps
  the version and "New version" replaces it.

The exact subset (and what it rejects) is specified in `demos/README.md`.
`web/src/webwork/content.test.ts` runs every `.pg` under `demos/` with 25
seeds, requires a hint and a solution, grades each answer against its own
text form, renders every piece of math and every answer's TeX with KaTeX, and
checks that every `\pgproblem` names an existing file.

### Sharing the engine

There is one engine (worker, view, canvas) and the playground stays mounted
on every page. `project/lease.ts` lends it to the demos:

- `engineLease.acquire` (on entering `#/demos`) pauses, remembers the tool,
  the session annotations and the view, switches to orbit so no drawing tool
  writes into the playground's script, and clears the annotations.
- While held, the playground does not send its script (`Playground.tsx`) or
  its files (`syncFiles.ts`) to the engine. The editor texts and the project
  files themselves are never written, so nothing counts as an edit.
- `engineLease.show(scene)` loads a chapter's scene and files (skipped when
  that scene is already shown); it resolves once the newest load has
  evaluated a frame, which thumbnails wait for before rendering.
- `engineLease.release` (on leaving `#/demos`) sends the playground's script
  and current files again and restores the tool, the annotations and the
  view. After "Open in Playground" (`handOver`) the old annotations and view
  are dropped, since the work they belonged to was replaced.

## 12. Embedding

`?s=<payload>#/embed?<options>` shows a shared project's Render view filling
the page, for `<iframe>`s on other sites. The payload is a share link's
(R29), decoded by the same `decodePayload`; old share links are unchanged.
`main.tsx` picks the page before anything loads: the embed
(`embed/startEmbed.tsx`) creates an engine and nothing else, so the file
store, the editor texts, history, backups and the project session are never
touched, no IndexedDB database is opened and the "Restore my previous work"
banner cannot appear. Changing the hash between the embed and the app
reloads the page.

Modules: `options.ts` parses and writes the route's options (`start` is
`EmbedOptions.launch`, since `start` there is the time),
`sharedProject.ts` decodes the payload, `useEmbedPlayer.ts` drives the
engine (theme, loop, start, autoplay), `EmbedControls.tsx` is the overlay
bar and the Open link, `EmbedPoster.tsx` / `usePoster.ts` the poster,
`playerApi.ts` / `usePlayerApi.ts` the postMessage API, `EmbedPage.tsx`
puts them together; `snippet.ts` and
`pretext.ts` build the share code, `EmbedShare.tsx` is the Share tab.

The project goes straight into the engine (`setSource`, `setFiles`,
`setAnnotations`); `showWhenReady` moves to the start time and the shared
camera, then playback starts if `autoplay` is on. The overlay bar holds
play/pause, the clock, the scrubber and "Open in Traceability" (the share
link with `#/` and the theme the embed shows, new tab); it fades while
playing until the pointer returns, and drops the duration and the link's
label in narrow frames. A narrated project (`narration.vtt` in its files)
speaks and shows subtitles as in the app (section 9, Narration), with the CC
and voice buttons in the bar; the `captions=0` option starts with subtitles
off for that page without changing the viewer's stored choice.

| Parameter | Default | Values |
|---|---|---|
| `autoplay` | on | `1`/`0` (also `true`/`false`, `on`/`off`, `yes`/`no`) |
| `loop` | on | wraps at the end whatever the script's `looping` (`Engine.setLoop`) |
| `controls` | on | off hides the bar; a small "Open in Traceability" corner link shows on hover |
| `t` | 0 | start time in seconds |
| `theme` | `auto` | `auto` (the visitor's stored theme or system preference), `dark`, `light`; not stored |
| `interactive` | on | off ignores the pointer (no orbit or zoom) |
| `params` | on | off hides the Parameters panel; the payload's values still apply |
| `desc` | none | the scene description screen readers get, replacing the script's `t.description`; written only when edited in Share > Embed |
| `start` | `click` | `click` shows the poster of `t` with a play button and the title, and loads the 3D view only when pressed; `auto` loads it at once. `autoplay` applies once the view has started |

Unknown or malformed values fall back to the defaults; `embedHash` writes
`theme` always and the other parameters only where they differ from the
defaults. Share > Embed (`embed/EmbedShare.tsx`) edits these, the width and
the shape (Start has a "Use current time" button; Theme defaults to Auto,
which follows each reader, with Dark and Light to fix it), and shows the
live code with Copy; the Files
and Drawings options of the panel apply to its payload too. Workers static
assets send no `X-Frame-Options` or `frame-ancestors`, so no `_headers` file
is needed.

The code comes in two formats:

- HTML: `<iframe src=... title="<title>" width=... height=...
  style="border:0" allow="fullscreen" loading="lazy">`; the title (project
  name or `t.title`, else "Traceability 3D scene") names the frame for
  screen readers and the description is read inside it. Share > Embed shows
  the description (from `t.description`) in an editable field; an edit
  travels as `desc`.
- PreTeXt (`embed/pretext.ts`): `<interactive xml:id="<id>"
  iframe="<embed URL, &amp;-escaped>" width="100%" aspect="16:9"
  preview="images/<id>.png">` with `<shortdescription>` (the title),
  `<description><p>` (the description, when there is one) and
  `<instructions>` (how to start, orbit, use the keys and the bar, by the
  embed's options), the accessibility children PreTeXt's schema
  (`pretext-dev.rnc`, `Interactive`) allows, PreTeXt's server-iframe interactive. `@aspect`
  follows the shape; `@preview` is the static image PreTeXt prints in PDF
  and print output instead of taking its own headless screenshot. The ID
  field starts as the slug of the project name (or script title), must be
  an XML NCName (a letter or `_`, then letters, digits, `-`, `_`, `.`); an
  invalid entry is flagged and the code keeps the last valid id. The last id
  per project is remembered for the page session.

"Preview SVG" and "Preview PNG" save the view at the start time from the
current camera at the preview width and shape, in the embed's theme, as
`<id>.svg` / `<id>.png` (the PNG goes into the book's external images
folder). The SVG is always a poster; the PNG is rendered by the 3D view
when it runs (`Engine.renderStill`, switching the view's colours for the
still and back: exact lighting, annotation texture and labels), else it is
the poster rasterised. Share > Embed also shows the `embed.js` script tag
with Copy and the note "Optional: add this before </body> for lazy loading,
theme sync and scripting."

### Posters

Posters are `role="img"` SVGs whose `<title>` and `<desc>` carry the scene's
title and description; the embed's poster `<img>` has them as its `alt`.

`web/src/poster/` draws a frame as SVG with no GPU: `Engine.scriptFrame(t)`
returns the script stage's `Frame` bytes at `t` (waiting for a loading
script, leaving the playhead alone), `frame.ts` decodes the meshes, shapes,
strokes, keyframed camera and `t.view`, and `svg.ts` draws them:

- Camera: the frame's keyframed pose, else the given one (an embed's shared
  camera, Share's current camera), else the pose `camera::frame_model`
  picks (bounding sphere of model and drawing, yaw 0.6, pitch 0.45, margin
  1.15). Projection as `viewport/overlay/projection.ts` with the view's
  field of view (`style::fov`: 45 degrees, widened for `frameAspect`),
  perspective or orthographic; triangles nearer than the near plane (0.1)
  are dropped. A real-GPU blend of poster and live view at the same camera
  lines up exactly.
- Triangles of closed shapes (a volume) facing away are culled; the rest
  are painted back to front in 48 depth slabs, sorted by colour within a
  slab so runs of one colour share a `<path>` (relative coordinates, one
  decimal). Drawings count slightly nearer, for the view's depth bias.
  Flat views (`t.view.shading = 'flat'`) paint in index order, unlit.
- Shading per triangle mirrors the lit material: Bevy's Burley diffuse and
  GGX specular (roughness 0.55) under the key and fill lights and the
  ambient light of `scene.rs` at the default exposure, Khronos PBR Neutral
  tone mapping, sRGB; unlit drawings (text, flat shapes) keep their
  colours. Colours are rounded to steps of 3/255.
- Opaque triangles grow 0.4 px at their edges to hide anti-aliasing seams.
  The ground grid is drawn under the scene; `pl:stroke` lines and the
  user's strokes are mapped from UV onto every shape holding the UV (the
  annotation texture is shared) and drawn on the faces that face the
  camera. Labels and callouts (HTML in the view) are not drawn.

The default torus is about 90 KB at 640 x 360 (seashell 150 KB, orrery
130 KB), drawn in 50-300 ms. `posterPng` rasterises one through an `<img>`
and a canvas.

An engine created with `deferView` leaves the view's wasm alone (status
`idle`, or `unsupported` at once where `isSecureContext` or `navigator.gpu`
is missing) until `startView()`. A click-to-start embed creates its engine
that way: before the click it loads only the script stage and draws the
poster (`embed/usePoster.ts`, redrawn when the frame is resized or the theme
changes). After the click the loading screen and the live view follow.
Without WebGPU (or when the view fails) any embed shows the poster with the
reason and "Open in Traceability" as a caption instead of an empty panel.

### Player API

An embed listens to `message` events from `window.parent` only (any
origin: embeds are public) and posts replies and events to it with target
`*` (`embed/playerApi.ts`, wired by `embed/usePlayerApi.ts`). Every message
carries `traceability: 2` (section Player API).

Commands: `{ traceability: 2, id?, command, ...args }`, answered with
`{ traceability: <the command's version>, type: 'reply', id, ok: true,
result? }` or `{ ..., ok: false, error }`. Version 2 added `setCaptions`,
`setVoice` and the narration fields of the state; version 1 commands are
still accepted, events carry 2.

| Command | Arguments | Does |
|---|---|---|
| `play` | | plays; a click-to-start embed starts its view and plays once it shows the start time |
| `pause` | | pauses |
| `start` | | starts the view of a click-to-start embed without playing |
| `seek` | `time` (s) | moves the playhead |
| `setTheme` | `theme`: `auto`, `dark`, `light` | switches the colours (not stored) |
| `setCamera` | `view`: `reset`, `fit`, `front`, `back`, `left`, `right`, `top`, `bottom`, `iso` | camera preset |
| `setParam` | `name`, `value` | sets a script parameter; `unsupported` while embeds have none |
| `setCaptions` | `on`: boolean | shows or hides a narrated project's subtitles (not stored) |
| `setVoice` | `muted?`, `speaker?` (0-903), `speed?` (0.75-1.5) | the narration's voice (not stored) |
| `getState` | | `result`: `{ time, duration, playing, started, status, title, theme, narrated, captions, voice }` |

Events: `{ traceability: 1, type: 'event', event, data }`: `ready` (the
script loaded, with the state), `play`, `pause`, `timeupdate` (`{ time,
duration }`, at most every 250 ms while playing and once when the time
settles), `ended`, `paramchange` (`{ name, value }`), `resize` (`{ width,
height }` of the embed's document) and `error` (`{ message, line }` for
script errors, `{ message, status }` when the view is unavailable).

### Host script

`web/public/embed.js` is served as-is at `/embed.js` (plain ES2017, no
build step, no dependencies). Site owners add `<script
src="https://tr.jpld001.workers.dev/embed.js" defer></script>` once before
`</body>`. It finds Traceability iframes (`data-traceability`, or a `src` /
`data-src` on the script's own origin with an `#/embed` hash, also ones
added later) and:

- loads `data-src` into `src` when the frame comes within 300 px of the
  viewport;
- pauses players that scroll out of view and resumes them when they come
  back (`data-keep-playing` opts out);
- for embeds with `theme=auto`, follows the page: `data-darkmode="disabled"`
  or `dark-mode` / `dark` classes and `data-theme` / `data-bs-theme` on
  `<html>` (PreTeXt toggles `dark-mode` and is light without it), else
  `prefers-color-scheme`, live (`data-theme-sync="off"` opts out);
- calls `window[iframe.dataset.listeners]`, else
  `window.traceabilityListeners`, with a player once the embed is ready
  (GeoGebra's `appletOnLoad` pattern). A player has `id` (the iframe's id
  or `traceability-<n>`), `element`, `play()`, `pause()`, `seek(t)`,
  `setTheme(mode)`, `setCamera(view)`, `setParam(name, value)`,
  `setCaptions(on)`, `setVoice({ muted, speaker, speed })` and
  `getState()` (Promises of the replies) and `on(event, fn)` / `off`.
  `Traceability.get(idOrElement)` and `Traceability.players()` find them.
  Commands sent before the embed is ready wait for it; a frame that was
  ready before the script ran is found by polling `getState`.

The 3D view needs WebGPU, which exists only in secure contexts; an iframe
is secure only when every ancestor page is (https, or localhost). In an
insecure context `ViewHost.start` reports "3D needs a secure page: the page
embedding this must be served over https (or localhost)." (top level: "open
Traceability over https") before checking `navigator.gpu`, and the embed
puts its "Open in Traceability" link under the message, over the scene's
poster when the script could draw one.

### Loading screen

While the view starts, `viewport/RenderStatus.tsx` covers the render area
(Playground Render tile, Textbooks reader, embed) with the Tr mark, a stage
label and a bar: "Downloading renderer (x.x of y.y MB)" while
`compileView` counts the wasm's bytes through a `TransformStream` into
`WebAssembly.compileStreaming`, then "Compiling" and "Starting the GPU"
(indeterminate) until the view reports `ready`, i.e. its first frame on
screen, when it fades out. The total is the response's `Content-Length`
when it is not compressed, else the wasm size Vite reads at build time
(`__VIEW_WASM_BYTES__`); without either the bar is indeterminate.
`EngineState.progress` carries the stage. The screen appears only after
150 ms (cached loads never show it), and drops its fades under
`prefers-reduced-motion`. Failures (no WebGPU, insecure page, crash) show
in the same panel.

Headless browsers: Chromium launched with `--enable-unsafe-webgpu
--enable-unsafe-swiftshader --use-webgpu-adapter=swiftshader` gets a
SwiftShader adapter and renders embeds and the playground. Software
adapters present by readback (`engine/readback.ts`): presenting their
WebGPU canvas lost the device in headless Chromium ("Could not find
SharedImageBackingFactory ... WebgpuSwapChainTexture"). Off-screen stills
(Export PNG, the preview PNG, `\pview` figures, Textbooks covers) render
there too: while a still is in progress the view asks for its next update
when the GPU has finished the previous frame (`onSubmittedWorkDone`), not on
every animation frame. SwiftShader draws a few frames a second, so updating
at 60 Hz queued seconds of frames ahead of the still's buffer mapping, which
then never resolved in time. Live interaction is not paced: after a few
seconds of playback on SwiftShader the queue still takes longer than a
still's 15 s timeout to drain. `just check-stills [url]` (against a running
dev server, default port 5173) renders two stills under SwiftShader in
headless Chromium and fails unless they come back sized right and not blank.

## 13. Conventions

- Rust 2024, TypeScript strict, React function components.
- Build steps are `just` recipes; their shell is POSIX `sh`.
- No section-separator comments; split files instead.
- Prefer a maintained library to hand-written code.
- Tests: `cargo test` for the script stage on the host (the Lua API,
  tessellation, measurements, OBJ); `npm test` (Vitest), `npm run typecheck`
  and `npm run build` for the web app.
