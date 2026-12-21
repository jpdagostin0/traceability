-- LastVideoWrapper: a frame for chapter 8, integrals; then (an addition of
-- this port, while the narration compares endpoints) the end of
-- GeneralAntiderivative again, its tangent lines sweeping between a and b.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local general_antiderivative = require 'parts.15-general-antiderivative'

--- The video's screen shows chapter 8's AreaIsDerivative: the area s(T)
--- under v(t) = t(8 - t), a sliver ds of width dT. Built on the whole frame
--- with chapter 8's PlotVelocity axes, then shrunk into `rect`.
local function chapter8_still(rect)
  local axes = m.GraphAxes({ x_min = -1, x_max = 9, x_axis_width = 9, x_tick_frequency = 1, y_min = 0, y_max = 25,
    y_axis_height = 6, y_tick_frequency = 5, y_labeled_nums = { 5, 10, 15, 20, 25 }, x_axis_label = '$t$',
    graph_origin = m.DOWN * 2.5 + m.LEFT * 4 })
  local function v(t) return t * (8 - t) end
  local graph = axes:get_graph(v, { x_range = { 0, 8 }, color = m.GREEN })
  local label = m.Tex('v(t)', '=t(8-t)')
  label[1]:set_color(m.GREEN)
  label:next_to(graph:point_from_proportion(7 / 8), m.UR)
  local T, dT = 6, 0.2
  local area = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = T, dx = T / 100, stroke_width = 0,
    fill_opacity = 0.5 })
  local sliver = axes:get_riemann_rectangles(graph, { x_min = T, x_max = T + dT, dx = dT, stroke_width = 0,
    fill_opacity = 1, colors = { m.YELLOW_E, m.YELLOW_E } })
  local brace = m.Brace(sliver, m.DOWN, { buff = 0 })
  local dT_label = brace:get_tex('dT')
  local s_T = m.Tex('s(T)', '=', '\\int_0^T v(t)\\,dt')
  s_T[1]:set_color(m.BLUE)
  s_T:move_to(axes:c2p(5.6, 22))
  local s_arrow = m.Arrow(s_T[1]:get_bottom(), axes:c2p(3.5, 8), { color = m.WHITE })
  local ds = m.Tex('ds', { color = m.BLUE }):move_to(axes:c2p(7.8, 15.5))
  local ds_arrow = m.Arrow(ds:get_left(), sliver:get_center(), { color = m.WHITE })
  local content = m.VGroup(axes, area, sliver, graph, label, brace, dT_label, s_T, s_arrow, ds, ds_arrow)
  content:scale(rect:get_height() / m.FRAME_HEIGHT)
  content:move_to(rect)
  return content
end

return function(scene)
  scene:section('Last video', { source = 657 })
  scene:clear()
  local title = m.TexText('Chapter 8: Integrals'):to_edge(m.UP)
  local rect = m.Rectangle({ height = 9, width = 16, color = m.WHITE })
  rect:set_height(1.5 * m.FRAME_Y_RADIUS)
  rect:next_to(title, m.DOWN)
  scene:play(m.Write(title), m.Create(rect))
  scene:play(m.FadeIn(chapter8_still(rect), { run_time = 0.5 }))
  scene:wait(2.5)

  scene:section('Comparing endpoints', { source = 661 })
  scene:clear()
  general_antiderivative.play(scene, { skip = true })
end
