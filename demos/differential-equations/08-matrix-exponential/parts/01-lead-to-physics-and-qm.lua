-- LeadToPhysicsAndQM: differential equations lead to matrix exponents,
-- and to physics, where quantum mechanics has e^{-iHt/hbar}.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local F = require 'parts.phase_flow_scene'
local unpack = unpack or table.unpack

return function(scene)
  scene:section('Differential equations and physics', { source = 33 })
  -- The preview flow runs on to 0:37, then (editing) Strogatz's quote over
  -- an orbit animation (the orbits are not rebuilt here).
  F.play(scene, { { -1, -1 }, { 1, 0 } }, 4, { inset = true, time_offset = 33 - 27.6 })
  scene:clear()
  F.reset_camera(scene)
  local Y, B = string.format('#%06X', m.YELLOW), string.format('#%06X', m.BLUE)
  local lines = {
    m.TexText('``Since Newton, mankind has come to realize that the'),
    m.TexText(string.format('\\textcolor{%s}{laws of physics} are always expressed in the '
      .. '\\textcolor{%s}{language of}', Y, B)),
    m.TexText(string.format('\\textcolor{%s}{differential equations}.\'\'', B)),
  }
  local quote = m.VGroup(unpack(lines)):arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
  quote:set_width(12)
  quote:to_corner(m.UL, 0.5)
  local author = m.TexText('-Steven Strogatz')
  author:set_height(lines[1]:get_height() * 1.05)
  author:next_to(quote, m.DOWN, 0.8):to_edge(m.LEFT, 1.0)
  scene:play(m.FadeIn(quote), m.FadeIn(author))
  scene:wait(5)
  scene:play(m.FadeOut(quote), m.FadeOut(author))

  -- font_size 60 in the source, but the video's words are ~3/4 that size.
  local de_words = m.TexText('Differential\\\\equations', { font_size = 44 })
  de_words:set_x(-3):to_edge(m.UP)
  local mat_exp = C.get_matrix_exponential({ { 3, 1, 4 }, { 1, 5, 9 }, { 2, 6, 5 } })
  mat_exp[2]:set_color(m.TEAL)
  mat_exp:next_to(de_words, m.DOWN, 3)

  local qm_words = m.TexText('Quantum\\\\mechanics', { font_size = 44 })
  qm_words:set_x(3):to_edge(m.UP)
  local physics_words = m.TexText('Physics', { font_size = 44 })
  physics_words:move_to(qm_words)

  local qm_exp = m.Tex('e^', '{-i', '\\hat{H}', 't / \\hbar}')
  qm_exp:scale(2)
  qm_exp[3]:set_color(m.TEAL)
  qm_exp:set_x(qm_words:get_x())
  qm_exp:align_to(mat_exp, m.DOWN)

  local de_arrow = m.Arrow(de_words:get_bottom(), mat_exp:get_top())
  local qm_arrow = m.Arrow(qm_words:get_bottom(), qm_exp:get_top())
  local top_arrow = m.Arrow(de_words:get_right(), qm_words:get_left())

  scene:section('Quantum mechanics', { source = 44 })
  scene:play(m.FadeIn(de_words), m.GrowArrow(de_arrow), m.FadeIn(mat_exp, { shift = m.DOWN }))
  scene:play(m.GrowArrow(top_arrow), m.FadeIn(physics_words, { shift = m.RIGHT }))
  scene:wait()
  scene:play(m.FadeOut(physics_words, { shift = m.UP }), m.FadeIn(qm_words, { shift = m.UP }))
  scene:play(m.TransformFromCopy(de_arrow, qm_arrow), m.FadeTransform(mat_exp:copy(), qm_exp))
  scene:wait()
end
