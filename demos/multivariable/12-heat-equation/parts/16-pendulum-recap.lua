-- A recap of chapter 1 (its Pendulum scenes, _2019/diffyq/part1/pendulum.py):
-- a damped pendulum swings while its angle theta and angular velocity
-- omega, the handful of numbers that change, are read off beside it.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Chapter 1: a handful of numbers', 287)
  -- theta'' = -(g/L) sin(theta) - mu theta', stepped once with RK4.
  local g_over_L, mu, dt, duration = 9.8 / 3, 0.1, 1 / 60, 9.5
  local states, th, om = {}, 1.0, 0
  local function acc(a, w) return -g_over_L * math.sin(a) - mu * w end
  for k = 0, math.ceil(duration / dt) do
    states[k] = { th, om }
    local k1a, k1w = om, acc(th, om)
    local k2a, k2w = om + dt / 2 * k1w, acc(th + dt / 2 * k1a, om + dt / 2 * k1w)
    local k3a, k3w = om + dt / 2 * k2w, acc(th + dt / 2 * k2a, om + dt / 2 * k2w)
    local k4a, k4w = om + dt * k3w, acc(th + dt * k3a, om + dt * k3w)
    th = th + dt / 6 * (k1a + 2 * k2a + 2 * k3a + k4a)
    om = om + dt / 6 * (k1w + 2 * k2w + 2 * k3w + k4w)
  end
  local clock = m.ValueTracker(0)
  local top, length = m.vec(-2, 3, 0), 4.5
  local function state() return states[math.min(#states, math.floor(clock:get_value() / dt + 0.5))] end
  local ceiling = m.Line(top + m.LEFT * 1.5, top + m.RIGHT * 1.5, { color = m.GREY_B, stroke_width = 4 })
  local dashed = m.DashedLine(top, top + m.DOWN * length, { color = m.GREY_B, stroke_width = 2 })
  local pendulum = m.always_redraw(function()
    local a = state()[1]
    local bob = top + m.vec(length * math.sin(a), -length * math.cos(a), 0)
    return m.VGroup(m.Line(top, bob, { color = m.GREY_A, stroke_width = 3 }),
      m.Dot(bob, { radius = 0.3, color = m.GREY_BROWN, fill_opacity = 1 }))
  end)
  local readout = m.always_redraw(function()
    local s = state()
    local g = m.VGroup(
      m.Tex(string.format('\\theta = %.2f', s[1]), { color = m.BLUE }),
      m.Tex(string.format('\\dot{\\theta} = %.2f', s[2]), { color = m.RED }))
    g:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
    return g:move_to(m.vec(3.5, 1, 0))
  end)
  scene:add(ceiling, dashed, pendulum, readout)
  scene:play(m.ChangeValue(clock, duration, { run_time = duration, rate_func = m.linear }))
end
