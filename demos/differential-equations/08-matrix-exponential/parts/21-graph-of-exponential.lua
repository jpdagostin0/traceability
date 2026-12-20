-- GraphAndHistoryOfExponential, the graph half: x' = r x drawn as the
-- ever-steepening graph of e^{rt}, the axes squashed to keep it in view.
-- (The scene's second half, the history of e in letters and books, is not
-- in this video.)
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The graph of exponential growth', { source = 895 })
  scene:clear()
  -- Setup
  local axes = m.Axes({ x_range = { 0, 23, 1 }, y_range = { 0, 320, 10 }, height = 160, width = 13,
    axis_config = { include_tip = false } })
  axes:to_corner(m.DL)
  axes:shift(m.DOWN * (axes:c2p(0, 0)[2] - (-3.5)))
  local r = 0.25
  local equation = C.get_1d_equation()
  equation:to_edge(m.UP)
  local x_label = m.Tex('t'):next_to(axes.x_axis:get_right(), m.UR, m.SMALL_BUFF)
  scene:add(axes, x_label, equation)

  local t0 = scene.time
  local function t_max()
    return math.max(0, math.min(23, 23 * (m.frame_time(t0) - t0) / 20))
  end
  local graph = m.always_redraw(function()
    local tm = t_max()
    local pts = {}
    local n = math.max(2, math.floor(tm * 6))
    for i = 0, n do
      local t = tm * i / n
      local p = axes:c2p(t, math.exp(r * t))
      pts[#pts + 1] = { p[1], p[2], 0 }
    end
    local g = m.VMobject(pts, { color = m.BLUE, stroke_width = 3 })
    return g
  end)
  local markers = m.always_redraw(function()
    local tm = t_max()
    local tip = axes:c2p(tm, math.exp(r * tm))
    local on_y = axes:c2p(0, math.exp(r * tm))
    return m.VGroup(m.Arrow(axes:c2p(0, 0), on_y, { buff = 0, color = m.YELLOW }),
      m.DashedLine(on_y, tip, { stroke_width = 1, color = m.GREY_B }),
      m.DashedLine(axes:c2p(tm, 0), tip, { stroke_width = 1, color = m.GREY_B }),
      m.Dot(tip, { color = m.BLUE_B, radius = 0.04 }))
  end)
  scene:add(graph, markers)
  scene:wait(2)

  -- Highlight equation parts
  local lhs = m.VGroup(equation[1], equation[2])
  local rhs = m.VGroup(equation[4], equation[5], equation[6])
  for _, part in ipairs({ rhs, lhs }) do
    scene:play(m.FlashAround(part, { time_width = 3, run_time = 2 }))
    scene:wait()
  end
  local function stretch_axes(factor)
    local target = axes:copy()
    target:stretch(factor, 2, { about_point = axes:c2p(0, 0) })
    scene:play(m.Transform(axes, target))
  end
  scene:section('Ever steeper', { source = 905 })
  stretch_axes(0.2)
  scene:wait(4)
  stretch_axes(0.23)
  scene:wait(4)
end
