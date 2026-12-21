-- The multivariable chain rule: intuition
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "Multivariable chain rule
-- intuition" for Khan Academy, a blackboard video with no manim source
-- (_2018/mvcr.py's ComputationalNetwork is from a different lesson; this
-- video ends on its board).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A port of the video in its order, one module per step under parts/, on one
-- board (parts/board.lua): f takes the xy plane to a line, x(t) and y(t) take
-- a line t into the plane; a nudge dt causes dx = (dx/dt) dt and
-- dy = (dy/dt) dt, each moves f by a partial derivative times itself, and the
-- two changes add up to df. Dividing by dt gives the chain rule. Each part
-- starts a timeline section at its moment in the video (`source`), so the
-- narration (the video's captions) stays with the pictures.
local m = require 'manim'

local scene = m.Scene({
  title = 'The multivariable chain rule', fit = 'contain', frame_width = 10.5, frame_height = 11,
  -- The video's dark grey blackboard.
  background = 0x121212,
})

local board = {}
for _, part in ipairs({
  '01-the-picture', '02-nudges', '03-dx-dt', '04-partials', '05-total-change', '06-composing-nudges',
}) do
  require('parts.' .. part)(scene, board)
end

-- The narration ends at 7:44, with the video.
scene:sync(464)

scene:install()
