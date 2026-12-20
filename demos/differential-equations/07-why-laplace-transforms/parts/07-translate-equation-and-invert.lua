-- TranslateDifferentialEquationAndInvert (main_equations.py): the driven
-- oscillator's equation in the time domain becomes algebra in the s domain,
-- is solved for X(s), and the arrow turns around to invert the transform.
--
-- Adapted from 3Blue1Brown's Laplace series (_2025/laplace/main_equations.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'From an equation to algebra', 242)
  local kw = { font_size = 44 }
  local lhs = C.tex('m @a + \\mu @v + k @x = F_0 \\cos(@w t)', kw)
  local rhs1 = C.dtex('m @s^2 X(@s) + \\mu @s X(@s) + k X(@s) = \\frac{F_0 @s}{(@s^2 + @w^2)}', kw)
  local rhs2 = C.dtex('X(@s) \\left( m @s^2 + \\mu @s + k \\right) = \\frac{F_0 @s}{(@s^2 + @w^2)}', kw)
  local rhs3 = C.dtex('X(@s) = \\frac{F_0 @s}{\\left(@s^2 + @w^2\\right) \\left( m @s^2 + \\mu @s + k \\right)}', kw)
  lhs:move_to({ 0, 2, 0 })
  for _, r in ipairs({ rhs1, rhs2, rhs3 }) do r:move_to({ 0, -2, 0 }) end
  for _, t in ipairs({ lhs, rhs1, rhs2, rhs3 }) do
    if t:get_width() > 12.5 then t:set_width(12.5) end
  end
  local arrow = m.Arrow({ 0, lhs:get_bottom()[2] - 0.3, 0 }, { 0, rhs1:get_top()[2] + 0.3, 0 },
    { buff = 0, stroke_width = 6, tip_length = 0.3 })
  local arrow_label = m.Tex('\\mathcal{L}', { font_size = 72 }):next_to(arrow, m.RIGHT, 0.1)

  local ode_word = m.Text('Differential Equation'):next_to(lhs, m.DOWN)
  local algebra_word = m.Text('Algebra'):next_to(rhs1, m.DOWN)

  -- Domain backgrounds
  local time_domain = m.Rectangle({ width = 13.4, height = 4, fill_color = m.BLACK, fill_opacity = 1,
    stroke_color = m.BLUE, stroke_width = 2 }):move_to({ 0, 2, -0.05 })
  local s_domain = m.Rectangle({ width = 13.4, height = 4, fill_color = m.GREY_E, fill_opacity = 1,
    stroke_color = m.YELLOW, stroke_width = 2 }):move_to({ 0, -2, -0.05 })
  local time_label = m.Text('Time domain'):next_to(time_domain:get_corner(m.UL), m.DR, 0.35)
  local s_label = m.Text('s domain'):next_to(s_domain:get_corner(m.UL), m.DR, 0.35)
  scene:add(time_domain, time_label, s_domain, s_label)

  -- Do the algebra
  scene:play(m.FadeIn(lhs, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.GrowArrow(arrow), m.FadeIn(arrow_label, { shift = m.DOWN }))
  scene:play(m.TransformMatchingShapes(lhs:copy(), rhs1, { path_arc = -10 * m.DEGREES }))
  scene:wait()
  scene:play(m.FadeIn(algebra_word, { shift = m.DOWN * 0.5 }),
    m.TransformMatchingShapes(rhs1, rhs2, { path_arc = -30 * m.DEGREES }))
  scene:play(m.TransformMatchingShapes(rhs2, rhs3, { path_arc = -10 * m.DEGREES }))
  scene:wait()

  -- Show inversion
  scene:section('Inverting', { source = 257 })
  local inv_L = m.Tex('\\mathcal{L}^{-1}', { font_size = 72 }):next_to(arrow, m.LEFT, m.SMALL_BUFF)
  local xt = m.Text('Solution', { font_size = 72 }):next_to(arrow, m.UP, 0.4)
  local lhs_target = lhs:copy():scale(0.5):to_corner(m.UR)
  scene:play(m.LaggedStart(
    m.Rotate(arrow, math.pi),
    m.ReplacementTransform(arrow_label, inv_L),
    m.Transform(lhs, lhs_target)))
  scene:play(m.FadeIn(xt, { shift = m.UP * 2 }))
  scene:wait()
end
