-- BreakingDownCosine: e^{+it} and e^{-it} turn opposite ways; added tip to
-- tail their imaginary parts cancel and the sum swings along the real line,
-- between -2 and 2 until each is halved.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/exponentials.py, shm.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Two rotating vectors', { source = 168 })
  scene:clear()
  local w = L.TAU / 4
  local clock = m.ValueTracker(0)
  local coef = m.ValueTracker(1)
  local left = m.VGroup(L.plane({ -1, 1 }, { -1, 1 }, { width = 2.8, labels = false }),
    L.plane({ -1, 1 }, { -1, 1 }, { width = 2.8, labels = false }))
  left:arrange(m.DOWN, 0.6)
  left:to_corner(m.DL)
  local labels = m.VGroup(L.tex('e^{+i{t}}', { font_size = 36 }):next_to(left[1], m.RIGHT, 0.2, m.UP),
    L.tex('e^{-i{t}}', { font_size = 36 }):next_to(left[2], m.RIGHT, 0.2, m.UP))
  local right = L.plane({ -2, 2 }, { -2, 2 }, { width = 5.5, font_size = 16 })
  right:next_to(left, m.RIGHT, 2.0)
  right:shift(0.3 * m.UP)
  local colors = { m.TEAL, m.RED }
  local function rot(plane, sign, color, c, start_x, start_y)
    local t = clock:get_value()
    local x, y = c * math.cos(w * t), sign * c * math.sin(w * t)
    return L.arrow(plane, start_x or 0, start_y or 0, (start_x or 0) + x, (start_y or 0) + y,
      { color = color, stroke_width = 4, tip_length = 0.2 }), x, y
  end
  local rot_vects = m.always_redraw(function()
    local g = m.VGroup()
    for i, sign in ipairs({ 1, -1 }) do
      local t = clock:get_value()
      local pts = {}
      for k = 0, 20 do
        local tt = math.max(0, t - 2 * (1 - k / 20))
        pts[#pts + 1] = left[i]:n2p(math.cos(w * tt), sign * math.sin(w * tt))
      end
      g:add(m.VMobject(pts, { color = colors[i], stroke_width = 2 }))
      g:add((rot(left[i], sign, colors[i], 1)))
    end
    return g
  end)
  local show_sum = m.ValueTracker(0)
  local vect_sum = m.always_redraw(function()
    local g = m.VGroup()
    local c = coef:get_value()
    local n = show_sum:get_value()
    if n < 0.5 then return g end
    local a, x, y = rot(right, 1, colors[1], c)
    g:add(a)
    if n < 1.5 then return g end
    local b, x2, y2 = rot(right, -1, colors[2], c, x, y)
    g:add(b)
    g:add(m.Dot(right:n2p(x + x2, y + y2), { radius = 0.08, color = m.YELLOW }))
    return g
  end)
  local function tick(run_time, anims)
    local list = { m.ChangeValue(clock, clock:get_value() + run_time, { rate_func = m.linear }) }
    for _, a in ipairs(anims or {}) do list[#list + 1] = a end
    list[#list + 1] = { run_time = run_time }
    scene:play(unpack(list))
  end
  local top = L.row({ '\\cos({t})', '=', '\\frac{1}{2}', 'e^{+i{t}}', '+', '\\frac{1}{2}', 'e^{-i{t}}' }, { font_size = 40 })
  top:to_edge(m.UP, 0.3):shift(1.5 * m.RIGHT)
  scene:add(top, rot_vects, vect_sum)
  tick(1, { m.FadeIn(left), m.FadeIn(labels), m.FadeIn(right) })
  tick(3)
  show_sum:set_value(1)
  tick(3)
  show_sum:set_value(2)
  tick(14)
  scene:section('Between -2 and 2', { source = 190 })
  tick(7)
  scene:section('Times one half', { source = 197 })
  local inner = m.VGroup()
  for k = 0, 7 do
    local a = k * L.TAU / 8
    local v = m.vec(math.cos(a), math.sin(a), 0)
    inner:add(m.Arrow(right:n2p(0, 0) + 2 * v, right:n2p(0, 0) + v, { buff = 0, color = m.YELLOW, stroke_width = 3 }))
  end
  tick(1, { m.ChangeValue(coef, 0.5), m.LaggedStartMap(m.GrowArrow, inner, { lag_ratio = 0.01 }) })
  tick(1, { m.FadeOut(inner) })
  tick(3)
end
