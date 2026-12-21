-- Last time: a function of one parameter, f(t), whose output is a vector.
-- The video writes "f(t)" and an empty column of outputs under the formula
-- (it shows no curve here), so this part does the same.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

return function(scene)
  local st = scene.state
  scene:section('Last time: one parameter', { source = 18 })
  scene:wait(3)
  local ft = m.Tex('f(t)', { font_size = 48, color = m.GREEN })
  ft:fix_in_frame()
  ft:next_to(st.formula, m.DOWN, 0.9):align_to(st.formula, m.LEFT)
  scene:play(m.Write(ft))
  scene:wait(6)
  local column = m.Matrix({ { '\\cdots' }, { '\\cdots' } }, { v_buff = 0.7 })
  column:set_color(m.WHITE)
  column:scale(0.8)
  column:next_to(ft, m.DOWN, 0.6):shift(m.RIGHT * 0.6)
  column:fix_in_frame()
  scene:play(m.Write(column, { run_time = 1.5 }))
  scene:wait(6)
  scene:play(m.FadeOut(ft), m.FadeOut(column))
end
