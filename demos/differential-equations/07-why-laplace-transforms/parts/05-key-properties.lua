-- KeyProperties (derivative_supplements.py), first two properties: e^{at}
-- transforms to 1/(s - a), and the transform is linear. Then the cut-in
-- CombinationOfExponentials: a sum of exponentials becomes a sum of poles.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local K = {}
C.key_properties = K

return function(scene)
  C.start(scene, 'Key properties', 157)
  -- Title
  local title = m.Text('Key Properties', { font_size = 72 }):to_edge(m.UP, 0.25)
  local underline = m.Line(title:get_corner(m.DL), title:get_corner(m.DR), { stroke_width = 2 })
  underline:scale(1.25):shift(m.DOWN * 0.05)
  scene:add(underline, title)

  local number_labels = m.VGroup()
  for n = 1, 3 do number_labels:add(m.Tex(n .. ')', { font_size = 72 })) end
  number_labels:arrange(m.DOWN, 1.5, { aligned_edge = m.LEFT })
  number_labels:next_to(title, m.DOWN, 0.7):to_edge(m.LEFT)

  local kw = { font_size = 48 }
  local exp_prop = C.lt_group(C.tex('e^{a@t}', { font_size = 60 }), C.dtex('{1 \\over @s - a}', kw))
  local lin_prop = C.lt_group(
    C.tex('a \\cdot ', 'f(@t)', ' + b \\cdot ', 'g(@t)', kw),
    C.tex('a \\cdot ', 'F(@s)', ' + b \\cdot ', 'G(@s)', kw))
  local deriv_prop = C.lt_group(C.tex("f'(@t)", kw), C.tex('@s F(@s) - f(0)', kw))
  local properties = m.VGroup(exp_prop, lin_prop, deriv_prop)
  properties:scale(1.25)
  for i = 1, 3 do
    local prop, num = properties[i], number_labels[i]
    prop:shift(m.RIGHT * (num:get_right()[1] + 0.25 - prop[1]:get_left()[1]) + m.UP * (num:get_y() - prop:get_y()))
  end
  exp_prop:shift(m.UP * 0.1)

  -- Show first properties
  scene:play(m.LaggedStart(m.FadeIn(number_labels[1], { shift = m.UP }), m.FadeIn(number_labels[2], { shift = m.UP }),
    { lag_ratio = 0.25 }), m.Create(underline))
  scene:wait()
  scene:play(m.Write(exp_prop[1]))
  scene:play(m.LaggedStart(
    m.GrowArrow(exp_prop[2]),
    m.FadeIn(exp_prop[3], { shift = m.RIGHT * 0.25 }),
    m.Write(exp_prop[4]),
    { lag_ratio = 0.5 }))
  scene:wait()

  -- Show linearity
  scene:section('Linearity', { source = 178 })
  scene:play(m.Write(lin_prop[1]))
  scene:play(m.LaggedStart(
    m.GrowArrow(lin_prop[2]),
    m.FadeIn(lin_prop[3], { shift = m.RIGHT * 0.25 }),
    m.TransformMatchingTex(lin_prop[1]:copy(), lin_prop[4], { path_arc = 45 * m.DEGREES })))
  scene:remove(lin_prop[4])
  scene:add(lin_prop[4])
  scene:wait()
  local f_rects = m.VGroup(C.rect(lin_prop[1][2], { buff = 0.1, color = m.TEAL, stroke_width = 2 }),
    C.rect(lin_prop[4][2], { buff = 0.1, color = m.TEAL, stroke_width = 2 }))
  local g_rects = m.VGroup(C.rect(lin_prop[1][4], { buff = 0.1, color = m.TEAL, stroke_width = 2 }),
    C.rect(lin_prop[4][4], { buff = 0.1, color = m.TEAL, stroke_width = 2 }))
  scene:play(m.Create(f_rects))
  scene:wait()
  scene:play(m.ReplacementTransform(f_rects, g_rects))
  scene:wait()
  scene:play(m.FadeOut(g_rects))

  K.number_labels, K.properties = number_labels, properties
  C.save('key_properties', scene)

  -- CombinationOfExponentials (edited in)
  C.start(scene, 'A combination of exponentials', 193)
  local combination = C.tex('\\sum_n', ' @c_n', ' e^{a_n@t}', { font_size = 72 })
  local result = C.dtex('\\sum_n', ' {@c_n', ' \\over @s - a_n}', { font_size = 72 })
  local group = C.lt_group(combination, result, { arrow_length = 4, label_font_size = 60, arrow_thickness = 6 })
  group:center()
  scene:play(m.FadeIn(combination, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.LaggedStart(
    m.GrowArrow(group[2]),
    m.FadeIn(group[3], { shift = m.RIGHT }),
    m.TransformFromCopy(combination[1], result[1]),
    m.TransformFromCopy(combination[2], result[2]),
    m.Write(result[3]),
    { lag_ratio = 0.2, run_time = 2 }))
  scene:wait()
end
