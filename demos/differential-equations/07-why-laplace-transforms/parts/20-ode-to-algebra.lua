-- ODEToAlgebra (derivative_supplements.py): differential equation to
-- algebra under L, because d/dt becomes multiplication by s.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function animate_group(scene, group)
  local src, arrow, label, trg = group[1], group[2], group[3], group[4]
  local v = arrow:get_end() - arrow:get_start()
  scene:play(m.FadeIn(src))
  scene:play(m.LaggedStart(m.GrowArrow(arrow), m.FadeIn(label, { shift = v * 0.5 }), m.FadeIn(trg, { shift = v })))
end

return function(scene)
  C.start(scene, 'Differential equations become algebra', 1059)
  local cfg = { arrow_length = 2.5, buff = 0.75 }
  local ode_group = C.lt_group(m.Text('Differential\nEquation'), m.Text('Algebra'), cfg)
  ode_group:center()
  local deriv_group = C.lt_group(C.tex('d / d@t', { font_size = 72 }), C.tex('\\times @s', { font_size = 72 }), cfg)
  deriv_group:next_to(ode_group, m.DOWN, 0.7)
  deriv_group:set_x(ode_group:get_x())
  animate_group(scene, ode_group)
  scene:wait()
  animate_group(scene, deriv_group)
  scene:wait()
end
