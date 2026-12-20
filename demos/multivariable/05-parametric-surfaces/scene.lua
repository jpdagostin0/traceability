-- Parametric surfaces
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy), with 3Blue1Brown's scenes in
-- _2015/ka_playgrounds/parametric_curves.py and _2020/surface_play.py of
-- github.com/3b1b/videos. CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order, one module per step under parts/. The
-- lesson itself was drawn on a blackboard and a 3D grapher, which have no
-- Scene class in 3b1b/videos: those parts are built from the captions in
-- the same manim style, and the two scene classes that exist (the
-- parametric-curve playground and EarthMorph) are ported as they are. Each
-- part starts a timeline section at its moment in the video (`source`), so
-- the scene keeps the video's pace and the narration (the video's captions)
-- stays with the pictures.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Parametric surfaces', fit = 'contain', frame_width = 10, frame_height = 10 })
scene:describe('The function F(t, s) = (3 cos t + cos t cos s, 3 sin t + sin t cos s, sin s) evaluated at '
  .. '(0, pi), then with s held at pi (a circle of radius two) and t held at 0 (a circle of radius one); '
  .. 'the second circle sweeps around the z-axis into a torus, and a globe morphs into that torus.')

for _, part in ipairs({
  '01-the-function', '02-test', '03-evaluate-point', '04-s-constant', '05-t-constant',
  '06-sweep-torus', '07-earth-morph',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 6:21.
scene:sync(381)

scene:install()
