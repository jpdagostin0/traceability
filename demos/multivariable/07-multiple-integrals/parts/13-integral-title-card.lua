-- IntegralTitleCard: (bell curve)^2 = a circle: the classic proof's title card.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local exp = math.exp

return function(scene)
  C.start(scene, 'The classic proof', 224)
  local curve = m.FunctionGraph(function(x) return exp(-x * x) end, { x_range = { -2.5, 2.5, 0.1 } })
  curve:set_width(8)
  curve:set_height(3, true)
  curve:move_to(m.DOWN)
  curve:set_stroke(m.BLUE, 3)
  curve:set_fill(m.BLUE, 0.5)
  curve:set_height(2)
  local left = m.Tex('(', { font_size = 48 })
  local right = m.Tex(')', { font_size = 48 })
  left:set_height(curve:get_height())
  right:set_height(curve:get_height())
  left:next_to(curve, m.LEFT, 0.2)
  right:next_to(curve, m.RIGHT, 0.2)
  local lhs = m.VGroup(curve, left, right)
  local two = m.Integer(2):move_to(lhs:get_corner(m.UR))
  lhs:add(two)
  local equals = m.Tex('=', { font_size = 90 })
  equals:next_to(lhs, m.RIGHT, m.MED_LARGE_BUFF)
  local circle = m.Circle({ color = m.BLUE, stroke_width = 3 })
  circle:set_height(3)
  circle:next_to(equals, m.RIGHT, m.MED_LARGE_BUFF)
  local radius = m.Line(circle:get_center(), circle:get_right(), { color = m.WHITE, stroke_width = 2 })
  local r_label = m.Integer(1):next_to(radius, m.UP, m.SMALL_BUFF)
  local rhs = m.VGroup(circle, radius, r_label)
  local equation = m.VGroup(lhs, equals, rhs)
  local shift = m.DOWN - equation:get_center()
  equation:shift(shift)

  scene:add(curve)
  local filled = circle:copy():set_fill(m.BLUE, 0.5)
  scene:play(m.LaggedStart(
    m.Write(m.VGroup(left, right, two, equals), { run_time = 1 }),
    m.TransformFromCopy(curve:copy():set_fill(nil, 0), circle),
    m.FadeIn(m.VGroup(radius, r_label)),
    m.FadeIn(filled),
    { lag_ratio = 0.5, run_time = 3 }
  ))
  scene:wait(2)
end
