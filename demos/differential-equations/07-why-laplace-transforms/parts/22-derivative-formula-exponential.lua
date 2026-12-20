-- DerivativeFormula (derivatives.py), second half: explanation one. Put
-- f(t) = e^{at} in the square: F(s) = 1/(s - a), f'(t) = a e^{at}, whose
-- transform is a/(s - a): multiplication by a, not s?! Adding
-- (s - a)/(s - a) and taking 1 away gives s/(s - a) - 1, which is
-- s F(s) - f(0), since f(0) = e^{a 0} = 1.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Explanation one: e^{at}', { source = 1096 })
  C.restore('derivative', scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 8 / 9.39, focus = { -1.0, -0.61, 0 } })
  local D = C.derivative
  local kw = { font_size = 72 }
  local ft, Fs, dft, sFs, equals = D.ft, D.Fs, D.dft, D.sFs, D.equals
  local lt_arrows, deriv_arrow, s_mult_arrow = D.lt_arrows, D.deriv_arrow, D.s_mult_arrow
  local fade_group = m.VGroup(deriv_arrow, deriv_arrow.label, s_mult_arrow, s_mult_arrow.label,
    lt_arrows[2], lt_arrows[2].label, dft, sFs)

  local eat = {
    C.tex('f(@t)', ' = e^{a@t}', kw),
    C.dtex('F(@s)', ' = {1 \\over @s - a}', kw),
    C.tex("f'(@t)", ' = ', 'a \\cdot ', 'e^{a@t}', kw),
    C.dtex('{a \\over @s - a}', kw),
  }
  -- for term, eat_term, corner in zip(terms, eat_terms, [DR, UR, DL, UL])
  eat[1]:move_to(ft, m.DR)
  eat[2]:move_to(Fs, m.UR)
  eat[3]:move_to(dft, m.DL)
  eat[4]:move_to(sFs, m.UL)
  eat[4]:align_to(eat[2], m.DOWN)

  scene:remove(ft)
  scene:play(m.ReplacementTransform(ft, eat[1][1]), m.Write(eat[1][2]),
    fade_group:animate():set_opacity(0.2))
  scene:wait()
  scene:section('Its transform', { source = 1106 })
  scene:play(m.TransformFromCopy(eat[1][2], eat[2][2], { path_arc = -45 * m.DEGREES, run_time = 1.5 }),
    m.ReplacementTransform(Fs, eat[2][1]),
    m.VGroup(s_mult_arrow, s_mult_arrow.label):animate():shift(m.DOWN * 0.4))
  scene:wait()
  scene:section('Its derivative', { source = 1119 })
  scene:play(m.VGroup(deriv_arrow, deriv_arrow.label, dft):animate():set_opacity(1))
  scene:wait()
  scene:remove(dft)
  scene:play(m.TransformFromCopy(eat[1][2], eat[3][4], { path_arc = -45 * m.DEGREES, run_time = 1.5 }),
    m.ReplacementTransform(dft, eat[3][1]), m.FadeIn(eat[3][2]))
  scene:play(m.Write(eat[3][3]))
  scene:wait()

  -- Show transform of right hand side
  scene:section('Linearity carries the a along', { source = 1125 })
  local left_copy = m.VGroup(eat[1][2], lt_arrows[1], lt_arrows[1].label, eat[2][2]):copy()
  local shift = eat[3][4]:get_center() - eat[1][2]:get_center()
  local a_dot_copy = eat[3][3]:copy()
  local a_dot_rect = C.rect(a_dot_copy, { buff = 0.1, color = m.TEAL, stroke_width = 2 })
  scene:play(left_copy:animate():shift(shift), sFs:animate():shift(m.DOWN * 3.0), { run_time = 1.5 })
  scene:play(m.Create(a_dot_rect))
  scene:play(m.VGroup(a_dot_copy, a_dot_rect):animate():next_to(left_copy[4], m.LEFT, 0.1))
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(left_copy[1], left_copy[2], left_copy[3])),
    m.ReplacementTransform(m.VGroup(left_copy[4], a_dot_copy), eat[4]),
    m.FadeOut(a_dot_rect, { shift = m.LEFT }),
    m.VGroup(lt_arrows[2], lt_arrows[2].label):animate():set_opacity(1))
  scene:wait()

  -- Differentiation to multiplication
  scene:section('Multiplication by a?', { source = 1132 })
  local randy = m.Randolph({ height = 3 })
  randy:next_to(eat[2], m.DOWN, 0.7):shift(m.LEFT * 2)
  local mult_a_arrow = m.CurvedArrow(eat[2]:get_bottom() + m.RIGHT * 0.8, eat[4]:get_bottom(), { angle = 120 * m.DEGREES })
  local rect = C.rect(deriv_arrow.label, { color = m.TEAL, stroke_width = 4 })
  local mult_word = m.Text('Multiplication')
  local times_a = C.tex('\\times a', kw)
  mult_word:next_to(mult_a_arrow, m.DOWN)
  times_a:next_to(mult_a_arrow, m.DOWN)
  C.frame_to(scene, { -1.1, -1.43 }, 11.38, { added_anims = { m.FadeIn(randy),
    randy:animate():change('shruggie', eat[4]) } })
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.Create(rect))
  scene:play(m.LaggedStart(randy:animate():change('pondering', mult_word),
    m.Transform(rect, C.rect(mult_word, { color = m.TEAL, stroke_width = 4 })),
    m.Write(mult_word), m.Create(mult_a_arrow), { lag_ratio = 0.2 }))
  scene:play(m.FadeOut(rect))
  scene:wait()
  scene:play(randy:animate():change('erm', mult_word))
  scene:play(m.FadeTransform(mult_word, times_a))
  scene:play(m.Blink(randy))
  scene:wait()

  -- Contrast against multiplication by s
  scene:section('Not multiplication by s', { source = 1142 })
  equals:next_to(eat[4], m.DOWN, 0.35)
  local q_marks = m.VGroup(m.Tex('???', { font_size = 60, color = m.RED }), m.Tex('???', { font_size = 60, color = m.RED }))
  q_marks[1]:next_to(s_mult_arrow.label, m.UP)
  q_marks[2]:next_to(equals, m.RIGHT)
  local sFs_target = sFs:copy():set_opacity(1)
  sFs_target:next_to(equals, m.DOWN, 0.35)
  scene:play(m.LaggedStart(
    m.FadeOut(randy, { shift = m.DL * 0.25 }),
    m.FadeOut(mult_a_arrow),
    m.FadeOut(times_a),
    m.VGroup(s_mult_arrow, s_mult_arrow.label):animate():set_opacity(1),
    m.Write(equals),
    m.Transform(sFs, sFs_target),
    m.Write(q_marks)))
  scene:wait()

  -- Show algebra
  scene:section('A little algebra', { source = 1149 })
  local added_frac = C.dtex('+ {@s - a \\over @s - a}', kw):next_to(eat[4], m.RIGHT, 0.1)
  local minus_one = C.tex('-1', kw):next_to(added_frac, m.RIGHT, 0.25)
  local added_frac_rect = C.rect(added_frac, { buff = 0.1, color = m.BLUE, stroke_width = 1 })
  local plus_one = m.Tex('+ 1', { font_size = 60, color = m.BLUE }):next_to(added_frac_rect, m.DOWN)
  local cover_rect = C.rect(m.VGroup(equals, sFs), { buff = 0.25, stroke_width = 0, fill_color = m.BLACK, fill_opacity = 0.8 })
  local combined = C.dtex('{a + @s - a \\over @s - a}', kw):move_to(eat[4], m.LEFT)
  local clean = C.dtex('{@s \\over @s - a}', kw):move_to(eat[4], m.LEFT)
  scene:play(m.FadeIn(cover_rect), m.FadeIn(added_frac_rect), m.TransformFromCopy(eat[4], added_frac))
  scene:play(m.Write(plus_one))
  scene:wait()
  scene:play(m.Write(minus_one))
  scene:wait()
  scene:section('Combining the fractions', { source = 1162 })
  scene:play(m.ReplacementTransform(m.VGroup(eat[4], added_frac), combined),
    m.Transform(added_frac_rect, C.rect(combined, { buff = 0.1, color = m.BLUE, stroke_width = 1 })),
    minus_one:animate():next_to(combined, m.RIGHT), m.FadeOut(plus_one), { run_time = 1.5 })
  scene:wait()
  scene:play(m.TransformMatchingShapes(combined, clean, { run_time = 1 }),
    m.Transform(added_frac_rect, C.rect(clean, { buff = 0.1, color = m.BLUE, stroke_width = 1 })),
    minus_one:animate():next_to(clean, m.RIGHT))
  scene:wait()

  -- Emphasize how this matches the rule
  scene:section('s times F(s)', { source = 1169 })
  local pole_rect = C.rect(eat[2][2], { buff = 0.1, color = m.BLUE, stroke_width = 1 })
  scene:play(m.FadeOut(added_frac_rect), m.FadeOut(q_marks[1], { shift = m.RIGHT * 0.25 }), m.Create(pole_rect))
  scene:play(m.Transform(pole_rect, C.rect(clean, { buff = 0.1, color = m.BLUE, stroke_width = 1 })),
    m.TransformFromCopy(eat[2][2], clean, { path_arc = 10 * m.DEGREES }), { run_time = 2 })
  scene:play(m.FadeOut(pole_rect, { run_time = 0.5 }))
  scene:wait(0.5)

  -- Emphasize minus f(0)
  scene:section('Minus the initial condition', { source = 1173 })
  local low = m.VGroup(equals, sFs)
  scene:add(low, cover_rect)
  local both = m.VGroup(clean, minus_one)
  scene:play(m.FadeOut(cover_rect), low:animate():set_x(both:get_x()), m.FadeOut(q_marks[2]))
  local quirk_rects = m.VGroup(C.rect(minus_one, { buff = 0.1, color = m.RED, stroke_width = 2 }),
    C.rect({ sFs[3], sFs[4] }, { buff = 0.1, color = m.RED, stroke_width = 2 }))
  local minus_e_zero = C.tex(' - e^{a\\textcolor{' .. C.hex(m.BLUE) .. '}{0}}', kw):next_to(quirk_rects[2], m.DOWN)
  scene:play(m.Create(quirk_rects))
  scene:wait()
  scene:play(m.TransformFromCopy(eat[1][2], minus_e_zero, { run_time = 2 }))
  scene:wait(2)
  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(quirk_rects[1], quirk_rects[2], minus_e_zero),
    { lag_ratio = 0.5, run_time = 1 }))
  D.eat, D.clean, D.minus_one, D.low = eat, clean, minus_one, low
  C.save('derivative2', scene)
end
