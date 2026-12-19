-- The gradient and graphs
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"), drawing on _2017/gradient.py
-- (ShowGradient, TakePartialDerivatives) of github.com/3b1b/videos.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order, one module per scene under parts/.
-- gradient.py holds only the formula scenes (ported in parts 02 and 03);
-- the video's graphs and fields were drawn live in a 3D grapher, so the
-- other parts are built from the captions in the same manim style. Each
-- part starts a timeline section at the moment its scene starts in the
-- video (`source`), so the narration (the video's captions) stays with
-- the pictures.
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'The gradient and graphs', fit = 'contain', frame_width = 10 })
scene:describe('The bowl z = x^2 + y^2 and its gradient (2x, 2y): the partial derivatives, the gradient '
  .. 'field pointing away from the origin, a hiker heading straight uphill, then a two-peaked graph whose '
  .. 'gradient arrows point uphill with lengths giving the steepness.')

for _, part in ipairs({
  '01-graph-of-function', '02-show-gradient', '03-take-partial-derivatives', '04-gradient-field',
  '05-steepest-ascent', '06-second-example', '07-why-partials',
}) do
  require('parts.' .. part)(scene)
end

-- The narration ends at 6:11 ("See you next video").
scene:sync(372)

scene:install()
