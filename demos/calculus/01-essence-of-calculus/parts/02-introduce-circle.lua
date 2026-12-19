-- IntroduceCircle: a circle of radius R, its area pi R squared, the
-- question why, rings unwrapping, and the fundamental theorem's symbols.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'

return function(scene)
  scene:section('The area of a circle', { source = 86 })
  scene:clear()
  local s = C.setup({ unwrapped_tip = m.RIGHT * 2 })
  local pi_creature = m.Randolph({ color = m.BLUE_C }):to_corner(m.DL)
  scene:add(pi_creature)

  -- introduce_area
  local area = m.Tex('\\text{Area}', '=', '\\pi', 'R', '^2')
  area:next_to(pi_creature:get_corner(m.UR), m.UR)
  scene:play(pi_creature:animate():change('pondering', s.circle))
  C.introduce_circle(scene, s)
  scene:wait()
  local R_copy = s.radius_label:copy()
  scene:play(pi_creature:animate():change('raise_right_hand', area),
    m.Transform(R_copy, area:get_part_by_tex('R')))
  scene:play(m.Write(area))
  scene:remove(R_copy)
  scene:wait()

  -- question_area
  local q_marks = m.Tex('???'):next_to(pi_creature, m.UP)
  local rings = C.get_rings(s)
  local reversed = m.VGroup()
  for i = rings:len(), 1, -1 do reversed:add(rings[i]) end
  rings = reversed
  local unwrapped = m.VGroup()
  for _, ring in ipairs(rings.submobjects) do unwrapped:add(C.get_unwrapped(s, ring, false)) end
  unwrapped:arrange(m.UP, m.SMALL_BUFF)
  unwrapped:move_to(s.unwrapped_tip, m.UP)
  scene:play(m.Write(q_marks), pi_creature:animate():change('confused', area))
  scene:wait()
  scene:play(m.FadeIn(rings, { run_time = 3, lag_ratio = 0.5 }), m.FadeOut(q_marks))
  scene:add(s.radius_group)
  scene:wait()
  scene:play(rings:animate({ run_time = 3, lag_ratio = 0.5, path_arc = math.pi / 2 })
    :rotate(math.pi / 2):move_to(unwrapped:get_top()))
  scene:play(m.Transform(rings, unwrapped, { run_time = 3, lag_ratio = 0.5 }))
  scene:wait()

  -- show_calculus_symbols
  scene:section('Integrals and derivatives', { source = 105 })
  local ftc = m.Tex('\\int_0^R', '\\frac{dA}{dr}', '\\,dr', '=', 'A(R)')
  ftc:shift(m.UP * 2)
  scene:play(m.ReplacementTransform(area:get_part_by_tex('R'):copy(), ftc:get_part_by_tex('int')),
    pi_creature:animate():change_mode('plain'))
  scene:wait()
  scene:play(m.ReplacementTransform(area:get_part_by_tex('Area'):copy(), ftc:get_part_by_tex('frac')),
    m.ReplacementTransform(area:get_part_by_tex('R'):copy(), ftc:get_part_by_tex('\\,dr')))
  scene:wait()
  scene:play(m.Write(m.VGroup(ftc[4], ftc[5])))
  scene:wait(2)
end
