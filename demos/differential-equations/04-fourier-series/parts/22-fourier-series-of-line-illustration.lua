-- FourierSeriesOfLineIllustration (_2019/diffyq/part3/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The line 1 - 2x as a sum of cosines 8/pi^2 (cos(pi x)/1^2 + ...).
local m = require 'manim'
local cos, PI = math.cos, math.pi

local COLORS = { m.BLUE, m.GREEN, m.RED, m.YELLOW, m.PINK }

return function(scene)
  scene:section('Real-valued functions so far', { source = 593 })
  scene:clear()
  local function make()
    local a = m.Axes({ x_range = { 0, 1, 0.25 }, y_range = { -1, 1, 0.25 }, x_length = 4, y_length = 4,
      axis_config = { include_tip = false, stroke_width = 2 } })
    a.x_axis:add_numbers({ 0.5, 1 }, { font_size = 22 })
    a.y_axis:add_numbers({ -1, 1 }, { font_size = 22, direction = m.LEFT })
    return a
  end
  local axes1, axes2 = make(), make()
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  local group = m.VGroup(axes1, arrow, axes2)
  group:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  group:shift(m.UP * 1.3)
  local target = axes2:plot(function(x) return 1 - 2 * x end):set_stroke(m.YELLOW, 3)
  local function nth(n, x) return 8 / PI ^ 2 / n ^ 2 * cos(PI * n * x) end
  local sum_tex = m.Tex('\\frac{8}{\\pi^2} \\Big( \\frac{\\cos(\\pi x)}{1^2} + \\frac{\\cos(3\\pi x)}{3^2} + '
    .. '\\frac{\\cos(5\\pi x)}{5^2} + \\cdots \\Big)', { display = true }):scale(0.75)
  sum_tex:next_to(axes1, m.DOWN, m.LARGE_BUFF):shift(m.RIGHT)
  local target_tex = m.Tex('1 - 2x'):scale(1.5)
  target_tex:next_to(axes2, m.DOWN):set_y(sum_tex:get_y())
  local eq = m.Tex('=')
  eq:move_to((target_tex:get_left() + sum_tex:get_right()) / 2)
  local range_words = m.TexText('For $0 \\le x \\le 1$')
  range_words:next_to(m.VGroup(sum_tex, target_tex), m.DOWN)
  scene:add(group, target, sum_tex, eq, target_tex, range_words)
  local curr = axes1:plot(function() return 0 end):set_stroke(m.WHITE, 1)
  scene:add(curr)
  for j = 1, 5 do
    local n = 2 * j - 1
    local color = COLORS[j]
    local sine = axes1:plot(function(x) return nth(n, x) end):set_stroke(color, 3)
    local ps = axes1:plot(function(x)
      local s = 0
      for i = 1, j do s = s + nth(2 * i - 1, x) end
      return s
    end):set_stroke(color, 3)
    scene:play(m.Create(sine))
    scene:play(curr:animate():set_stroke(nil, 1, 0.5), m.ReplacementTransform(sine, ps))
    curr = ps
  end
end
