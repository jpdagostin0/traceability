-- Partial derivatives and graphs
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs", a
-- multivariable calculus lesson he made for Khan Academy. CC BY-NC-SA 4.0,
-- see demos/LICENSE.
--
-- A port of the video, one module per shot under parts/. The video was
-- drawn in graphing software, so there is no manim source for most of it:
-- the parts rebuild its shots from its captions in manim's 3D style (the
-- graph of f(x, y) = x^2 y + sin(y), slicing planes, slice curves, tangent
-- lines), and the algebra follows TakePartialDerivatives of _2017/gradient.py
-- (github.com/3b1b/videos). Each part starts a timeline section at the
-- moment its shot starts in the video (`source`), so the scene keeps the
-- video's pace and the narration (the video's captions) stays with the
-- pictures.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Partial derivatives and graphs', fit = 'contain', frame_width = 10 })
scene:describe('The graph of f(x, y) = x squared y + sin y with the point above (-1, 1). Vertical planes '
  .. 'y = 1 and x = -1 slice the graph into red curves whose tangent lines have the partial derivatives '
  .. 'as slopes, next to the algebra computing them.')

for _, part in ipairs({
  '01-graph-of-function', '02-partial-at-point', '03-locate-point', '04-take-partial-x',
  '05-slice-y-constant', '06-slope-along-x', '07-slice-x-constant', '08-take-partial-y',
  '09-slope-along-y', '10-graphs-not-the-only-way',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 6:54 ("see you next video").
scene:sync(414)

scene:install()
