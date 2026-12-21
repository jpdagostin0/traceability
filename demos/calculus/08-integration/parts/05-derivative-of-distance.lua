-- GivenDistanceWhatIsVelocity and DerivativeOfDistance, as the video shows
-- them inside Chapter2Wrapper's screen: chapter 2's SecantLineToTangentLine
-- with the derivative's definition in a box, the two-step distance graph
-- s(t), and the secant line over a step dt shrinking into the tangent.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'
local W = require 'parts.wrapper'

--- SecantLineToTangentLine.add_derivative_definition: ds/dt(t) =
--- (s(t + dt) - s(t)) / dt, a brace with dt -> 0, "Derivative" above, all
--- boxed and scaled by 0.7 with its upper left corner at `corner`.
local function derivative_definition(corner)
  local lhs = m.Tex('{ds', '\\over', 'dt}', '(t) =')
  lhs[1]:set_color(V.DISTANCE_COLOR)
  lhs[3]:set_color(V.TIME_COLOR)
  local frac = m.Tex('{s(t +', 'dt', ') - s(t)', '\\over', 'dt}')
  frac[2]:set_color(V.TIME_COLOR)
  frac[5]:set_color(V.TIME_COLOR)
  lhs:next_to(frac, m.LEFT)
  local brace = m.Brace(frac, m.DOWN)
  local dt_to_zero = brace:get_tex('dt', '\\to 0')
  dt_to_zero[1]:set_color(V.TIME_COLOR)
  local def = m.VGroup(lhs, frac, brace, dt_to_zero)
  local word = m.TexText('Derivative')
  word:next_to(def, m.UP, m.MED_LARGE_BUFF)
  def:add(word)
  local rect = m.Rectangle({ color = m.WHITE })
  rect:replace(def, nil, true)
  rect:scale(1.2)
  def:add(rect)
  def:scale(0.7)
  def:move_to(corner, m.UL)
  return def
end

return function(scene)
  scene:section('The derivative of distance is velocity', { source = 119 })
  scene:clear()
  local title, rect = W.frame()
  scene:add(title, rect)

  -- Built on the whole frame, then shrunk into the screen.
  local axes, graph, label, s = W.trajectory()
  local corner = axes:c2p(0.3, 108)
  if axes.y_axis_label_mob then axes.y_axis:remove(axes.y_axis_label_mob) end
  if axes.x_axis_label_mob then axes.x_axis:remove(axes.x_axis_label_mob) end
  local def = derivative_definition(corner)
  -- The axes map coordinates linearly: keep the whole frame's map, the
  -- secants are shrunk into the screen with everything else.
  local o = axes:c2p(0, 0)
  local ex, ey = axes:c2p(1, 0) - o, axes:c2p(0, 1) - o
  local function c2p(x, y) return o + ex * x + ey * y end
  local function secant(t, dt)
    local p, q = c2p(t, s(t)), c2p(t + dt, s(t + dt))
    local d = q - p
    d = d * (1 / math.sqrt(d[1] ^ 2 + d[2] ^ 2))
    return m.VGroup(m.Line(p - d * 5, p + d * 5, { color = V.VELOCITY_COLOR, stroke_width = 3 }),
      m.Dot(p, { radius = 0.06 }), m.Dot(q, { radius = 0.06 }))
  end
  local scale, center = rect:get_height() / m.FRAME_HEIGHT, rect:get_center()
  local function fit(mob)
    mob:scale(scale, { about_point = m.ORIGIN })
    mob:shift(center)
    return mob
  end
  local group = fit(secant(6, 2))
  fit(m.VGroup(axes, graph, label, def))

  scene:play(m.FadeIn(m.VGroup(axes, graph, label, def)))
  scene:play(m.Create(group))
  scene:play(m.UpdateFromAlphaFunc(group, function(g, a)
    g:become(fit(secant(6, 2 + (0.01 - 2) * a)))
  end, { run_time = 6 }))
  -- 10 s in all, as the port had: later section times depend on it.
  scene:wait(2)
end
