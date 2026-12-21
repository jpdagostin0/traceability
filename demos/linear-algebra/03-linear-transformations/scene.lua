-- Linear transformations and matrices
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices" (Essence
-- of Linear Algebra, chapter 3; scenes in _2016/eola/chapter3.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- The narration ends at 10:48; FinalSlide (the formal definition) closes it.
local m = require 'manim'
-- Arrows were YELLOW_C by default in the manim of the video.
m.config.arrow_color = m.YELLOW_C
-- Text set at its default size is 1.16 times manimgl's in this video
-- (titles, labels and formulas measured on it).
m.config.font_size_for_unit_height = 124
-- Words in speech and thought bubbles were smaller (measured: 0.81 of the
-- other text).
local speech_bubble = m.SpeechBubble
function m.SpeechBubble(content, opts)
  if type(content) == 'string' then content = m.TexText(content, { font_size = 39 }) end
  return speech_bubble(content, opts)
end

local scene = m.Scene({ title = 'Linear transformations and matrices' })

for _, part in ipairs({
  '00-opening-quote', '01-introduction', '02-postpone-higher-dimensions',
  '03-matrix-vector-mechanical-multiplication', '04-describe-transformation',
  '05-why-confuse-with-terminology', '06-transform-just-one-vector', '07-transform-many-vectors',
  '08-transform-many-vectors-as-points', '09-transform-infinite-grid',
  '10-transform-infinite-grid-with-background', '11-apply-complex-function',
  '12-exponential-transformation', '13-crazy-transformation', '14-look-to-word-linear',
  '15-introduce-linear-transformations', '16-simple-nonlinear-transformation', '17-moving-origin',
  '18-sneaky-nonlinear-transformation', '19-sneaky-nonlinear-transformation-explained',
  '20-grid-lines-remain-parallel', '21-rotation', '22-yet-another-linear-transformation',
  '23-follow-i-hat-j-hat', '24-track-basis-vectors-example', '25-watch-many-vectors-move',
  '26-now-without-watching', '27-deduce-result-with-general-coordinates',
  '28-matrix-vector-multiplication', '29-matrix-vector-multiplication-abstract',
  '30-columns-to-basis-vectors', '31-describe-90-degree-rotation', '32-describe-shear',
  '33-other-way-around', '34-deduce-transformation-from-matrix', '35-linearly-dependent-columns',
  '36-summary', '37-next-video', '38-final-slide',
}) do
  require('parts.' .. part)(scene)
end

scene:sync(648)

scene:install()
