-- IntroduceLinearTransformations: a linear transformation, and its two
-- visual rules: lines remain lines, the origin remains fixed.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Two properties', { source = 159 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false, show_basis_vectors = false })
  scene:wait()
  lt:apply_transposed_matrix({ { 2, 1 }, { 1, 2 } })
  scene:wait()

  local lines_rule = m.TexText('Lines remain lines')
  lines_rule:shift(m.UP * 2):to_edge(m.LEFT)
  local origin_rule = m.TexText('Origin remains fixed')
  origin_rule:shift(m.UP * 2):to_edge(m.RIGHT)
  local arrow = m.Arrow(origin_rule:get_corner(m.DL), m.ORIGIN)
  local dot = m.Dot(m.ORIGIN, { radius = 0.1, color = m.RED })
  for _, rule in ipairs({ lines_rule, origin_rule }) do rule:add_background_rectangle() end

  scene:section('Lines remain lines', { source = 163 })
  scene:play(m.Write(lines_rule, { run_time = 2 }))
  scene:wait()
  scene:section('The origin remains fixed', { source = 166 })
  scene:play(m.Write(origin_rule, { run_time = 2 }), m.Create(arrow), m.GrowFromCenter(dot))
  scene:wait()
end
