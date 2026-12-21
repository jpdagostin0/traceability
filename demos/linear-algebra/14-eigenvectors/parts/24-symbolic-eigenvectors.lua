-- SymbolicEigenvectors: A v = lambda v, rewritten as (A - lambda I) v = 0, which needs det(A - lambda I) = 0.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A v = lambda v', { source = 327 })
  scene:clear()
  local V = C.V
  local Y, L = m.YELLOW, C.LAMBDA
  -- introduce_terms
  local expr = C.row({ 'A', V, '=', '\\lambda', V }, { colors = { nil, Y, nil, L, Y }, scale = 1.5 })
  expr:shift(m.UP + m.LEFT * 2)
  local A, v1, lamb, v2 = expr[1], expr[2], expr[4], expr[5]
  local A_brace = m.Brace(A, m.UP)
  local A_text = C.text('Transformation \\\\ matrix'):next_to(A_brace, m.UP)
  local lamb_brace = m.Brace(lamb, m.UP)
  local lamb_text = m.TexText('Eigenvalue', { color = L })
  lamb_text:next_to(lamb_brace, m.UP, m.SMALL_BUFF, m.LEFT)
  local v_text = m.TexText('Eigenvector', { color = Y })
  v_text:next_to(m.VGroup(v1, v2), m.DOWN, 1.5 * m.LARGE_BUFF)
  -- 2016 manim's Arrow was YELLOW_C by default.
  local v_arrows = m.VGroup(m.Arrow(v_text:get_top(), v1:get_bottom(), { color = m.YELLOW_C }),
    m.Arrow(v_text:get_top(), v2:get_bottom(), { color = m.YELLOW_C }))
  scene:play(m.Write(expr))
  scene:wait()
  scene:play(m.GrowFromCenter(A_brace), m.Write(A_text))
  scene:wait()
  scene:play(m.Write(v_text), m.Create(v_arrows))
  scene:wait()
  scene:play(m.GrowFromCenter(lamb_brace), m.Write(lamb_text))
  scene:wait(2)
  scene:play(m.FadeOut(A_brace), m.FadeOut(A_text), m.FadeOut(lamb_brace), m.FadeOut(lamb_text),
    m.FadeOut(v_text), m.FadeOut(v_arrows))

  -- contrast_multiplication_types
  scene:section('Two kinds of multiplication', { source = 356 })
  local left = m.VGroup(A, v1)
  local left_brace = m.Brace(left, m.UP)
  local left_text = left_brace:get_text('Matrix-vector multiplication')
  left_text:set_width(7.3):next_to(left_brace, m.UP, m.SMALL_BUFF):shift_onto_screen()
  local right = m.VGroup(lamb, v2)
  local right_brace = m.Brace(right, m.DOWN)
  local right_text = right_brace:get_text('Scalar multiplication', { color = L })
  right_text:set_width(5.3):next_to(right_brace, m.DOWN, m.SMALL_BUFF)
  for _, g in ipairs({ { left, left_brace, left_text }, { right, right_brace, right_text } }) do
    scene:play(m.GrowFromCenter(g[2]), m.Write(g[3], { run_time = 2 }))
    scene:play(g[1]:animate():scale(1.2), { rate_func = m.there_and_back })
    scene:wait()
  end
  -- Mortimer().to_edge(DOWN), a width-5 bubble, both to_edge(RIGHT).
  local morty = m.Mortimer({ height = 2.8 }):to_edge(m.DOWN)
  morty:change_mode('speaking')
  local solve = m.TexText('Solve for \\\\ $\\lambda$ and $\\vec{\\textbf{v}}$')
  local fix = m.TexText('Fix different \\\\ multiplication types'):scale(0.8)
  -- One bubble for both texts (manim's width 5, direction LEFT: up and to the
  -- right of Morty, tail down to him).
  local bubble = m.SpeechBubble(fix, { at = morty:get_corner(m.UR) + m.vec(-0.3, 0.1, 0), direction = m.LEFT }).shape
  m.VGroup(morty, bubble, fix):to_edge(m.RIGHT)
  solve:move_to(fix)
  scene:play(m.FadeIn(morty), m.FadeIn(bubble), m.FadeIn(solve))
  scene:play(m.Blink(morty))
  scene:wait(2)
  scene:play(m.Transform(solve, fix), morty:animate():change_mode('sassy'))
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(m.FadeOut(left_brace), m.FadeOut(left_text), m.FadeOut(right_brace), m.FadeOut(right_text),
    m.FadeOut(morty), m.FadeOut(bubble), m.FadeOut(solve))

  -- rewrite_righthand_side
  scene:section('Scaling as a matrix', { source = 371 })
  local scaling_by = m.VGroup(m.TexText('Scaling by'), m.Tex('\\lambda', { color = L })):arrange(m.RIGHT, 0.2)
  local arrow = m.Tex('\\Updownarrow')
  local matrix_multiplication = m.TexText('Matrix multiplication by')
  local id = m.Matrix({ { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } })
  local corner_group = m.VGroup(scaling_by, arrow, matrix_multiplication, id):arrange(m.DOWN, 0.25)
  corner_group:to_corner(m.UR)
  local entries = id:get_entries()
  scene:remove(id)
  local q_marks = m.VGroup()
  for _, e in ipairs(entries.submobjects) do q_marks:add(m.Tex('?'):move_to(e)) end
  q_marks:set_color_by_gradient(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  scene:play(m.TransformFromCopy(lamb, scaling_by[2]), m.Write(scaling_by[1]))
  scene:play(m.Write(m.VGroup(matrix_multiplication, arrow, id:get_brackets(), q_marks)), { run_time = 2 })
  scene:wait()
  local final_entries = entries:copy()
  scene:play(m.Transform(q_marks, final_entries, { lag_ratio = 0.5, run_time = 2 }))
  scene:wait()
  local mm = id:get_mob_matrix()
  local diag_l = m.VGroup()
  for i = 1, 3 do
    local e = q_marks[(i - 1) * 3 + i]
    diag_l:add(m.Tex('\\lambda', { color = L }):move_to(e))
  end
  local diag = m.VGroup(q_marks[1], q_marks[5], q_marks[9])
  scene:play(m.Transform(diag, diag_l))
  scene:wait()
  local ones = m.VGroup()
  for i = 1, 3 do ones:add(m.Tex('1'):move_to(diag_l[i])) end
  local new_lamb = m.Tex('\\lambda', { color = L }):next_to(id, m.LEFT)
  scene:play(m.ReplacementTransform(diag:copy(), new_lamb), m.Transform(diag, ones))
  local id_brace = m.Brace(id, m.DOWN)
  local id_text = m.Tex('I'):scale(1.5):next_to(id_brace, m.DOWN)
  scene:play(m.GrowFromCenter(id_brace), m.Write(id_text))
  scene:wait()
  local expr2 = C.row({ 'A', V, '=', '(', '\\lambda', 'I', ')', V },
    { colors = { nil, Y, nil, nil, L, nil, nil, Y }, scale = 1.5 })
  expr2:shift(expr[3]:get_center() - expr2[3]:get_center())
  C.morph(scene, expr, expr2, { 1, 2, 3, 5, 8 }, { added_anims = { m.TransformFromCopy(id_text, expr2[6]) } })
  scene:wait()
  scene:play(m.FadeOut(corner_group), m.FadeOut(q_marks), m.FadeOut(id_brace), m.FadeOut(id_text), m.FadeOut(new_lamb))

  -- reveal_as_linear_system
  scene:section('A linear system', { source = 405 })
  local expr3 = C.row({ 'A', V, '-', '(', '\\lambda', 'I', ')', V, '=', '\\vec{\\textbf{0}}' },
    { colors = { nil, Y, nil, nil, L, nil, nil, Y }, scale = 1.5 })
  expr3:shift(expr2[3]:get_center() - expr3[9]:get_center())
  C.morph(scene, expr2, expr3, { 1, 2, 9, 4, 5, 6, 7, 8 }, { path_arc = math.pi / 3 })
  scene:wait()
  local expr4 = C.row({ '(', 'A', '-', '\\lambda', 'I', ')', V, '=', '\\vec{\\textbf{0}}' },
    { colors = { nil, nil, nil, L, nil, nil, Y }, scale = 1.5 })
  expr4:shift(expr3[9]:get_center() - expr4[8]:get_center())
  C.morph(scene, expr3, expr4, { 2, 7, 3, 1, 4, 5, 6, 7, 8, 9 }, { path_arc = math.pi / 3 })
  scene:wait()
  local brace = m.Brace(m.VGroup(expr4[1], expr4[6]), m.DOWN)
  local brace_text = C.text('This matrix looks \\\\ something like')
  brace_text:next_to(brace, m.DOWN)
  brace_text:to_edge(m.LEFT)
  local lam = '\\textcolor{' .. string.format('#%06X', L) .. '}{\\lambda}'
  local big = m.Matrix({ { '3-' .. lam, '1', '4' }, { '1', '5-' .. lam, '9' }, { '2', '6', '5-' .. lam } }, { h_buff = 2.6 })
  big:scale(0.7)
  big:next_to(brace_text, m.DOWN)
  big:shift_onto_screen()
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text), m.Write(big))
  scene:wait()
  local vect_words = m.VGroup(m.TexText('We want a nonzero solution for'), m.Tex(V, { color = Y })):arrange(m.RIGHT, 0.2)
  vect_words:to_corner(m.UL)
  local arrow2 = m.Arrow(vect_words:get_bottom(), expr4[7]:get_top(), { color = m.YELLOW_C })
  scene:play(m.Write(vect_words), m.Create(arrow2))
  scene:wait()

  -- bring_in_determinant
  scene:section('We need a zero determinant', { source = 434 })
  -- Randolph(mode = 'speaking').to_edge(DOWN), flipped, a width-5 bubble.
  local randy = m.Randolph({ height = 3, color = m.BLUE_E }):to_edge(m.DOWN)
  randy:change_mode('speaking')
  randy:look_at(expr4)
  local words = m.VGroup(m.TexText('We need'), C.row({ '\\det(A-', '\\lambda', 'I)', '=0' }, { colors = { nil, L }, buff = 0.05 }))
  words:arrange(m.DOWN, 0.2)
  local bubble2 = randy:get_bubble(words)
  scene:play(m.FadeIn(randy), m.Create(bubble2.shape), m.Write(words))
  scene:play(m.Blink(randy))
  scene:sync(441.5)
  local equation = words[2]:copy()
  local fades = {}
  for _, mob in ipairs(scene.mobjects) do fades[#fades + 1] = m.FadeOut(mob) end
  scene:play(unpack(fades))
  scene:add(equation)
  scene:play(equation:animate():center():scale(1.5))
  scene:wait()
  -- The video cuts to NonZeroSolutionsVisually here (its equation at the top).
  scene:sync(445)
  C.nonzero_solutions(scene, { top = true, lead = 0.5 })
end
