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

local scene = m.VectorScene({ three_d = true, fit = 'contain', title = 'Linear combinations, span, and basis vectors' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES })

for _, part in ipairs({
  '00-opening-quote', '01-last-video', '02-coordinates-were-familiar', '03-coordinates-as-scalars',
  '04-coordinates-as-scalars-example2', '05-what-if-different-basis',
  '06-show-varying-linear-combinations', '07-name-linear-combinations',
  '08-linear-combinations-draw-lines', '09-linear-combinations-with-sum-copies',
  '10-when-vectors-line-up', '11-both-vectors-could-be-zero', '12-define-span',
  '13-animation-under-span-definition', '14-linear-dependent-vectors',
}) do
  require('parts.' .. part)(scene)
end

-- The narration so far ends here.
scene:sync(283)

function pipeline.conf(t)
  -- Strokes and text read best unlit, as in the 2D videos.
  t.view.shading = 'flat'
end

scene:install()
