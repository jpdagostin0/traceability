-- ShowGravityAcceleration helpers (staging.py): the ball with a
-- pondering pi creature inside, shared by the projectile scenes.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local P = {}

--- get_ball(): a grey ball with a small pondering Randolph in it.
function P.get_ball()
  local ball = m.Circle({ radius = 0.25, stroke_width = 1, stroke_color = m.WHITE, fill_color = m.GREY,
    fill_opacity = 1 })
  local randy = m.Randolph({ mode = 'pondering' })
  randy:set_height(ball:get_height() * 0.75)
  randy:move_to(ball)
  ball = m.VGroup(ball, randy)
  return ball
end

--- A tracker's value at the drawn frame (or now while building).
function P.value(tracker) return tracker:get_value() end

--- rate function covering alpha 0..1 of a ShowCreation between
--- fractions a and b of the whole (manim's interpolate(t1/T, t2/T, alpha)).
function P.between(a, b) return function(t) return a + (b - a) * t end end

return P
