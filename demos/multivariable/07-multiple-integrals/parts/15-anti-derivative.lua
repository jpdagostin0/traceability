-- AntiDerivative: the antiderivative exists, a well-defined function: the
-- area up to x, traced as x moves.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The video shows its first two moves before cutting to UsualFunctionTypes.
local m = require 'manim'
local C = require 'parts.common'
local exp, sqrt, PI = math.exp, math.sqrt, math.pi

--- erf (Abramowitz and Stegun 7.1.26), for scipy's norm.cdf.
local function erf(x)
  local s = x < 0 and -1 or 1
  x = math.abs(x)
  local t = 1 / (1 + 0.3275911 * x)
  local y = 1 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) * t * exp(-x * x)
  return s * y
end
local function cdf(x) return 0.5 * (1 + erf(x / sqrt(2))) end

return function(scene)
  C.start(scene, 'The antiderivative exists', 302)
  local x_min, x_max = -3, 3
  local planes = m.VGroup()
  for _ = 1, 2 do
    planes:add(m.NumberPlane({ x_range = { x_min, x_max, 1 }, y_range = { 0, 2, 1 }, width = 5.5, height = 2.75,
      background_line_style = { stroke_color = m.GREY, stroke_width = 1, stroke_opacity = 1 }, faded_line_ratio = 3 }))
  end
  planes:arrange(m.DOWN, m.LARGE_BUFF)
  planes:to_corner(m.UL)
  scene:add(planes)

  local titles = m.VGroup(m.Tex('f(x) = e^{-x^2}', { font_size = 66 }),
    m.Tex('F(x) = \\int_0^x e^{-t^2} dt', { display = true }))
  for i = 1, 2 do titles[i]:next_to(planes[i], m.RIGHT) end
  local ad_word = m.Text('Antiderivative')
  ad_word:next_to(titles[2], m.UP, m.MED_LARGE_BUFF)
  local pair = m.VGroup(ad_word, titles[2])
  pair:shift(m.vec(0, planes[2]:get_y() - pair:get_y(), 0))
  scene:add(titles, ad_word)

  local x_tracker = m.ValueTracker(0)
  local high_graph = planes[1]:plot(function(x) return exp(-x * x) end, { color = m.BLUE, stroke_width = 3 })
  local high_area = m.always_redraw(function()
    local x = x_tracker:get_value()
    local p = planes[1]
    local pts = { p:c2p(x_min, 0) }
    local n = 48
    for i = 0, n do
      local u = x_min + (x - x_min) * i / n
      pts[#pts + 1] = p:c2p(u, exp(-u * u))
    end
    pts[#pts + 1] = p:c2p(x, 0)
    return m.Polygon(unpack(pts)):set_stroke(nil, 0):set_fill(m.BLUE, 0.5)
  end)
  scene:add(high_graph, high_area)

  local F = function(x) return sqrt(PI) * cdf(x) end
  local low_graph = planes[2]:plot(F, { color = m.YELLOW, stroke_width = 2 })
  local low_dot = m.always_redraw(function()
    local x = x_tracker:get_value()
    return m.Dot(planes[2]:c2p(x, F(x)), { color = m.YELLOW })
  end)
  local low_line = m.always_redraw(function()
    local x = x_tracker:get_value()
    return m.DashedLine(planes[2]:c2p(x, 0), planes[2]:c2p(x, F(x)), { color = m.WHITE, stroke_width = 2 })
  end)
  scene:add(low_graph, low_dot, low_line)
  for _, value in ipairs({ 1.5, -2 }) do
    scene:play(m.ChangeValue(x_tracker, value, { run_time = 3 }))
    scene:wait()
  end
end
