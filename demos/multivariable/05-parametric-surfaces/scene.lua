-- Parametric surfaces
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "Parametric surfaces"
-- (Multivariable calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order, one module per step under parts/. The
-- lesson was drawn on a board beside a 3D grapher (the grapher in the left
-- third of the screen, the formula and the work on the right), which have no
-- Scene class in 3b1b/videos: the parts rebuild that screen from the video
-- and its captions in manim style. Each
-- part starts a timeline section at its moment in the video (`source`), so
-- the scene keeps the video's pace and the narration (the video's captions)
-- stays with the pictures.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Parametric surfaces', fit = 'contain', frame_width = 10, frame_height = 10 })
scene:describe('The function F(t, s) = (3 cos t + cos t cos s, 3 sin t + sin t cos s, sin s) evaluated at '
  .. '(0, pi), then with s held at pi (a circle of radius two) and t held at 0 (a circle of radius one); '
  .. 'the second circle sweeps around the z-axis into a torus.')

for _, part in ipairs({
  '01-the-function', '02-test', '03-evaluate-point', '04-s-constant', '05-t-constant',
  '06-sweep-torus', '07-earth-morph',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 6:21.
scene:sync(381)

scene:install()
