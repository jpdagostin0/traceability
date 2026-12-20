-- SetAsideSeekingSolution (wordy_scenes.py): "find an exact solution"
-- shrinks away for "what is theta(t)'s personality?", with a pair of
-- eyes on the theta looking around.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- manim's Eyes: two small white eyes with pupils looking at `target`.
local function eyes_at(theta_pos, look, height, closed)
  local g = m.VGroup()
  for _, dx in ipairs({ -0.6, 0.6 }) do
    local center = theta_pos + m.vec(dx * height, 1.6 * height, 0)
    local eye = m.Ellipse({ width = height, height = closed and 0.1 * height or 1.3 * height,
      fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 }):move_to(center)
    g:add(eye)
    if not closed then
      local d = look - center
      local n = math.sqrt(d[1] * d[1] + d[2] * d[2])
      if n > 0 then d = d / n * (0.25 * height) end
      g:add(m.Circle({ radius = 0.25 * height, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
        :move_to(center + d))
    end
  end
  return g
end

return function(scene)
  scene:section("Theta's personality", { source = 645 })
  C.reset(scene)
  local ode = C.get_ode():to_edge(m.UP)
  local q1 = m.TexText('Find an exact solution'):set_color(m.YELLOW):scale(1.5)
  q1:next_to(ode, m.DOWN, m.MED_LARGE_BUFF)
  local q2 = m.Tex('\\text{What is }' .. C.THETA .. "(t)\\text{'s personality?}"):scale(1.5)
  q2:next_to(ode, m.DOWN, m.MED_LARGE_BUFF)
  scene:add(ode, q1)
  scene:wait()
  local q1_target = q1:copy():scale(0.3):to_corner(m.UR, m.MED_SMALL_BUFF)
  scene:play(m.Transform(q1, q1_target))
  scene:play(m.FadeIn(q2, { shift = m.DOWN }))
  local lo, hi = q2:get_bounds()
  local theta_pos = m.vec(lo[1] + 0.47 * (hi[1] - lo[1]), hi[2] - 0.1, 0)
  local h = 0.12
  local look = m.ValueTracker(0)
  local state = { closed_until = -1 }
  local eyes = m.always_redraw(function()
    local a = look:get_value()
    local target = q2:get_left() + (q2:get_right() - q2:get_left()) * a
    if a < 0 then target = ode:get_left() end
    return eyes_at(theta_pos, target, h, C.now(scene) < state.closed_until)
  end)
  scene:add(eyes)
  state.closed_until = scene.time + 0.3
  scene:wait(1)
  scene:play(m.ChangeValue(look, 0))
  scene:play(m.ChangeValue(look, 1))
  scene:wait()
  scene:play(m.ChangeValue(look, -0.01))
  scene:wait(20)
end
