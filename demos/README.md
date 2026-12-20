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
    problems/<name>.pg         exercises, as WeBWorK problems
    narration.vtt              what the scene's voice says, as timed cues
    ...                        anything else: Lua modules, images, data
```

Series: `linear-algebra` (Essence of Linear Algebra), `calculus` (Essence of
Calculus), `multivariable` (Multivariable Calculus),
`differential-equations` (Differential Equations), adapted from
3Blue1Brown, and `engineering` (Engineering Projects), written for
Traceability: a book without a `credit` in `series.json` is original work, and
its chapters' `meta.json` have no `sources` or `video`. The folder name is the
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
  "description": "One sentence on what the render shows, for screen readers.",
  "level": "introductory",
  "sources": [
    { "file": "_2016/eola/chapter3.py", "url": "https://github.com/3b1b/videos/blob/master/_2016/eola/chapter3.py" }
  ],
  "video": { "title": "Linear transformations and matrices | Chapter 3, Essence of linear algebra", "url": "https://www.youtube.com/watch?v=kYB8IZa5AuE" },
  "thumbnail": { "time": 6, "camera": { "focus": [0, 0, 0], "yaw": 0, "pitch": 1.45, "radius": 9 } },
  "draft": true
}
```

- `description`: what the render shows, in one sentence of at most 240
  characters: its text alternative, read by screen readers with the title.
  Describe what is on screen and how it changes, not the chapter's argument.
- `level`: `introductory`, `intermediate` or `advanced`.
- `sources`: the 3b1b/videos files the scene adapts, with links into the
  repository. At least one.
- `video`: the 3Blue1Brown video the chapter follows.
- `thumbnail`: the moment the gallery card shows. `camera` is optional; the
  scene's camera keyframes at that time are used without it.
- `draft`: optional; the gallery labels drafts.
- `narration`: `"video"` when `narration.vtt` is the video's own captions
  (a port, see [Porting a video](#porting-a-video)); the reader's
  attribution then says so and the speech cap is 4.5 words per second.

### `chapter.tex`

A document in the app's LaTeX dialect (the **LaTeX > Packages** dialog in the
Playground lists what is supported): `\section`, equations and `align`,
lists, `\pview[time=..., yaw=..., ...]` figures, which show the scene and move
the render there when clicked, the scene macros `\ptime` and
`\ptrack{name}`, and `\includegraphics{file}` for images in the chapter
folder, and the amsthm environments (`definition`, `theorem`, `example`,
`proof`, ...). A chapter is a textbook chapter on its topic in our own words,
with definitions, theorems and proofs, worked examples and exercises; the
video is an illustration beside it, not its outline. Chapters have no
abstract (the cards' blurb is `meta.json` `summary`).

The start of each (sub)section the video covers is tied to the scene with
`\atsection{<timeline section>}` or `\at{<scene seconds>}`, so the reader
scrolls the text with the video; questions go in the flow with
`\pgproblem{name}` and `\begin{exercise}`. See [Chapter text for ported
videos](#chapter-text-for-ported-videos).

### `scene.lua`

A script for the current Lua API (`pipeline.conf`, `load`, `draw`; see the
Docs tab). It may `require` modules and read files from its own folder by
their path relative to the folder, the way a project's files work. Put the
camera moves the text relies on in `t.camera` keyframes, so figures and the
gallery thumbnail without an explicit camera follow them.

### Narration: `narration.vtt`

What the scene's voice says, as [WebVTT](https://w3c.github.io/webvtt/) cues
on the scene's timeline (cue times are scene seconds). The reader speaks each
cue with a text-to-speech voice when the scene plays and shows it as a
subtitle; the transcript of all cues is in the page too, so the browser can
translate it.

```
WEBVTT

00:00.500 --> 00:05.000
A circle of radius r, cut into thin rings.

00:05.500 --> 00:11.000
Unroll each ring and it is almost a rectangle: its length is two pi r.
```

- In an original chapter, write it in our own words, like the chapter: it
  follows what the scene shows at that moment. In a port (`"narration":
  "video"` in `meta.json`) it is the video's captions, retimed with
  `just narrate` (see [Porting a video](#porting-a-video)).
- Spoken English only: maths as words (`x squared`, `e to the i t`,
  `the integral of f from a to b`), no TeX, markup or symbols.
- At most 3 words per second of cue (the voice speaks about 3.5; 4.5 in
  ports, where the scene holds while a long cue finishes) and 200
  characters per cue (two subtitle lines); cues in order, not overlapping,
  within the scene's duration. Leave silence where the picture should speak.
- `npm test` checks all of this.
- Punctuate as spoken: the voice pauses and inflects at commas and full
  stops. A cue may stop mid-sentence (captions do): a cue that doesn't end
  with `.`, `?` or `!` is spoken together with the cues finishing its
  sentence (up to four, at most 1 s apart) as one utterance, while each cue's
  subtitle still shows in turn; end every finished sentence with its mark.

### Exercises: `problems/<name>.pg`

Exercises are [WeBWorK](https://openwebwork.org/) problems, one per file in
the chapter's `problems/` folder (lowercase name, digits and dashes), placed
in `chapter.tex` with `\pgproblem{<name>}` where the text has prepared the
question (in its own paragraph, after the passage it tests), or after
`\section*{Exercises}` at the end:

```latex
... so the total error is proportional to $dr$.

\pgproblem{ring-error}
```

A problem file the text does not place is still shown, under "More
exercises" at the end of the chapter, and `npm test` lists it as a warning
(not a failure) so the content passes can place it.

The reader numbers them Exercise 7.1, 7.2, ... and shows answer blanks with
a live preview, Check, Show hint, Show answer and New version (the PDF
export prints the version on screen with blank lines, and Compiled > Include
answers adds the answers and solutions at the end; hints never print). They are
written in a **subset of PG and PGML** that a real WeBWorK server accepts as
it is, so a problem can be copied into a WeBWorK course or a PreTeXt book.
Anything outside the subset is an error naming the line (shown in the page
and failing `npm test`); nothing is silently dropped. Every problem needs a
hint and a solution. `demos/calculus/07-limits/problems/` and
`demos/multivariable/03-gradient/problems/` are worked examples.

```perl
## Attribution comment (CC BY-NC-SA 4.0, see demos/LICENSE).
DOCUMENT();
loadMacros('PGstandard.pl', 'PGML.pl', 'MathObjects.pl', 'PGcourse.pl');
TEXT(beginproblem());

Context('Numeric');
$a = random(2, 5, 1);
$ans = Compute("3*$a/2");

BEGIN_PGML
Evaluate [`\lim_{x \to [$a]} \frac{x^3 - [@ $a**3 @]}{x^2 - [@ $a**2 @]}`] = [_]{$ans}{8}
END_PGML

BEGIN_PGML_HINT
Factor numerator and denominator.
END_PGML_HINT

BEGIN_PGML_SOLUTION
... [`= [$ans]`].
END_PGML_SOLUTION

ENDDOCUMENT();
```

**File structure.** `DOCUMENT();` first and `ENDDOCUMENT();` last;
`loadMacros` with only `PGstandard.pl`, `PGML.pl`, `MathObjects.pl`,
`PGcourse.pl`; `TEXT(beginproblem());`. Code and PGML blocks run in file
order. Blocks: `BEGIN_PGML` ... `END_PGML` (any number; the problem text),
at most one `BEGIN_PGML_HINT` ... `END_PGML_HINT` and one
`BEGIN_PGML_SOLUTION` ... `END_PGML_SOLUTION`; each marker on its own line.
At least one answer blank, and blanks only in `BEGIN_PGML`.

**Perl.** Statements end with `;`. `$name = expr;` and `@name = (list);`
(optionally with `my`), `$name[i] = expr;`, `#` comments, and
`if (cond) { ... } elsif (cond) { ... } else { ... }`. Expressions: numbers,
`'single'` and `"double"` strings (`$name`, `${name}` and `$name[i]` with a
number or scalar index interpolate; `\n`, `\t`, `\$`, `\\` escapes),
scalars, array elements `$a[1]` (`$a[-1]` from the end), `scalar(@a)`,
`$#a`, lists `(1, 2, 3)` and ranges `(1..5)`, parentheses, `+ - * / % **`,
string `.`, comparisons `== != < > <= >=` (fuzzy, with the context's
tolerance, when a Real takes part, as MathObjects overloads them) and
`eq ne lt gt le ge`, `&& || !`, `and or not`, `cond ? a : b`. Arrays flatten
in calls (`list_random(@a)`). Arithmetic on plain numbers is Perl's; with a
Real or Formula operand the result is a MathObject (`2 * $f` is a Formula).
Not supported: hashes (`%h`, `$h{a}`), loops and `sub`, `@a` inside strings,
string repetition, regexes, heredocs.

**Functions.**

| Function | Meaning |
| --- | --- |
| `random(a, b, step = 1)` | one of a, a + step, ..., up to b |
| `non_zero_random(a, b, step = 1)` | the same, never 0 |
| `list_random(x, y, ...)`, `list_random(@a)` | one of the arguments |
| `scalar(@a)`, `join(', ', @a)` | Perl's: the number of elements, the elements joined |
| `Context('Numeric' \| 'Interval' \| 'Vector' \| 'Matrix')` | switch to a fresh context; `Context()` is the current one (Matrix has everything Vector has) |
| `Context()->variables->add(t => 'Real', ...)`, `->are(...)` | add or replace variables (Real only) |
| `Context()->flags->set(tolerance => 0.01, tolType => 'absolute', ...)` | flags `tolerance`, `tolType`, `zeroLevel`, `zeroLevelTol`, `num_points` |
| `Compute("...")` | parse in the current context: a vector `<...>` or `3i - 2j + k` (Vector context; `i j k` are the unit vectors unless declared as variables), a point `(a, b)` (Vector context), an interval (Interval context), a list (top-level commas), a formula, or a Real when it has no variables |
| `Formula("...")` | a formula (even without variables) |
| `Real(x)` | a number; `x` a number or a constant expression string |
| `List(a, b, ...)`, `List("a, b")` | a list (checked in any order) |
| `Interval("(a, b]")` | Interval context; `inf`/`infinity` endpoints must be open |
| `Vector(a, b, ...)`, `Vector("<a, b>")` | Vector context; coordinates numbers or formulas |
| `Matrix([[1, 2], [3, 4]])`, `Matrix([1, 2], [3, 4])`, `Matrix("[[1, 2], [3, 4]]")` | Matrix context; entries numbers or formulas; `[1, 2]` alone is one row |
| `$A + $B`, `$A - $B`, `$A * $B`, `2 * $A`, `-$A`, `$A->transpose`, `$A->det`, `$A->inverse`, `$A->element(i, j)` | matrix arithmetic on numeric matrices (`element` counts from 1) |
| `$f->eval(x => 2, ...)` | the formula's value as a Real |
| `$f->reduce` | the formula (or the formulas in a vector or list) with WeBWorK's reduction rules: `0*x`, `1*x`, `x^1`, `x^0`, `x+0`, `x/1`, `0/x`, `x + -y` → `x - y`, `x - -y` → `x + y`, `-1*x` → `-x`; so `Formula("$a y + $b z")->reduce` shows `z` when `$a = 0`, `$b = 1` |
| `sqrt abs sin cos exp log int` | Perl's numeric functions on numbers |

Not supported (each an error): `ANS`, `NAMED_ANS`, `ans_rule`, `BEGIN_TEXT`,
`SOLUTION`, `HINT`, other macro files and contexts (`Fraction`, `Point`,
`Complex`, ...), `->cmp`, `->D`, `->substitute` and other
methods, custom answer checkers.

**Formulas** (in `Formula`, `Compute`, `[: :]` and students' answers):
numbers, the context's variables (Numeric and Interval `x`, Vector and
Matrix `x, y, z`, plus those added), `+ - * / ^` and `**`, implicit multiplication (`2x`,
`3(x+1)`, `x y`, `x(x+1)`, `R (1 - cos(phi))`, `pi(2)`, `4 0.5`: a name that
is not a function, followed by parentheses, is a product, and so are numbers
side by side; `xy` is `x y` when `x` and `y` are variables and `xy` is not,
otherwise "Variable 'xy' is not defined"), parentheses, `pi`, `e`, and the
functions `sin cos tan sec csc cot asin acos atan arcsin arccos arctan sinh
cosh tanh exp ln log log10 sqrt abs` (`log` is the natural log, as in WeBWorK), arguments in
parentheses. Not supported: `|x|` bars (use `abs(x)`), `[ ]` as
parentheses, `!`, unknown names (a clear "Variable 'y' is not defined in
this context" error), interval unions `U`.

**PGML.** Paragraphs are separated by blank lines; lines of a paragraph
join with spaces.

| Markup | Meaning |
| --- | --- |
| `` [`...`] `` | inline TeX math (KaTeX) |
| ``` [``...``] ``` | display TeX math |
| `[: ... :]`, `[:: ... ::]` | a formula in calculator notation, typeset (inline, display) |
| `[$name]`, `[$a[1]]` | a variable or array element: as text, or as TeX inside math (formulas, vectors, intervals typeset) |
| `[@ expr @]` | a Perl expression of the subset, same rules |
| `[_]{$ans}`, `[_____]{$ans}`, `[_]{$ans}{10}` | answer blank: width = underscores (at least 5) or the second argument |
| `*bold*`, `_italic_` | emphasis |
| `[\|text\|]` | verbatim (code), e.g. how to type an answer |
| `>> text <<` | centred paragraph |
| `[% ... %]` | comment |
| `\*`, `\_`, `\[` | a literal character |

Not supported (each an error): lists (`* `, `- `, `1. `), headings (`#`),
rules (`---`), indented or preformatted blocks (four spaces, `: `, code
fences), right-aligned `>>` without `<<`, other substitutions than
`[$name]` and `[$a[i]]` (use `[@ ... @]`), tables, images.

**Answer checking**, as MathObjects does it: numbers within a relative
tolerance of 0.001 of the correct value (absolute 1e-12 near zero; values
below `zeroLevelTol`, 1e-12, such as `cos(pi/2)`, count and show as 0);
formulas agreeing at 5 random points in [-2, 2] per variable, skipping
points where the correct formula is undefined; lists in any order with
partial credit; intervals by brackets and endpoints; matrices, typed
`[[1, 2], [3, 4]]`, by size and entry by entry (shown as a `bmatrix`); vectors
coordinate by coordinate (`3i - 2j + k` is `<3, -2, 1>`, and fits a 2-D vector when there
is no k). A Real answer rejects a formula ("Your answer isn't a number
(it looks like a formula)"), a vector a point typed with round brackets
("Your answer isn't a vector (it looks like a point)"); a student's syntax
error is shown, not graded. Answers are compared with the exact value; shown
answers have six significant digits, or more when a tightened `tolerance`
needs them (so `Show answer` always checks correct). Ask for enough
significant digits, or allow an exact expression, when an answer is
irrational.

## Porting a video

A chapter can be a faithful port of its video: 3b1b/videos is CC BY-NC-SA
4.0 like this repository, and the video's captions are its narration.
`demos/calculus/01-essence-of-calculus` is the worked example (17 minutes
of video, 18 parts, about 1000 s of scene).

### One part per Scene class

1. Find the video's file in 3b1b/videos (`_2017/eoc/chapter1.py`) and list
   its `Scene` classes **in the order the video shows them**, which is not
   the file's order. Match each against the captions: note the video time
   (seconds) where it starts. Skip classes the video does not use
   (alternatives, thumbnails, `Patreon*`, end screens).
2. Port each class to `parts/<nn>-<kebab-name>.lua`, a module returning
   `function(scene)` that plays it on the shared `m.Scene()`. Start it with
   `scene:section('<what it shows>', { source = <video seconds> })` and
   `scene:clear()`, and add more `scene:section` calls at the beats of a
   long class (a section every 10-30 s). Keep the original's method order,
   names and constants; a method becomes a local function or a step in a
   helper module.
3. Shared base classes (`CircleScene`, `GraphScene` subclasses such as
   `AreaUnderParabola`) become helper modules in `parts/` (`circle.lua`,
   `parabola.lua`) required as `require 'parts.<name>'`, holding the
   `CONFIG` as defaults and one function per method, taking a state table.
   A later class that starts with `fast_forward_to_end_of_previous_scene`
   or `skip_animations` replays the helpers between
   `scene:force_skipping()` and `scene:revert_to_original_skipping_status()`.
4. `scene.lua` requires the parts in a list and runs them, then
   `scene:sync(<video seconds where the narration ends>)` and
   `scene:install()`.
5. Head every part with the attribution comment, the class it ports and a
   line on what it shows.

Translating the Python:

| manim (3b1b/videos) | Lua port |
| --- | --- |
| `self.play(A, B, run_time=2)` | `scene:play(A, B, { run_time = 2 })` |
| `mob.animate.shift(UP)`, `ApplyMethod(mob.shift, UP)` | `mob:animate():shift(m.UP)` |
| `TexMobject("a", "=", "b")`, `TextMobject` | `m.Tex('a', '=', 'b')`, `m.TexText(...)` (parts, `get_part_by_tex`, `set_color_by_tex`; `'{dA', '\\over', 'dx}'` splits work) |
| `VGroup(*[f(x) for x in xs])` | `m.VGroup(unpack(list))` |
| `mob[1:3]` | `m.VGroup(mob[2], mob[3])` (Lua indices start at 1) |
| `CONFIG = {...}`, `digest_config` | defaults in the helper module, `P.new(opts)` |
| `GraphScene` (`setup_axes`, `get_graph`, `get_riemann_rectangles_list`, `get_graph_label`, `get_vertical_line_to_graph`) | `m.GraphAxes(...)` and its methods |
| `PiCreature`, `Randolph`, `Mortimer`, `TeacherStudentsScene`, `SpeechBubble`, `Blink` | stand-ins in `creatures.lua`: `m.Randolph`, `m.Mortimer`, `m.TeacherStudents(scene)` (`teacher_says`, `student_says`, `play_student_changes`, `look_at`), `m.Blink` |
| `OpeningQuote`, `VideoSeries`, `Car`/`MoveCar` | `m.play_opening_quote`, `m.VideoSeries`, `m.Car`/`m.MoveCar` |
| `UpdateFromAlphaFunc`, `Homotopy`, `ApplyWave` | same names under `m.` |
| `VectorField`, `PhaseFlow`, `ApplyToCenters(PhaseFlow, mob, ...)`, `SurfaceMesh`, `ShowCreationThenDestruction` | `m.VectorField`, `m.PhaseFlow`, `m.ApplyToCentersPhaseFlow`, `m.SurfaceMesh`, `m.ShowCreationThenDestruction` |
| `ShowPassingFlash`, `VShowPassingFlash`, `FlashAround`, `FlashUnder`, `ShowCreationThenFadeOut`, `VFadeIn`/`VFadeOut`/`VFadeInThenOut` | same names under `m.` |
| `Arrow(a, b, path_arc=t)`, `CurvedArrow(a, b, angle=t)` | `m.CurvedArrow(a, b, { angle = t, buff = 0.25 })`, `m.CurvedArrow(a, b, { angle = t })` |
| `Cross(mob)`, `FullScreenFadeRectangle()`, `Cylinder(...)` | `m.Cross(mob)`, `m.FullScreenFadeRectangle()`, `m.Cylinder({ radius, height })` |
| `mob.match_x(other)`, `match_y`/`match_z`/`match_color`/`set_depth`/`match_depth` | `mob:match_x(other)`, ... |
| `Anim(mob, remover=True)` | `m.Anim(mob, { remover = true })` |
| `StreamLines(func, ...)`, `AnimatedStreamLines(lines, ...)` (2018 keywords or manimgl's `x_range`/`step_multiple`/`arc_len`) | `m.StreamLines(func, { ... })`, `m.AnimatedStreamLines(lines, { ... })` (add it: the clock starts then) |
| updaters reading `self.time` / `dt` | `m.frame_time(fallback)` inside `m.always_redraw` |
| `Underline`, `ChangeDecimalToValue`, `ShowIncreasingSubsets`, `DashedVMobject`, `ShowCreationThenFadeAround`, `GlowDot`, `ComplexPlane` | same names under `m.` |
| `temperature_to_color`, `Pendulum`/`ThetaVsTAxes`, `FourierCirclesScene`/`VectorClock`, `SpringMassSystem`, `get_complex_graph`/`z_to_color` | `m.temperature_to_color`, `m.Pendulum`, `m.FourierCirclesScene(scene)`, `m.SpringMassSystem`/`m.spring_motion`, `m.get_complex_graph` |
| `arrange_in_grid(h_buff=, v_buff=, aligned_edge=, fill_rows_first=False)` | `mob:arrange_in_grid({ h_buff, v_buff, aligned_edge, fill_rows_first = false })` |
| manimgl code (2020+ videos): `Tex(..., font_size=48)` | set `m.config.font_size_for_unit_height = 144` at the top of `scene.lua` (manimgl's sizes, 3/4 of the older ones) |
| `mob.become(other)` | `mob:become(other)` |

When the original uses something the Lua manim lacks, add it to
`crates/script/lua/manim/` with a test in `crates/script/tests/manim_*.rs`
and a stub in `lua/library/manim.lua` (then `just docs`), rather than working
around it in the chapter: every port after yours needs it too. Pi creatures
draw their moods (`change_mode` poses, lids and mouths, `look_at`, `Blink`)
like manim's PiCreature; animate mood changes inside the play
(`randy:animate():change_mode('hooray')`), since a bare `change_mode` jumps.

### Narration from the captions

The captions are `<id>.en.vtt` (manual) or `<id>.en-orig.vtt` (automatic)
from the video; prefer the manual ones. `just narrate` retimes them onto the
scene:

```sh
just narrate demos/<series>/<nn-slug>/scene.lua <id>.en.vtt --end <seconds> \
  > demos/<series>/<nn-slug>/narration.vtt
```

It loads the scene, reads its sections' `source` times and stretches every
caption cue in a section's stretch of the video linearly onto that section's
stretch of the scene. It joins cues that break a sentence (up to 200
characters), drops `[Music]`-style notes, inline tags and everything after
`--end` (sponsor and Patreon outros, "Submit subtitle corrections"), and
lengthens a squeezed cue into the gap after it to keep 4.5 words per second.
It prints any cue it cannot fit; give that part's `scene:wait` more time and
rerun. Rerun it after every change to the scene's timing, never edit cue
times by hand; check a few cues against the picture (the section starts
should line up with what the narration describes). Set `"narration":
"video"` in `meta.json`.

### Checks

- `cargo test -p pipeline-script --test demos` and `npm test` in `web/`
  (the narration rules, metadata and problems).
- Measure the scene natively: `cargo run --release -p pipeline-script
  --example bench -- --files demos/<series>/<nn-slug>
  demos/<series>/<nn-slug>/scene.lua` prints the
  load time, the Lua heap after load and while playing, the mean and slowest
  frame; `--at t1,t2` counts the triangles drawn. A 17-minute port loads in
  about 3 s with under 100 MiB of Lua heap (the runtime allows 256 MiB).
- Look at it: open the chapter in the dev server, jump through the
  timeline's sections and compare each with the video at its `source`
  time.
- Long scenes: an updater that rebuilds hundreds of mobjects each frame
  (Riemann rectangles following a slider) is the usual slow frame; build
  the mobjects directly from coordinates, as `get_riemann_rectangles` does.

## Chapter text for ported videos

A chapter's text is a **textbook chapter on the video's topic** that stands
on its own without the video, at the level of a good open textbook
(OpenStax Calculus, Active Calculus, Strang or Axler for linear algebra,
Strogatz for differential equations). It is not a retelling of the video:
the video is one illustration beside it. The reader shows the text beside
the scene and, while the scene plays, scrolls the text to the (sub)section
the video is on (marked by a bar in the left margin); text the video does
not cover is passed over. The models are
`demos/calculus/04-chain-rule-and-product-rule` and
`demos/linear-algebra/09-dot-products`; read both before writing one.

### Structure

Organise the chapter by the mathematics, not by the video's timeline:

1. A short motivation before the first section (no abstract, no heading).
2. Sections for the main ideas, each with:
   - **definitions** in `\begin{definition}[Name] ... \end{definition}`;
   - **results** stated precisely in `theorem`, `proposition`, `lemma` or
     `corollary`, each followed by a `proof` (or a careful derivation when a
     full proof is beyond the chapter's level; say so);
   - the video's **picture** as the intuition or the proof idea (a
     `\subsection{The picture: ...}` with its figures), not as the whole
     content;
   - **worked examples** in `\begin{example}`, several per main idea and of
     increasing difficulty, with full solutions and checked numbers (compute
     them in Python; numbers from the scene's constants where a figure shows
     them);
   - a checkpoint question (`\pgproblem` or `exercise`) where the idea has
     been prepared.
3. What a textbook chapter on the topic has even when the video does not:
   alternative notation (Leibniz form), general versions (longer chains, $n$
   dimensions), derived rules (quotient rule), standard inequalities
   (Cauchy--Schwarz), proofs from the definitions, **common mistakes** (a
   `remark` or a short subsection), **applications/connections**, and a
   pointer to what comes next.
4. `\section{Summary}` of the key results (a list or an `align*` of the
   formulas).
5. `\section*{Exercises}` with `\subsection*{Basic}`,
   `\subsection*{Conceptual}` and `\subsection*{Challenge}`.

Length follows from the content (the models have about 3,300-3,600 words by
`just chapter-check`'s count, which skips display math; 4,000-8,000 by
`wc -w`), not from the video's length. Own words throughout: the captions
are source material only, never copy or closely paraphrase Grant's
sentences. Exercises adapted from an open textbook must be compatible with
CC BY-NC-SA (OpenStax is CC BY-NC-SA 4.0 or CC BY 4.0) and named in the
header comment with the book, section and licence.

Header comment: the video, the 3b1b/videos file, that the scene ports it and
the text, proofs, examples and exercises are ours, the licence line, and a
note that anchors are coarse (copy the models' header).

### Theorem-like environments

Load `\usepackage{amsthm}` (the reader has them built in; `\newtheorem` is
accepted and ignored):

| Environment | Shows as |
| --- | --- |
| `definition` | boxed, green rule, "Definition 2.1" |
| `theorem`, `proposition`, `lemma`, `corollary` | boxed, shaded, italic body, "Theorem 2.2" |
| `example` | ruled at the left, "Example 2.3" |
| `remark`, `note` | unnumbered, italic head |
| `proof` | unnumbered, ends with ∎; `\begin{proof}[Proof of Theorem~\ref{thm:x}]` replaces the head |

The numbered ones share one counter per `\section` (like
`\newtheorem{theorem}{Theorem}[section]`); starred forms (`theorem*`) are
unnumbered. `\begin{theorem}[Chain rule]` adds a note to the head; a
`\label` inside the block makes `\ref` print its number. Keep anchors,
figures and questions outside these blocks.

### Anchors (coarse)

Put one anchor at the start of each textbook (sub)section that the video
covers, naming where the video starts on that idea:

```latex
\section{The chain rule}\label{sec:chain}

\subsection{Composition as a chain of number lines}\label{sec:lines}
\atsection{Function composition}

... text, figures, examples ...

\subsection{Proof of the chain rule}\label{sec:chain-proof}

... no anchor: the video does not prove it ...
```

- `\atsection{<name>}` names a timeline section, a `scene:section(name, ...)`
  of the scene (case and spacing are ignored); `\atsection[2]{<name>}` is the
  second section of that name. `\at{<scene seconds>}` names a scene time.
  Prefer `\atsection`: it survives retiming.
- Write the anchor right after the heading (and `\label`): it shows in the
  heading. A `\section` heading directly followed by an anchored
  `\subsection` belongs to that passage.
- A passage runs from its anchor to the next anchor **or to the next
  `\section`/`\subsection` heading without an anchor**, whichever comes
  first. Text under an unanchored heading (proofs, extra examples, the
  quotient rule, applications, the exercise set) belongs to no passage: the
  reader skips it while following, and its questions pause playback when the
  video moves on to the next passage. So put material the video does not
  cover under its own unanchored heading, and keep what the video covers
  under the anchored one.
- Expect about 10-25 anchors per chapter (the models: 15 and 14), not one per
  timeline section. Choose for each anchored (sub)section the timeline
  section where the video starts on that idea; it is fine that most timeline
  sections get no anchor.
- Anchors must go forwards in time, in document order, and name sections the
  scene has: `cargo test --test demos` fails otherwise. When the video treats
  ideas in an order the mathematics doesn't (the video does constant
  multiples after the product rule), either follow the video's order in that
  part of the chapter or leave the out-of-order part unanchored.
- Text before the first anchor (the motivation) shows while the video's
  opening plays.

### Questions

- `\pgproblem{name}` (a WeBWorK problem, above) in its own paragraph after
  the passage or example that prepares it; every `problems/*.pg` must be
  placed (unplaced ones show at the end and are listed by `npm test` and
  `just chapter-check`). Add new `.pg` problems where randomised answer
  checking helps (computations with numbers or formulas), following the
  Exercises spec above.
- `\begin{exercise} ... \end{exercise}` for questions without answer blanks
  (an argument, a proof, an explanation), with collapsed `\begin{hint}` and
  `\begin{solution}` inside. Every exercise needs a solution. Exercises and
  problems share one numbering (Exercise 4.1, 4.2, ...). Don't `\label`
  exercises (`\ref` can't print their chapter-prefixed numbers).
- At least 10 exercise boxes per chapter: checkpoints in the sections plus an
  end-of-chapter set graded basic, conceptual, challenge.
- "Pause at questions" stops when the video moves past the passage (or the
  uncovered text after it) that holds the question.

### Figures

`\pview[time=<scene seconds>, width=0.8]` in a `figure` with a `\caption`
shows the scene at that time; clicking it plays from there. Keep scene
figures where they illustrate the mathematics, inside an anchored passage
whose time span holds the figure's time (`just chapter-check` warns
otherwise). Pick the moment when the picture the caption describes is
complete, and check every figure's frame on the real GPU:

```sh
cd $TMPDIR/gpu-shoot   # the shared cage, see the skill reference
flock lock node reader-frames.mjs --port <dev port> \
  --page '#/textbooks/<series>/<nn-slug>' --times 106,152,235 --out $TMPDIR/frames
```

Look at each PNG (the render pane with the subtitle) and make the caption say
exactly what it shows; when a frame is mid-animation, move the time.

### Style

- Textbook voice: no "in this video", "Chapter 3 found", "so the next step
  is", no narration of the scene ("now the circle turns green"); say what
  the picture means. Refer to figures by `Figure~\ref{fig:x}`.
- Notation once, early (a `\subsection{Notation}` when the topic needs it).
- Display math short enough for the ~520 px reader column; split long lines
  with `align*`. Equations get `\label`s when referred to.
- Stick to constructs the typesetter supports (the LaTeX > Packages dialog
  lists them): `itemize`/`enumerate`/`description`, `tabular`, ``...'' quotes;
  there is no `center` environment.

### `just chapter-check`

```sh
just chapter-check calculus/04-chain-rule-and-product-rule
```

prints the scene's sections (scene time, video time, length), then the text
in document order: headings (those starting text the video does not cover
are marked "not in the video"), anchors with the words of their passage and
the minutes of video they span, figures with times and captions,
theorem-like blocks (■) and questions (?); then a summary: words (and how
many are in uncovered text), sections, figures, definitions, theorems,
proofs, examples, remarks, exercise boxes (and how many in the
end-of-chapter set), anchors and how many of the video's sections they
reach (information only). Warnings: unplaced problems, fewer than 10
exercise boxes, no `\section*{Exercises}`, no definition or theorem block,
more than 30 anchors, figures outside their passage. Errors (exit 1):
unknown section names, anchors going backwards, figures past the scene's
end.

## Adding a chapter

1. Create `demos/<series>/<nn-slug>/` with `meta.json`, `chapter.tex` and
   `scene.lua`.
2. Fill in the attribution in `meta.json`: the video and every 3b1b/videos
   file you drew on.
3. Run `cargo test -p pipeline-script --test demos` (every scene loads and
   evaluates across its timeline) and `npm test` in `web/` (every chapter's
   files and metadata are valid, and every problem runs with 25 seeds and
   accepts its own answers).
4. Open `#/textbooks/<series>/<nn-slug>` in the dev server to read it.

The Vite build picks new folders up on its own; nothing else needs
registering.
