-- AlternateBreakDown: most functions, like t^2, are not finite sums of
-- exponentials; the transform still expresses them as a combination of
-- exponentials, over a continuous range (the inverse transform's line
-- integral).
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('The key takeaway', { source = 2000 })
  scene:clear()
  L.flat(scene)
  local axes = m.Axes({ x_range = { 0, 8, 1 }, y_range = { -1, 6, 0.5 }, x_length = 3.27, y_length = 7,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:to_edge(m.LEFT):shift(0.5 * m.DOWN)
  local graph = axes:plot(function(t) return math.min(6, 0.35 * t * t) end, { x_range = { 0, 4.14 }, color = m.BLUE, stroke_width = 4 })
  local label = L.tex('f({t}) = {t}^2', { font_size = 60 }):move_to(axes):to_edge(m.UP, m.LARGE_BUFF):shift(0.6 * m.RIGHT)
  local s_plane = L.plane({ -3, 3 }, { -3, 3 }, { width = 5.5, font_size = 12 })
  s_plane:move_to(m.vec(3.8, -0.6, 0))
  local pieces = m.VGroup()
  for a = -2, 2 do
    for b = -2, 2 do pieces:add(L.exp_icon(a, b, { width = 0.7, height = 0.7 }):move_to(s_plane:n2p(a, b))) end
  end
  scene:add(axes, graph, label, pieces)
  scene:wait(8)
  scene:section('Not a sum of exponentials', { source = 2015 })
  local ne = m.Tex('\\ne', { font_size = 96, color = m.RED }):next_to(label, m.RIGHT, m.MED_LARGE_BUFF)
  local sum = m.Tex('\\sum_{n=1}^N c_n e^{\\textcolor{' .. L.S_HEX .. '}{s_n} t}', { font_size = 60, display = true }):next_to(ne, m.RIGHT)
  scene:play(m.FadeIn(ne, { scale = 2 }), m.Write(sum), pieces:animate():scale(0.7, { about_edge = m.DR }))
  scene:wait(3)
  -- A continuous range: the inverse transform.
  scene:section('A continuous range', { source = 2020 })
  local inv = L.tex('f({t}) = \\frac{1}{2\\pi i} \\int_\\gamma F({s}) e^{{s}{t}} d{s}', { font_size = 48, display = true })
  inv:move_to(m.vec(2.5, 2.6, 0))
  scene:play(m.FadeOut(m.VGroup(ne, sum), { shift = m.DOWN }), m.Write(inv))
  scene:play(m.FadeIn(s_plane), m.FadeOut(pieces))
  local line = m.Line(s_plane:n2p(1, -3), s_plane:n2p(1, 3), { color = m.YELLOW, stroke_width = 3 })
  scene:play(m.ShowPassingFlash(line:copy():set_stroke(nil, 6)), m.Create(line), { run_time = 5 })
  scene:wait(2)
end
