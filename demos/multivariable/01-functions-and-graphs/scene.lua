-- Introduction to 3d graphs
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus), with ShowSimpleMultivariableFunction from
-- _2017/gradient.py of github.com/3b1b/videos. CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- A port of the video in its order, one module per scene under parts/.
-- The video was drawn for Khan Academy and 3b1b/videos holds only one of its
-- scenes (part 02); the others are built from the captions in the same
-- manim style (3D axes, a meshed surface, a turning camera), as each part's
-- header says. Each part starts a timeline section at the moment it starts
-- in the video (`source`), so the narration (the video's captions) stays
-- with the pictures.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Introduction to 3d graphs', fit = 'contain' })
scene:describe('The graph of f(x, y) = x squared plus y squared, a bowl over the xy-plane; '
  .. 'the 2D graph of x squared for comparison, the point (1, 2, 5) plotted in space, '
  .. 'many points filling in the surface, and the surface squashed by one half and one twelfth.')

local ctx = {}
for _, part in ipairs({
  '01-three-d-graph', '02-show-simple-multivariable-function', '03-pictured-graph',
  '04-two-d-graphs', '05-plotting-a-triplet', '06-points-make-a-surface',
  '07-scaling-the-outputs', '08-not-every-function-is-a-graph', '09-other-visualizations',
}) do
  require('parts.' .. part)(scene, ctx)
end

-- The video (and its narration) ends at 7:06.
scene:sync(426)

scene:install()
