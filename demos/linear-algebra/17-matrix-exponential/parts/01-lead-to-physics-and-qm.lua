-- LeadToPhysicsAndQM: differential equations lead to matrix exponents,
-- and to physics, where quantum mechanics has e^{-iHt/hbar}.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Differential equations and physics', { source = 33 })
  scene:clear()
  local de_words = m.TexText('Differential\\\\equations', { font_size = 60 })
  de_words:set_x(-3):to_edge(m.UP)
  local mat_exp = C.get_matrix_exponential({ { 3, 1, 4 }, { 1, 5, 9 }, { 2, 6, 5 } })
  mat_exp[2]:set_color(m.TEAL)
  mat_exp:next_to(de_words, m.DOWN, 3)

  local qm_words = m.TexText('Quantum\\\\mechanics', { font_size = 60 })
  qm_words:set_x(3):to_edge(m.UP)
  local physics_words = m.TexText('Physics', { font_size = 60 })
  physics_words:move_to(qm_words)

  local qm_exp = m.Tex('e^', '{-i', '\\hat{H}', 't / \\hbar}')
  qm_exp:scale(2)
  qm_exp[3]:set_color(m.TEAL)
  qm_exp:set_x(qm_words:get_x())
  qm_exp:align_to(mat_exp, m.DOWN)

  local de_arrow = m.Arrow(de_words:get_bottom(), mat_exp:get_top())
  local qm_arrow = m.Arrow(qm_words:get_bottom(), qm_exp:get_top())
  local top_arrow = m.Arrow(de_words:get_right(), qm_words:get_left())

  scene:add(de_words)
  scene:play(m.GrowArrow(de_arrow), m.FadeIn(mat_exp, { shift = m.DOWN }))
  scene:wait()
  scene:play(m.GrowArrow(top_arrow), m.FadeIn(physics_words, { shift = m.RIGHT }))
  scene:wait()
  scene:section('Quantum mechanics', { source = 44 })
  scene:play(m.FadeOut(physics_words, { shift = m.UP }), m.FadeIn(qm_words, { shift = m.UP }))
  scene:play(m.TransformFromCopy(de_arrow, qm_arrow), m.FadeTransform(mat_exp:copy(), qm_exp))
  scene:wait()
end
