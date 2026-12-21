-- Chapter2Wrapper's screen (parts 04 and 05): the title, the framed
-- screen, and chapter 2's footage shown in it, rebuilt as whole frames
-- scaled into the screen.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

local W = {}

--- The wrapper's title and screen rectangle.
function W.frame()
  local title = m.TexText('Chapter 2: The paradox of the derivative')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.WHITE })
  rect:set_height(1.5 * m.FRAME_HEIGHT / 2)
  rect:next_to(title, m.DOWN)
  return title, rect
end

--- GraphCarTrajectory's axes (chapter 2) and SecantLineToTangentLine's
--- double-smooth distance function with its label.
function W.trajectory()
  local axes = m.GraphAxes({
    x_min = 0, x_max = 10, x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, x_axis_label = 'Time (seconds)',
    y_min = 0, y_max = 110, y_tick_frequency = 10,
    y_labeled_nums = { 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 },
    y_axis_label = 'Distance traveled \\\\ (meters)', graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  })
  local function s(t)
    if t < 5 then return 50 * m.smooth(t / 5) end
    return 50 * (1 + m.smooth((t - 5) / 5))
  end
  local graph = axes:get_graph(s, { x_range = { 0, 10 }, color = V.DISTANCE_COLOR })
  local label = axes:get_graph_label(graph, 's(t)', { x_val = 10, direction = m.DR })
  return axes, graph, label, s
end

--- `content` (built on the whole frame) shrunk into `rect`.
function W.into(content, rect)
  content:scale(rect:get_height() / m.FRAME_HEIGHT)
  content:move_to(rect)
  return content
end

--- Chapter 1's closing picture, as the video shows it (in the chapter 1
--- screen and again full frame): a curve f(x), the area A(x) under it up
--- to x, named the "Integral" of f(x), and the sliver dA = f(x) dx a nudge
--- dx adds. Rebuilt from the frames (the source scene is not in the repo):
--- f rises to a top of 8 near x = 1.2 and falls to 4 near x = 4.
function W.chapter1_still()
  local function f(x)
    local k = 4 / 3.659
    return k * (x ^ 3 / 3 - 2.6 * x ^ 2 + 4.8 * x) + 5.167
  end
  local x0, dx = 4.2, 0.12
  local axes = m.GraphAxes({
    x_min = 0, x_max = 6, x_labeled_nums = {}, x_axis_label = '$x$', y_min = 0, y_max = 15,
    y_labeled_nums = { 5, 10, 15 }, y_axis_label = '$y$', graph_origin = m.LEFT * 6.06 + m.DOWN * 1.96,
    x_axis_width = 6 * 1.34, y_axis_height = 15 * 0.37,
  })
  local graph = axes:get_graph(f, { x_range = { -0.9, 5.6 }, color = m.BLUE })
  local label = m.Tex('f(x)', { color = m.BLUE }):next_to(axes:c2p(5.3, 14), m.RIGHT)
  local area = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = x0, dx = x0 / 120, stroke_width = 0,
    fill_opacity = 0.75 })
  local sliver = axes:get_riemann_rectangles(graph, { x_min = x0, x_max = x0 + dx, dx = dx, stroke_width = 0,
    fill_opacity = 1, colors = { m.YELLOW_E, m.YELLOW_E } })
  local lines = m.VGroup()
  for _, x in ipairs({ x0, x0 + dx }) do
    lines:add(m.DashedLine(axes:c2p(x, 0), axes:c2p(x, 15.5), { color = m.RED, stroke_width = 1.5 }))
  end
  local dx_brace = m.Brace(sliver, m.DOWN, { buff = 0 })
  local dx_label = dx_brace:get_tex('dx')
  local f_brace = m.Brace(sliver, m.LEFT, { buff = 0.05 })
  local f_label = f_brace:get_tex('f(x)')
  local dA = m.Tex('dA', { color = m.GREEN }):next_to(axes:c2p(x0 + 0.5, f(x0) + 1), m.RIGHT, m.SMALL_BUFF)
  local dA_arrow = m.Arrow(dA:get_left() + m.DOWN * 0.15, sliver:get_center() + m.UP * 0.4, { buff = 0.05, color = m.WHITE })
  local words = m.TexText("``Integral'' of ", '$f(x)$')
  words[2]:set_color(m.BLUE)
  words:move_to(axes:c2p(1.3, 12.5))
  local A = m.Tex('A(x)')
  A:move_to(axes:c2p(1.2, 10.1))
  local A_brace = m.Brace(A, m.UP, { buff = 0.05 })
  local A_arrow = m.Arrow(A:get_bottom(), axes:c2p(2.3, 5.5), { buff = 0.1, color = m.YELLOW })
  return m.VGroup(axes, area, sliver, lines, graph, label, dx_brace, dx_label, f_brace, f_label, dA, dA_arrow,
    words, A_brace, A, A_arrow)
end

return W
