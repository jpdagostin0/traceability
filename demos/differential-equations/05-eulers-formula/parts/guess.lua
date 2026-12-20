-- ReferenceGuessingExp, FromGuessToLaplace and SolveDampedSpringEquation
-- (solving for s, with JustAlgebra and BothPositiveNumbers): a student asks
-- what x(t) is; the "trick" of guessing e^{st}, which a Laplace transform
-- makes systematic; plugging it in turns the equation into m s^2 + mu s +
-- k = 0, and without damping s = +-i sqrt(k/m) = +-i omega.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py and shm.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local G = {}
local y = function(t) return C.c(m.YELLOW, t) end

--- m x'' + mu x' + k x = 0 in parts.
function G.equation2()
  local c = C.COEF
  return C.row({ 'm', C.c(c[3], "x''(t)"), '+\\mu', C.c(c[2], "x'(t)"), '+k', C.c(c[1], 'x(t)'), '= 0' })
end

function G.reference_guessing_exp(scene)
  scene:section('So how do you solve it?', { source = 769 })
  C.fresh(scene)
  local eq = G.equation2():to_corner(m.UL)
  scene:add(eq)
  local staging = m.TeacherStudents(scene)
  local morty, stds = staging.teacher, staging:get_students()
  scene:add(staging.creatures)
  morty:change_mode('hesitant')
  staging:look_at(eq, { who = stds })
  scene:wait()
  staging:student_says(m.Tex('x(t) = ???'), { index = 3, target_mode = 'raise_left_hand' })
  scene:wait()
  staging:teacher_says("Here's a trick:", { target_mode = 'tease' })
  scene:wait(2)
  local eq_point = m.RIGHT * 5 + m.UP * 3
  morty:change_mode('raise_right_hand')
  staging:remove_bubbles()
  staging:look_at(eq_point)
  scene:wait()
  morty:change_mode('shruggie')
  scene:play(m.Blink(morty))
  scene:wait(2)
  staging:look_at(morty, { who = stds })
  scene:wait(2)
  scene:play(m.Blink(stds[3]))
end

function G.from_guess_to_laplace(scene)
  scene:section('A strategy', { source = 797 })
  C.fresh(scene)
  local strategy = m.VGroup(m.Text('“Strategy”', { font_size = 72, color = m.GREY_A }),
    m.VGroup(m.TexText('Guess', { font_size = 72 }), m.Tex('x(t) = e^{' .. y('s') .. 't}', { font_size = 72 })):arrange(m.RIGHT, 0.3))
  strategy:arrange(m.DOWN)
  scene:add(strategy)
  local exp_rect = m.SurroundingRectangle(strategy[2][2], { buff = m.SMALL_BUFF, color = m.PINK })
  local exp_words = m.Text('Why?', { font_size = 42, color = m.PINK }):next_to(exp_rect, m.RIGHT, m.SMALL_BUFF)
  local guess_rect = m.SurroundingRectangle(strategy[2][1], { buff = m.SMALL_BUFF, color = m.RED })
  local guess_words = m.Text('Seems dumb', { font_size = 36, color = m.RED }):next_to(guess_rect, m.DOWN, m.SMALL_BUFF)
  scene:play(m.LaggedStart(m.Create(guess_rect), m.FadeIn(guess_words, { lag_ratio = 0.1 }),
    m.Create(exp_rect), m.FadeIn(exp_words, { lag_ratio = 0.1 }), { lag_ratio = 0.25 }))
  scene:wait(3)
  local laplace = m.Tex('\\int_0^\\infty x(t) e^{-' .. y('s') .. 't} dt', { font_size = 72, display = true })
  laplace:move_to(strategy[2])
  scene:play(m.FadeOut(m.VGroup(strategy[2][1], guess_rect, guess_words), { shift = m.DOWN }),
    m.FadeOut(strategy[1]), m.FadeOut(m.VGroup(exp_rect, exp_words), { shift = m.LEFT * 0.5 }),
    m.FadeTransform(strategy[2][2], laplace), { run_time = 3 })
  local laplace_rect = m.SurroundingRectangle(laplace, { color = m.BLUE })
  local laplace_label = m.Text('Laplace Transform', { font_size = 72, color = m.BLUE }):next_to(laplace_rect, m.UP)
  scene:play(m.Write(laplace_label), m.Create(laplace_rect))
  scene:wait()
end

function G.solve_for_s(scene)
  scene:section('Guess e^{st}', { source = 808 })
  C.fresh(scene)
  local c = C.COEF
  local eq2 = G.equation2():to_corner(m.UL)
  scene:add(eq2)
  -- Hypothesis of e^{st}
  local hyp = m.VGroup(m.Text('Hypothesis: '), m.Tex(C.c(m.TEAL, 'x(t)') .. ' = e^{' .. y('s') .. 't}'))
  hyp:arrange(m.RIGHT):scale(0.8):to_corner(m.UR):shift(m.DOWN * 0.9)
  local sub_hyp = m.TexText('(For some $' .. y('s') .. '$)', { font_size = 36, color = m.GREY_B }):next_to(hyp[2], m.DOWN)
  scene:play(m.TransformFromCopy(eq2[6], hyp[2], { path_arc = C.PI / 4 }), m.Write(hyp[1]))
  scene:wait()
  scene:play(m.FadeIn(sub_hyp, { shift = m.DOWN * 0.25 }))
  scene:wait()

  -- Plug it in
  scene:section('Plug it in', { source = 812 })
  local est = 'e^{' .. y('s') .. 't}'
  local eq3 = C.row({ 'm', y('s') .. '^2 ' .. est, '+\\mu', y('s') .. ' ' .. est, '+k', est, '= 0' })
  eq3:next_to(eq2, m.DOWN, m.LARGE_BUFF, m.LEFT)
  for _, pair in ipairs({ { 6, 6 }, { 4, 4 }, { 2, 2 } }) do
    local src, dst = eq2[pair[1]], eq3[pair[2]]
    local rect = m.SurroundingRectangle(src, { buff = 0.05, stroke_width = 1, color = m.YELLOW })
    local arrow = m.Arrow(src:get_bottom(), dst:get_top(), { buff = 0.1 })
    scene:play(m.Create(rect))
    scene:play(m.GrowArrow(arrow), m.FadeTransform(src:copy(), dst), rect:animate():move_to(dst):match_width(dst))
    scene:play(m.FadeOut(arrow), m.FadeOut(rect))
  end
  scene:play(m.LaggedStart(m.TransformFromCopy(eq2[1], eq3[1]), m.TransformFromCopy(eq2[3], eq3[3]),
    m.TransformFromCopy(eq2[5], eq3[5]), m.TransformFromCopy(eq2[7], eq3[7]), { lag_ratio = 0.05 }))
  scene:wait()

  -- Factor and solve
  scene:section('Factor out e^{st}', { source = 831 })
  local eq4 = C.row({ est, '\\left( m' .. y('s') .. '^2 + \\mu ' .. y('s') .. ' + k \\right) = 0' })
  local eq5 = m.Tex('m' .. y('s') .. '^2 + \\mu ' .. y('s') .. ' + k', '= 0')
  local eq6 = m.Tex(y('s') .. ' = {-\\mu \\pm \\sqrt{\\mu^2 - 4mk} \\over 2m}', { display = true })
  local lines = m.VGroup(eq4, eq5, eq6):arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  lines:move_to(eq3, m.UL)
  scene:play(m.TransformMatchingTex(eq3, eq4, { path_arc = 30 * C.DEG, run_time = 1.5 }))
  local exp_rect = m.SurroundingRectangle(eq4[1], { color = m.YELLOW, stroke_width = 2 })
  local ne_0 = m.VGroup(m.Tex('\\ne'):rotate(C.PI / 2), m.Integer(0)):arrange(m.DOWN):next_to(exp_rect, m.DOWN)
  scene:play(m.Create(exp_rect))
  scene:wait()
  scene:play(m.Write(ne_0))
  scene:wait()
  scene:play(m.FadeOut(ne_0))
  scene:play(m.TransformFromCopy(eq4[2], eq5), m.FadeOut(exp_rect))
  -- JustAlgebra (overlay)
  local morty = m.Mortimer({ height = 2 }):to_corner(m.DR)
  scene:play(m.FadeIn(morty), m.PiCreatureSays(morty, 'Just algebra!', { target_mode = 'hooray' }))
  scene:play(m.Blink(morty))
  scene:play(m.RemovePiCreatureBubble(morty), m.FadeOut(morty))

  -- Show mirror image
  scene:play(m.TransformFromCopy(eq5, eq2:copy(), { rate_func = m.there_and_back_with_pause, run_time = 6 }),
    eq4:animate():set_opacity(0.25))
  scene:play(eq4:animate():set_opacity(1))

  -- Cover up mu terms
  scene:section('Without damping', { source = 858 })
  local boxes = m.VGroup(m.SurroundingRectangle(m.VGroup(eq2[3], eq2[4]), { color = c[2], stroke_width = 2 }))
  boxes:set_fill(m.BLACK, 0.8)
  scene:play(m.FadeIn(boxes))
  local simple = C.row({ y('s') .. ' = \\pm i', '\\sqrt{k / m}' }):next_to(eq5, m.DOWN, m.LARGE_BUFF, m.RIGHT)
  local omega_brace = m.Brace(simple[2], m.DOWN, { buff = m.SMALL_BUFF })
  local omega = omega_brace:get_tex('\\omega'):set_color(m.PINK)
  scene:play(m.FadeIn(simple))
  scene:wait()
  -- BothPositiveNumbers (overlay)
  local plus = m.Tex('k, m > 0', { color = m.GREEN }):next_to(simple, m.RIGHT, m.LARGE_BUFF)
  scene:play(m.FadeIn(plus, { shift = m.DOWN * 0.25 }))
  scene:wait(3)
  scene:play(m.GrowFromCenter(omega_brace), m.Write(omega), m.FadeOut(plus))
  scene:wait()

  -- Reminder of what s represents
  local s_rect = m.SurroundingRectangle(simple[1])
  scene:play(m.Create(s_rect))
  scene:wait()
  scene:play(s_rect:animate({ path_arc = -C.PI / 3, run_time = 2 }):replace(m.SurroundingRectangle(hyp[2]), nil, true))
  scene:wait()
  scene:play(m.FadeOut(s_rect))
  G.state = { eq2 = eq2, eq4 = eq4, eq5 = eq5, eq6 = eq6, simple = m.VGroup(simple, omega_brace, omega),
    boxes = boxes, hyp = hyp, sub_hyp = sub_hyp }
  -- Plugging in an imaginary s means rotation.
  scene:section('Imaginary s means oscillation', { source = 896 })
  local plane = m.ComplexPlane({ x_range = { -1.5, 1.5 }, y_range = { -1.5, 1.5 }, width = 3, height = 3,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1 } })
  plane:to_corner(m.DR, 0.5)
  local t = m.ValueTracker(0)
  local vect = m.always_redraw(function()
    return m.Arrow(plane:n2p(0, 0), plane:n2p(C.polar(1, t:get_value())), { buff = 0, color = m.TEAL, stroke_width = 4,
      tip_length = 0.2 })
  end)
  scene:play(m.FadeIn(plane), m.VFadeIn(vect))
  scene:play(m.ChangeValue(t, 3 * C.TAU, { run_time = 9, rate_func = m.linear }))
end

return G
