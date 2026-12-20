-- LeaveItToComputers (second half): x, y and z each written as a ratio of
-- determinants, and the brace naming it Cramer's rule.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- One "variable = det(numerator) / det(denominator)" group of the 3x3 system.
local function cramer_group(system, i)
  local numer_matrix = C.get_cramer_matrix(system.matrix_mobject, system.output_vect_mob, i)
  C.column(numer_matrix, i):set_color(m.YELLOW)
  local numer = m.VGroup(m.get_det_text(numer_matrix), numer_matrix)
  local denom_matrix = system.matrix_mobject:copy()
  local denom = m.VGroup(m.get_det_text(denom_matrix), denom_matrix)
  local line = m.Line(m.LEFT, m.RIGHT)
  line:set_width(numer:get_width())
  local rhs = m.VGroup(numer, line, denom)
  rhs:arrange(m.DOWN)
  rhs:set_height(2)
  rhs:move_to(m.vec(2.2, 0.6, 0), m.DOWN)
  rhs:to_edge(m.RIGHT, m.MED_SMALL_BUFF)
  local equals = m.Tex('='):next_to(rhs, m.LEFT)
  local variable = system.input_vect_mob.mob_matrix[i][1]:copy()
  variable:next_to(equals, m.LEFT)
  local group = m.VGroup(variable, equals, rhs)
  group.variable, group.equals, group.rhs = variable, equals, rhs
  return group
end

return function(scene, ctx)
  scene:section("Cramer's rule", { source = 28 })
  scene:clear()
  scene:add(unpack(ctx.saved))
  local staging, system = ctx.staging, ctx.system

  local groups = {}
  for i = 1, 3 do groups[i] = cramer_group(system, i) end
  local cg = groups[1]
  local scale_factor = 1.5
  cg:scale(scale_factor, { about_edge = m.DOWN })
  local numer, line, denom = cg.rhs[1], cg.rhs[2], cg.rhs[3]
  local x_copy = system.input_vect_mob.mob_matrix[1][1]:copy()
  staging.teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  scene:play(
    m.ShowCreation(line),
    m.ReplacementTransform(system.matrix_mobject:copy(), denom[2]),
    m.Write(denom[1]),
    m.FadeIn(cg.equals),
    m.ReplacementTransform(x_copy, cg.variable)
  )
  -- The denominator's copy slides up, its first column empty, and the
  -- output's entries fly into it.
  local denom_mover = denom:copy()
  local mover_target = numer:copy()
  C.column(mover_target[2], 1):set_opacity(0)
  denom_mover.target = mover_target
  scene:play(m.MoveToTarget(denom_mover))
  staging:look_at(system)
  scene:remove(denom_mover)
  scene:play(m.ReplacementTransform(system.output_vect_mob.elements:copy(), C.column(numer[2], 1),
    { path_arc = 90 * m.DEGREES }), m.FadeIn(m.VGroup(numer[1], numer[2].brackets, C.column(numer[2], 2),
    C.column(numer[2], 3))))
  scene:add(cg)
  staging:play_student_changes({ 'sassy', 'sassy', 'sassy' })
  scene:wait(2)

  local g1, g2, g3 = groups[1], groups[2], groups[3]
  scene:play(
    m.ApplyMethod(g1, function(g)
      g:scale(1 / scale_factor)
      g:next_to(g2, m.LEFT, m.MED_LARGE_BUFF)
    end),
    m.FadeIn(g2),
    m.FadeOut(system)
  )
  staging:play_student_changes({ 'horrified', 'horrified', 'horrified' }, { look_at = m.UP * 3 })
  local first_two = m.VGroup(g1, g2)
  scene:play(
    m.FadeIn(g3),
    m.ApplyMethod(first_two, function(g) g:next_to(g3, m.LEFT, m.MED_LARGE_BUFF) end)
  )
  scene:wait()

  local all = m.VGroup(g1, g2, g3)
  local brace = m.Brace(all, m.UP)
  local rule_text = m.TexText('“Cramer’s rule”')
  rule_text:next_to(brace, m.UP, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(brace), m.Write(rule_text))
  staging:play_student_changes({ 'pondering', 'erm', 'maybe' }, { look_at = brace })
  scene:wait(3)
end
