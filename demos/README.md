# Textbooks

Textbook chapters with live scenes, shown in the app's **Textbooks** tab
(`#/textbooks`). Each chapter is a typeset text next to a running Lua scene; the
figures in the text are views of that scene, and the whole chapter opens in
the Playground as a project.

The chapters adapt the ideas and scenes of [3Blue1Brown](https://www.3blue1brown.com/)'s
videos by Grant Sanderson, whose scene code is published at
[3b1b/videos](https://github.com/3b1b/videos) under CC BY-NC-SA 4.0. The text
is our own writing and the scenes are reimplemented for this app, but they
are adaptations, so everything in this folder is licensed under the
[Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International
License](https://creativecommons.org/licenses/by-nc-sa/4.0/) (full legal code
in [LICENSE](LICENSE)). The rest of the repository, the app's code, is MIT.

Every chapter names the video and the source scene files it adapts in its
`meta.json`; the app shows that attribution under each chapter and in its
gallery card.

## Layout

```
demos/
  LICENSE                      CC BY-NC-SA 4.0 legal code
  series.json                  the books (series), in order
  <series>/<nn-slug>/
    meta.json                  title, order, attribution, thumbnail
    chapter.tex                the text, in the app's LaTeX dialect
    scene.lua                  the live scene
    ...                        anything else: Lua modules, images, data
```

Series: `linear-algebra` (Essence of Linear Algebra), `calculus` (Essence of
Calculus), `multivariable` (Multivariable Calculus). The folder name is the
two-digit chapter number and a slug; the number matches `order` in
`meta.json`.

### `series.json`

One entry per book, in the order the Textbooks home shows them:

```json
{
  "id": "linear-algebra",
  "title": "Essence of Linear Algebra",
  "description": "One line for the book's card on the Textbooks home.",
  "intro": "Two or three sentences for the book's landing page.",
  "credit": "3Blue1Brown's Essence of linear algebra series",
  "cover": "03-linear-transformations",
  "playlist": "https://www.youtube.com/playlist?list=..."
}
```

- `id`: the folder name under `demos/`.
- `credit`: what the book adapts; the landing page reads "Adapted from
  <credit> by Grant Sanderson ...".
- `cover`: optional; the chapter folder whose thumbnail is the book's cover
  (the first chapter's without it).
- `playlist`: optional.

### `meta.json`

```json
{
  "title": "Linear transformations and matrices",
  "series": "linear-algebra",
  "order": 3,
  "summary": "One or two sentences for the gallery card.",
  "level": "introductory",
  "sources": [
    { "file": "_2016/eola/chapter3.py", "url": "https://github.com/3b1b/videos/blob/master/_2016/eola/chapter3.py" }
  ],
  "video": { "title": "Linear transformations and matrices | Chapter 3, Essence of linear algebra", "url": "https://www.youtube.com/watch?v=kYB8IZa5AuE" },
  "thumbnail": { "time": 6, "camera": { "focus": [0, 0, 0], "yaw": 0, "pitch": 1.45, "radius": 9 } },
  "draft": true
}
```

- `level`: `introductory`, `intermediate` or `advanced`.
- `sources`: the 3b1b/videos files the scene adapts, with links into the
  repository. At least one.
- `video`: the 3Blue1Brown video the chapter follows.
- `thumbnail`: the moment the gallery card shows. `camera` is optional; the
  scene's camera keyframes at that time are used without it.
- `draft`: optional; the gallery labels drafts.

### `chapter.tex`

A document in the app's LaTeX dialect (the **LaTeX > Packages** dialog in the
Playground lists what is supported): `\section`, equations and `align`,
lists, `\pview[time=..., yaw=..., ...]` figures, which show the scene and move
the render there when clicked, the scene macros `\ptime` and
`\ptrack{name}`, and `\includegraphics{file}` for images in the chapter
folder. Write in a textbook voice, in your own words: the chapters adapt the
videos, they are not transcripts.

### `scene.lua`

A script for the current Lua API (`pipeline.conf`, `load`, `draw`; see the
Docs tab). It may `require` modules and read files from its own folder by
their path relative to the folder, the way a project's files work. Put the
camera moves the text relies on in `t.camera` keyframes, so figures and the
gallery thumbnail without an explicit camera follow them.

## Adding a chapter

1. Create `demos/<series>/<nn-slug>/` with `meta.json`, `chapter.tex` and
   `scene.lua`.
2. Fill in the attribution in `meta.json`: the video and every 3b1b/videos
   file you drew on.
3. Run `cargo test -p pipeline-script --test demos` (every scene loads and
   evaluates across its timeline) and `npm test` in `web/` (every chapter's
   files and metadata are valid).
4. Open `#/textbooks/<series>/<nn-slug>` in the dev server to read it.

The Vite build picks new folders up on its own; nothing else needs
registering.
