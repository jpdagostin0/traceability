-- Linear combinations, span, and basis vectors
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (Essence of Linear Algebra, chapter 2; scenes in _2016/eola/chapter2.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video's scenes in their order, one module per manim Scene
-- class under parts/. Each part starts a timeline section at the moment
-- its scene starts in the video (`source`), so the scene keeps the video's
-- pace and the narration (the video's captions) stays with the pictures.
-- One VectorScene serves every part: seen from above it is the 2D plane,
-- and the camera tilts for the three-dimensional spans.
local m = require 'manim'
-- Arrows were YELLOW_C by default in the manim of the video.
m.config.arrow_color = m.YELLOW_C

local scene = m.VectorScene({ three_d = true, fit = 'contain', title = 'Linear combinations, span, and basis vectors' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES })

for _, part in ipairs({
  '00-opening-quote', '01-last-video', '02-coordinates-were-familiar', '03-coordinates-as-scalars',
  '04-coordinates-as-scalars-example2', '05-what-if-different-basis',
  '06-show-varying-linear-combinations', '07-name-linear-combinations',
  '08-linear-combinations-draw-lines', '09-linear-combinations-with-sum-copies',
  '10-when-vectors-line-up', '11-both-vectors-could-be-zero', '12-define-span',
  '13-animation-under-span-definition', '14-linear-dependent-vectors', '15-vectors-vs-points',
  '16-vectors-on-a-line', '17-vectors-in-the-plane', '18-how-to-think-vectors-vs-point',
  '19-span-as-points', '20-introduce-three-d-span', '21-ask-about-three-d-span',
  '22-three-d-vector-span', '23-linear-combination-of-three-vectors',
  '24-linear-combination-of-three-vectors-text', '25-varying-linear-combination-of-three-vectors',
  '26-span-cases-words', '27-third-vector-on-span-of-first-two', '28-span-cases-words-case-2',
  '29-third-vector-outside-span-of-first-two', '30-linear-dependent-words',
  '31-linear-dependent-equations', '32-check-your-understanding',
  '33-technical-definition-of-basis', '34-next-video',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 9:38 with the video.
scene:sync(580)

function pipeline.conf(t)
  -- Strokes and text read best unlit, as in the 2D videos.
  t.view.shading = 'flat'
end

scene:install()
