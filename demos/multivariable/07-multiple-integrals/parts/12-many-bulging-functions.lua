-- ManyBulgingFunctions: many functions bulge in the middle; why e^{-x^2}?
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local exp, abs, sin, PI = math.exp, math.abs, math.sin, math.pi

return function(scene)
  C.start(scene, 'Many bulging functions', 195)
  local ie, eem1 = exp(-1), exp(-exp(-1))
  local functions = {
    function(x) return 1 / (1 + x ^ 2) end,
    function(x) return 1 / (1 + x ^ 4) end,
    function(x) return exp(-x ^ 2) end,
    function(x) return exp(-x ^ 4) end,
    function(x) return eem1 * (abs(x) + ie) ^ (-abs(x) - ie) end,
    function(x) if abs(x) < 1e-9 then return 1 end return (sin(PI * x) / (PI * x)) ^ 2 end,
  }
  local labels = {
    { '\\frac{1}{1 + x^2}', 48 }, { '\\frac{1}{1 + x^4}', 48 }, { 'e^{-x^2}', 60 }, { 'e^{-x^4}', 60 },
    { 'e^{-1/e} \\left(\\left|x\\right|+\\frac{1}{e}\\right)^{-\\left(\\left|x\\right|+\\frac{1}{e}\\right)}', 36 },
    { '\\left(\\frac{\\sin(\\pi x)}{\\pi x} \\right)^2', 48 },
  }
  local colors = { m.TEAL_C, m.TEAL_D, m.BLUE_C, m.BLUE_D, m.RED_C, m.RED_D }
  local plots = {}
  local grid = m.VGroup()
  for i = 1, 6 do
    grid:add(m.Axes({ x_range = { -3, 3, 1 }, y_range = { 0, 1, 1 }, width = 3, height = 1,
      axis_config = { tick_size = 0.05 } }))
  end
  grid:arrange_in_grid({ rows = 3, cols = 2, h_buff = m.LARGE_BUFF, v_buff = 1.5 })
  grid:to_edge(m.RIGHT)
  for i = 1, 6 do
    local axes = grid[i]
    local label = m.Tex(labels[i][1], { font_size = labels[i][2] }):scale(0.5)
    label:move_to(axes:get_corner(m.UR))
    label:shift_onto_screen()
    local graph = axes:plot(functions[i], { color = colors[i], stroke_width = 3 })
    graph:move_to(axes:get_top(), m.UP)
    plots[i] = m.VGroup(axes, graph, label)
  end
  local key = plots[3]
  local others = m.VGroup(plots[1], plots[2], plots[4], plots[5], plots[6])
  scene:play(m.FadeIn(key[1]), m.Create(key[2]), m.Write(key[3]))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeIn, others, { lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.ApplyMethod(others, function(p) p:fade(0.5) end))
  scene:wait()
end
