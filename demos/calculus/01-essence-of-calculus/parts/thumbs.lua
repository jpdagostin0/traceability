-- Thumbnails of earlier pictures, for the screens the video cuts in beside
-- the pi creatures (editing, not in chapter1.py): the circle unwrapped into
-- rectangles under 2 pi r, and the area under x squared named A(x). Built
-- for a 4-unit-high screen (m.Screen fits them).
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local T = {}

--- GraphRectangles' end: rings summed down the left, rectangles under 2 pi r.
function T.circle_graph()
  local axes = m.GraphAxes({
    graph_origin = m.LEFT * 1.6 + m.DOWN * 1.6, x_min = 0, x_max = 4, x_axis_width = 4.2,
    x_labeled_nums = { 0, 1, 2, 3, 4 }, x_axis_label = '$r$', y_min = 0, y_max = 20, y_axis_height = 3.2,
    y_tick_frequency = 2.5, y_labeled_nums = { 5, 10, 15, 20 }, y_axis_label = '', exclude_zero_label = false,
  })
  local graph = axes:get_graph(function(r) return 2 * math.pi * r end, { color = m.BLUE })
  local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 0.05, stroke_width = 0.2 })
  local label = m.Tex('2\\pi r'):set_color(m.BLUE):scale(0.7):next_to(axes:c2p(2, 4 * math.pi), m.UL, m.SMALL_BUFF)
  local stack = m.VGroup()
  for _, r in ipairs({ 0.05, 0.12, 0.2 }) do
    stack:add(m.Circle({ radius = r, color = m.BLUE, stroke_width = 2 }), m.Tex('+'):scale(0.5))
  end
  stack:add(m.Tex('\\vdots'):scale(0.5), m.Tex('+'):scale(0.5))
  stack:add(m.Circle({ radius = 0.7, color = m.GREEN, stroke_width = 2 }))
  stack:arrange(m.DOWN, 0.08)
  stack:set_height(3.6)
  stack:next_to(axes, m.LEFT, m.MED_SMALL_BUFF)
  return m.VGroup(stack, axes, rects, graph, label)
end

--- AreaUnderParabola's end: the area to x under x squared, "Integral" of x^2.
function T.parabola_area()
  local axes = m.GraphAxes({
    graph_origin = m.LEFT * 2.2 + m.DOWN * 1.6, x_min = -1, x_max = 4, x_axis_width = 5.2, x_labeled_nums = false,
    y_min = 0, y_max = 15, y_axis_height = 3.4, y_tick_frequency = 2.5, y_labeled_nums = { 5, 10, 15 },
  })
  local graph = axes:get_graph(function(x) return x * x end, { x_range = { -1, 4 }, color = m.BLUE })
  local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 0.03, stroke_width = 0.1 })
  local label = m.Tex('x^2'):set_color(m.BLUE):scale(0.7):next_to(axes:c2p(3.8, 14.4), m.LEFT, m.SMALL_BUFF)
  local v_line = m.DashedLine(axes:c2p(3, 0), axes:c2p(3, 15), { color = m.RED })
  local A = m.Tex('A(x)'):scale(0.7):move_to(axes:c2p(1.2, 9))
  local brace = m.Brace(A, m.UP)
  local words = m.TexText("``Integral'' of ", '$x^2$'):scale(0.6)
  words[2]:set_color(m.BLUE)
  words:next_to(brace, m.UP, m.SMALL_BUFF)
  local arrow = m.Arrow(A:get_bottom(), axes:c2p(2, 2.5), { color = m.YELLOW, buff = 0.1, tip_length = 0.15 })
  return m.VGroup(axes, rects, graph, label, v_line, A, brace, words, arrow)
end

return T
