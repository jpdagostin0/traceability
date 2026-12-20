-- EulersFormulaWrapper (the video on e^{it}, a titled screen; the
-- ImaginaryExponent clip is not shown) and ComplexEquation: Romeo and
-- Juliet packed into z = x + iy, with z' = i z, so z(t) = e^{it} z_0.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Imaginary exponents', { source = 1203 })
  scene:clear()
  C.video_wrapper(scene, 'Video on $e^{it}$', 'Imaginary exponents')

  scene:section('A complex number for both loves', { source = 1211 })
  scene:clear()
  -- Equation
  local equation = m.Tex('\\frac{d}{dt}', '\\Big[', 'x(t)', '+', 'i', 'y(t)', '\\Big]', '=', 'i', '\\cdot', '\\Big[',
    'x(t)', '+', 'i', 'y(t)', '\\Big]', { display = true })
  for _, i in ipairs({ 3, 12 }) do equation[i]:set_color(m.BLUE_B) end
  for _, i in ipairs({ 6, 15 }) do equation[i]:set_color(m.BLUE_D) end
  for _, i in ipairs({ 5, 9, 14 }) do equation[i]:set_color(m.RED) end
  equation:move_to(m.UP * 2)
  local braces = m.VGroup()
  local zts = m.VGroup()
  for _, range in ipairs({ { 2, 7 }, { 11, 16 } }) do
    local part = m.VGroup()
    for k = range[1], range[2] do part:add(equation[k]) end
    local brace = m.Brace(part, m.UP, { buff = m.SMALL_BUFF })
    brace:set_fill(m.GREY_A, 1)
    braces:add(brace)
    local zt = m.Tex('z', '(t)')
    zt[1]:set_color(m.BLUE)
    zt:next_to(brace, m.UP, m.SMALL_BUFF)
    zts:add(zt)
  end
  scene:add(equation)
  scene:play(m.GrowFromCenter(braces[1]), m.GrowFromCenter(braces[2]), m.FadeIn(zts, { shift = m.UP * 0.25 }))
  scene:wait()

  -- Show romeo and juilet
  local x_part, y_part = equation[3], equation[6]
  local juliet_label = m.TexText("Juliet's love", { font_size = 30 })
  juliet_label:next_to(x_part, m.DOWN, m.LARGE_BUFF)
  local romeo_label = m.TexText("Romeo's love", { font_size = 30 })
  romeo_label:next_to(y_part, m.DOWN, m.LARGE_BUFF)
  juliet_label:align_to(romeo_label, m.DOWN)
  m.VGroup(juliet_label, romeo_label):space_out_submobjects(1.5)
  local juliet_arrow = m.Arrow(x_part:get_bottom(), juliet_label:get_top(), { buff = 0.1, color = m.BLUE_B })
  local romeo_arrow = m.Arrow(y_part:get_bottom(), romeo_label:get_top(), { buff = 0.1, color = m.BLUE_D })
  scene:play(m.GrowArrow(juliet_arrow), m.FadeIn(juliet_label))
  scene:play(m.GrowArrow(romeo_arrow), m.FadeIn(romeo_label))
  scene:wait()

  -- Describe i
  scene:section('i is a 90 degree rotation', { source = 1219 })
  local i_part = equation[9]
  local i_label = m.TexText('90-degree rotation', { font_size = 30, color = m.RED })
  i_label:next_to(romeo_label, m.RIGHT, m.MED_LARGE_BUFF, m.DOWN)
  local i_arrow = m.Arrow(i_part:get_bottom(), i_label:get_top(), { color = m.RED })
  scene:play(m.GrowArrow(i_arrow), m.FadeIn(i_label, { shift = m.DR }))
  scene:wait()

  -- Show solution
  scene:section('e to the it', { source = 1225 })
  local all_labels = m.VGroup(romeo_label, juliet_label, i_label)
  local solution = m.Tex('z(t)', '=', 'e^{', 'i', 't}', 'z_0')
  solution[4]:set_color(m.RED)
  solution[6]:set_color(m.BLUE_D)
  solution:scale(1.5)
  solution:next_to(all_labels, m.DOWN, m.LARGE_BUFF)
  scene:play(m.TransformFromCopy(zts[1], solution[1]), m.Write(solution[2]))
  scene:play(m.Write(solution[3]), m.TransformFromCopy(equation[9], solution[4]), m.Write(solution[5]))
  scene:play(m.FadeIn(solution[6], { shift = m.DOWN * 0.1 }))
  scene:wait()
end
