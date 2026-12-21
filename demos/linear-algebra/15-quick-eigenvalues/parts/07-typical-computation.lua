-- TypicalComputation: the usual way, det(A - lambda I) = 0 expanded to the
-- characteristic polynomial and solved with the quadratic formula.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The usual computation', 72)
  local T = function(s) return C.tc(m.TEAL, s) end
  local words = m.TexText('Find the ' .. '\\textcolor{' .. C.hex(m.TEAL) .. '}{eigenvalues}' .. ' of ')
  local mat = m.IntegerMatrix({ { 3, 1 }, { 4, 1 } })
  mat:set_height(1)
  -- Text in the source: manimgl's Text is ~1.3x our TexText at 48.
  words:scale(1.3)
  local task = m.VGroup(words, mat)
  task:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  task:to_edge(m.UP)
  scene:add(task)
  -- The video keeps the recap's four equations in a box at the lower left.
  local v = C.tc(m.YELLOW, '\\vec{\\textbf{v}}')
  local A, lam = C.tc(m.BLUE, 'A'), C.LAMBDA
  local recap = m.VGroup()
  for k, parts in ipairs({
    { A, v, '=', lam, 'I', v },
    { A, v, '-', lam, 'I', v, '=', '\\vec{\\textbf{0}}' },
    { '(', A, '-', lam, 'I)', v, '=', '\\vec{\\textbf{0}}' },
    { '\\text{det}', '(', A, '-', lam, 'I)', '=', '0' },
  }) do
    local t = m.Tex(unpack(parts))
    t:shift(m.vec(-3.1, -0.7 - 0.75 * (k - 1), 0) - t:get_part_by_tex('=', { substring = false }):get_center())
    recap:add(t)
  end
  local box = m.Rectangle({ width = 7.4, height = 4.3, color = m.WHITE, stroke_width = 2 })
  box:move_to(m.vec(-3.6, -2.05, 0))
  scene:add(box, recap)
  scene:wait(3)

  -- Top line: det of the modified matrix = (3 - l)(1 - l) - (1)(4)
  local mod = m.Matrix({ { '3 - ' .. T('\\lambda'), '1' }, { '4', '1 - ' .. T('\\lambda') } }, { h_buff = 1.7 })
  local det_expression = C.get_det_mod_mat(mod)
  local eq = m.Tex('=')
  local rhs = C.row({ '(3 - ' .. T('\\lambda') .. ')', '(1 - ' .. T('\\lambda') .. ')', '-', '(1)', '(4)' })
  local top = m.VGroup(det_expression, eq, rhs)
  top:arrange(m.RIGHT)
  top:next_to(task, m.DOWN, m.LARGE_BUFF)

  scene:play(m.TransformFromCopy(mat, mod), m.FadeIn(m.VGroup(det_expression[1], det_expression[2])))
  scene:wait()
  scene:play(m.FadeIn(eq), m.TransformFromCopy(m.VGroup(mod:get_entries()[1], mod:get_entries()[4]),
    m.VGroup(rhs[1], rhs[2])))
  scene:play(m.FadeIn(rhs[3]), m.TransformFromCopy(m.VGroup(mod:get_entries()[2], mod:get_entries()[3]),
    m.VGroup(rhs[4], rhs[5])))
  scene:wait()

  -- Line 2: the four products of (3 - l)(1 - l), one by one.
  local eq2 = eq:copy():shift(m.DOWN)
  scene:add(eq2)
  local rhs2 = C.row({ '\\big(', '3', '-4' .. T('\\lambda'), '+' .. T('\\lambda^2'), '\\big)', '- 4' })
  rhs2:next_to(eq2, m.RIGHT)
  local alt_mid = m.Tex('-3' .. T('\\lambda'))
  alt_mid:move_to(rhs2[3])
  local bottoms = { rhs2[2], alt_mid, rhs2[3], rhs2[4] }
  local function half(part, side)
    local r = m.SurroundingRectangle(part, { buff = m.SMALL_BUFF })
    r:stretch(0.5, 1, { about_edge = side })
    return r
  end
  local pairs_ = { { m.LEFT, m.LEFT }, { m.LEFT, m.RIGHT }, { m.RIGHT, m.LEFT }, { m.RIGHT, m.RIGHT } }
  for k, pr in ipairs(pairs_) do
    local rects = m.VGroup(half(rhs[1], pr[1]), half(rhs[2], pr[2]))
    scene:add(rects, bottoms[k])
    scene:wait(0.5)
    if k == 2 then scene:remove(alt_mid) end
    scene:remove(rects)
  end
  scene:play(m.FadeIn(m.VGroup(rhs2[1], rhs2[5])),
    m.FadeTransform(m.VGroup(rhs[3], rhs[4], rhs[5]):copy(), rhs2[6]))
  scene:wait()

  -- Line 3
  local eq3 = eq2:copy():shift(m.DOWN)
  local rhs3 = m.Tex(T('\\lambda^2') .. ' - 4' .. T('\\lambda') .. ' - 1')
  rhs3:next_to(eq3, m.RIGHT)
  scene:play(m.TransformFromCopy(eq2, eq3, { path_arc = 45 * m.DEGREES }),
    m.TransformFromCopy(rhs2, rhs3, { path_arc = 45 * m.DEGREES, run_time = 1.5 }))
  scene:wait()

  scene:section('The characteristic polynomial', { source = 87 })
  local brace = m.Brace(rhs3, m.DOWN)
  local char_poly = m.VGroup(m.Text('Characteristic polynomial of', { font_size = 30, color = m.BLUE }), mat:copy())
  char_poly:arrange(m.RIGHT)
  char_poly:next_to(brace, m.DOWN)
  char_poly:shift_onto_screen()
  scene:play(m.GrowFromCenter(brace), m.FadeIn(char_poly, { shift = m.DOWN }))
  scene:wait()

  -- Roots
  local equals_zero = m.Tex('= 0')
  equals_zero:next_to(rhs3, m.RIGHT)
  local new_rhs3 = m.VGroup(rhs3, equals_zero)
  local root_words = C.row({ C.tc(m.TEAL_C, '\\lambda_1') .. ', ' .. C.tc(m.TEAL_B, '\\lambda_2') .. ' \\,=\\,',
    '\\text{roots}' })
  root_words:next_to(brace, m.DOWN)
  root_words:match_x(new_rhs3)
  local new_brace = m.Brace(new_rhs3)
  scene:play(m.FadeIn(root_words, { shift = m.DOWN }), m.FadeOut(char_poly, { shift = m.DOWN }),
    m.Transform(brace, new_brace), m.Write(equals_zero))
  scene:wait()

  scene:section('The quadratic formula', { source = 98 })
  local formula = m.Tex('\\frac{4 \\pm \\sqrt{4^2 - 4(1)(-1)}}{2}')
  local formula2 = m.Tex('= \\frac{4 \\pm \\sqrt{20}}{2}')
  local formula3 = m.Tex('= 2 \\pm \\sqrt{5}')
  formula:move_to(root_words[2], m.LEFT)
  formula:shift(0.5 * m.DL)
  scene:play(m.TransformFromCopy(rhs3, formula), m.FadeOut(root_words[2]),
    root_words[1]:animate():shift(0.5 * m.DL))
  scene:wait()
  local solution = m.VGroup(root_words[1], formula)
  -- manim shifts the row left by the width of the next piece; shift
  -- further where that piece would still leave the frame (the reader's
  -- det matrix is wider than manim's array, so the row starts further right).
  local function room(last, piece)
    local limit = m.FRAME_WIDTH / 2 - m.MED_SMALL_BUFF
    local over = last:get_right()[1] + m.MED_SMALL_BUFF + piece:get_width() - limit
    return math.max(piece:get_width(), over)
  end
  scene:play(solution:animate():shift(room(formula, formula2) * m.LEFT))
  formula2:next_to(formula, m.RIGHT)
  scene:play(m.FadeIn(formula2))
  scene:wait()
  solution:add(formula2)
  scene:play(solution:animate():shift(room(formula2, formula3) * m.LEFT))
  formula3:next_to(formula2, m.RIGHT)
  scene:play(m.FadeIn(formula3))
  scene:wait()

  scene:section('A much more direct way', { source = 110 })
  local full_rect = m.FullScreenFadeRectangle()
  local arrow = m.Arrow(mat:get_bottom(), formula3:get_top(), { color = m.YELLOW, stroke_width = 5 })
  scene:add(full_rect)
  scene:remove(task, formula3)
  scene:add(task, formula3)
  scene:play(m.FadeIn(full_rect))
  scene:play(m.GrowArrow(arrow))
  scene:wait()
end
