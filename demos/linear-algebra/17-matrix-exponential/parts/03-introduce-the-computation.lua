-- IntroduceTheComputation: e to a matrix is not repeated multiplication;
-- the Taylor series of e^x, its terms for x = 2 and 3, the same series
-- written for pi i and for a matrix (exp as a definition), matrix squares
-- and cubes, scaling and adding matrices, the partial sums for the matrix
-- with pi off the diagonal tending to -I, and those for a 3x3 matrix.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local unpack = unpack or table.unpack

local function factorial(n)
  local f = 1
  for k = 2, n do f = f * k end
  return f
end

local function matmul(a, b)
  local n = #a
  local out = {}
  for i = 1, n do
    out[i] = {}
    for j = 1, n do
      local s = 0
      for k = 1, n do s = s + a[i][k] * b[k][j] end
      out[i][j] = s
    end
  end
  return out
end

-- The series X^0 + X^1 + X^2/2 + X^3/6 + ... + X^n/n! + ... with X a part
-- of its own (coloured `color`), as a Tex of parts.
local function series(x, color, opts)
  local parts = { x, '^0', '+', x, '^1', '+', '\\frac{1}{2}', x, '^2', '+', '\\frac{1}{6}', x, '^3',
    '+', '\\cdots', '+', '\\frac{1}{n!}', x, '^n', '+', '\\cdots' }
  parts[#parts + 1] = opts or {}
  local tex = m.Tex(unpack(parts))
  for _, i in ipairs({ 1, 4, 8, 12, 18 }) do tex[i]:set_color(color) end
  return tex
end

-- show_mat_mult: each entry of the product, a row and a column boxed.
local function show_mat_mult(scene, dim, m1_terms, m2_terms, rhs_terms, per_term, between_terms)
  per_term, between_terms = per_term or 0.1, between_terms or 0.35
  for n = 0, dim * dim - 1 do
    local i, j = math.floor(n / dim), n % dim
    local row, col = m.VGroup(), m.VGroup()
    for k = 0, dim - 1 do
      row:add(m1_terms[dim * i + k + 1])
      col:add(m2_terms[j + k * dim + 1])
    end
    local row_rect = m.SurroundingRectangle(row, { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
    local col_rect = m.SurroundingRectangle(col, { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
    scene:add(row_rect, col_rect)
    scene:wait(per_term * dim)
    scene:add(rhs_terms[n + 1])
    scene:wait(between_terms)
    scene:remove(row_rect, col_rect)
  end
end

return function(scene)
  scene:section('A matrix in the exponent', { source = 84 })
  scene:clear()
  -- Matrix in exponent
  local base = m.Tex('e')
  base:set_height(1.0)
  local matrix = m.IntegerMatrix({ { 3, 1, 4 }, { 1, 5, 9 }, { 2, 6, 5 } })
  matrix:move_to(base:get_corner(m.UR), m.DL)
  local matrix_exp = m.VGroup(base, matrix)
  matrix_exp:set_height(2)
  matrix_exp:to_corner(m.UL)
  matrix_exp:shift(m.RIGHT * 3)
  local randy = m.Randolph({ height = 2 }):to_corner(m.DL)
  matrix:save_state()
  matrix:center()
  matrix:set_height(2.5)
  scene:add(randy)
  matrix:get_brackets():set_opacity(1)
  scene:play(randy:animate():change('pondering', matrix), m.Write(matrix:get_brackets()),
    m.ShowIncreasingSubsets(matrix:get_entries()))
  scene:play(m.Restore(matrix), m.Write(base), randy:animate():change('erm', base))
  scene:play(m.Blink(randy))

  -- Question the repeated multiplication implication
  local rhs = m.Tex('=', 'e \\cdot e \\dots e \\cdot e')
  rhs:set_height(0.75 * base:get_height())
  rhs:next_to(matrix_exp, m.RIGHT)
  rhs:align_to(base, m.DOWN)
  local brace = m.Brace(rhs[2], m.DOWN)
  local brace_label = m.VGroup(matrix:copy():scale(0.5), m.Text('times?'))
  brace_label:arrange(m.RIGHT)
  brace_label:next_to(brace, m.DOWN, m.SMALL_BUFF)
  local bubble_words = m.TexText("I'm sorry,\\\\what?!"):scale(0.75)
  scene:play(m.FadeTransform(base:copy(), rhs), m.GrowFromCenter(brace),
    m.ReplacementTransform(matrix:copy(), brace_label[1], { path_arc = 30 * m.DEGREES, run_time = 2,
      rate_func = m.squish_rate_func(m.smooth, 0.3, 1) }),
    m.Write(brace_label[2], { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }),
    m.PiCreatureSays(randy, bubble_words, { target_mode = 'angry' }))
  scene:wait()

  -- This is nonsense.
  local false_equation = m.VGroup(matrix_exp, rhs, brace, brace_label)
  local morty = m.Mortimer({ height = 2 }):to_corner(m.DR)
  false_equation:generate_target()
  false_equation.target:scale(0.5)
  false_equation.target:next_to(morty, m.UL)
  local fe_rect = m.SurroundingRectangle(false_equation.target, { color = m.GREY_BROWN })
  local cross = m.Cross(false_equation.target[2], { stroke_width = 5 })
  local nonsense = m.Text('This would be nonsense', { color = m.RED })
  nonsense:match_width(fe_rect)
  nonsense:next_to(fe_rect, m.UP)
  scene:play(m.MoveToTarget(false_equation), m.RemovePiCreatureBubble(randy, { target_mode = 'hesitant' }),
    m.FadeIn(morty), m.ShowCreation(fe_rect))
  scene:play(m.ShowCreation(cross), m.FadeIn(nonsense))
  scene:play(m.Blink(morty))
  scene:wait()
  local false_group = m.VGroup(false_equation, fe_rect, cross, nonsense)

  -- Show Taylor series
  scene:section('The Taylor series of e to the x', { source = 93 })
  local real_equation = m.Tex('e^', 'x', '=', 'x', '^0', '+', 'x', '^1', '+', '\\frac{1}{2}', 'x', '^2', '+',
    '\\frac{1}{6}', 'x', '^3', '+', '\\cdots', '+', '\\frac{1}{n!}', 'x', '^n', '+', '\\cdots')
  local xs = m.VGroup()
  for _, i in ipairs({ 2, 4, 7, 11, 15, 21 }) do
    real_equation[i]:set_color(m.YELLOW)
    xs:add(real_equation[i])
  end
  real_equation:set_width(m.FRAME_WIDTH - 2.0)
  real_equation:to_edge(m.UP)
  local real_rhs = m.VGroup()
  for i = 4, real_equation:len() do real_rhs:add(real_equation[i]) end
  local real_label = m.Text('Real number', { color = m.YELLOW, font_size = 24 })
  real_label:to_corner(m.UL, m.MED_SMALL_BUFF)
  -- manim's Arrow(real_label, x): from under the label to the superscript x
  -- (a part's left edge is the whole formula's, so aim at its ink centre).
  local real_arrow = m.Arrow(real_label:get_bottom() + m.vec(0, -0.05, 0),
    real_equation[2]:get_center() + m.vec(-0.14, 0.06, 0), { buff = 0 })
  local taylor_brace = m.Brace(real_rhs, m.DOWN)
  local taylor_label = m.TexText('Taylor series'):next_to(taylor_brace, m.DOWN)

  scene:play(m.TransformFromCopy(base, real_equation[1]), m.FadeTransform(matrix:copy(), real_equation[2]),
    m.FadeIn(real_label, { shift = m.UR }), m.GrowArrow(real_arrow), randy:animate():change('thinking', real_label),
    morty:animate():look_at(real_label))
  scene:wait()
  local rest = m.VGroup()
  for i = 4, real_equation:len() do rest:add(real_equation[i]) end
  scene:play(m.Write(real_equation[3]), m.LaggedStartMap(m.FadeIn, rest), randy:animate():change('pondering', real_equation),
    morty:animate():change('pondering', real_equation))
  scene:play(m.Blink(morty))
  false_group:generate_target()
  false_group.target:scale(0.7):to_edge(m.DOWN)
  scene:play(m.MoveToTarget(false_group), m.GrowFromCenter(taylor_brace), m.FadeIn(taylor_label, { shift = m.DOWN * 0.5 }))
  scene:wait()

  -- Taylor series example
  scene:section('Plugging in 2', { source = 100 })
  local ex_rhs = m.Tex('{2}^0', '+', '{2}^1', '+', '{{2}^2 \\over 2}', '+', '{{2}^3 \\over 6}', '+',
    '{{2}^4 \\over 24}', '+', '{{2}^5 \\over 120}', '+', '{{2}^6 \\over 720}', '+', '{{2}^7 \\over 5040}', '+',
    '\\cdots')
  ex_rhs:next_to(real_rhs, m.DOWN, 0.75)
  local ex_parts = {}
  for i = 1, 17, 2 do ex_parts[#ex_parts + 1] = ex_rhs[i] end
  local term_brace = m.Brace(ex_parts[1], m.DOWN)
  local frac = m.Tex('1', { font_size = 36 })
  frac:next_to(term_brace, m.DOWN, m.SMALL_BUFF)
  local rects = m.VGroup()
  for n = 0, 10 do
    rects:add(m.Rectangle({ height = 2 ^ n / factorial(n), width = 1 }))
  end
  rects:arrange(m.RIGHT, 0, { aligned_edge = m.DOWN })
  for i, r in ipairs(rects.submobjects) do
    r:set_fill(m.interpolate_color(m.BLUE, m.GREEN, (i - 1) / 10), 1)
  end
  rects:set_stroke(m.WHITE, 1)
  rects:set_width(7)
  rects:to_edge(m.DOWN)

  scene:play(m.ReplacementTransform(taylor_brace, term_brace), m.FadeTransform(real_rhs:copy(), ex_rhs),
    m.FadeOut(false_group, { shift = m.DOWN }), m.FadeOut(taylor_label, { shift = m.DOWN }), m.FadeIn(frac))
  local term_values = m.VGroup()
  for n = 0, 10 do
    local rect = rects[n + 1]
    local fact = factorial(n)
    local ex_part = ex_parts[math.min(n + 1, #ex_parts)]
    local value = m.DecimalNumber(2 ^ n / fact, { color = m.GREY_A })
    value:set_width(math.min(value:get_width(), 0.6 * rect:get_width()))
    value:next_to(rect, m.UP, m.SMALL_BUFF)
    local new_brace = m.Brace(ex_part, m.DOWN)
    local new_frac = m.Tex(fact == 1 and tostring(2 ^ n) or string.format('%d / %d', 2 ^ n, fact), { font_size = 36 })
    new_frac:next_to(new_brace, m.DOWN, m.SMALL_BUFF)
    scene:play(m.Transform(term_brace, new_brace), m.FadeTransform(frac, new_frac), { run_time = 0.6 })
    frac = new_frac
    rect:save_state()
    rect:stretch(0.001, 2, { about_edge = m.DOWN })
    rect:set_opacity(0)
    scene:play(m.Restore(rect), m.FadeIn(value, { shift = m.UP * 0.2 }), randy:animate():look_at(rect),
      morty:animate():look_at(rect), { run_time = 0.8 })
    term_values:add(value)
  end
  scene:play(m.FadeOut(frac))

  local sum_value = m.DecimalNumber(math.exp(2), { num_decimal_places = 4, font_size = 36 })
  sum_value:next_to(ex_rhs, m.DOWN, 0.6)
  scene:play(m.Transform(term_brace, m.Brace(ex_rhs, m.DOWN)), randy:animate():change('thinking', sum_value),
    morty:animate():change('tease', sum_value), m.FadeIn(sum_value))
  scene:play(m.Blink(randy))
  local lhs = m.Tex('e \\cdot e =')
  lhs:match_height(real_equation[1])
  lhs:next_to(ex_rhs, m.LEFT)
  scene:play(m.Write(lhs))
  scene:play(m.Blink(morty))
  scene:play(m.Blink(randy))

  -- Increment input
  scene:section('Plugging in 3', { source = 121 })
  local threes_rhs = m.Tex('{3}^0', '+', '{3}^1', '+', '{{3}^2 \\over 2}', '+', '{{3}^3 \\over 6}', '+',
    '{{3}^4 \\over 24}', '+', '{{3}^5 \\over 120}', '+', '{{3}^6 \\over 720}', '+', '{{3}^7 \\over 5040}', '+',
    '\\cdots')
  threes_rhs:replace(ex_rhs)
  local new_lhs = m.Tex('e \\cdot e \\cdot e = ')
  new_lhs:match_height(lhs)
  new_lhs:move_to(lhs, m.RIGHT)
  local anims = {}
  local unit_height = 0.7 * rects[1]:get_height()
  for n = 0, 10 do
    local rect, value_mob = rects[n + 1], term_values[n + 1]
    local new_value = 3 ^ n / factorial(n)
    local target = rect:copy()
    target:stretch_to_fit_height(unit_height * new_value)
    target:align_to(rect, m.DOWN)
    anims[#anims + 1] = m.Transform(rect, target)
    local new_mob = m.DecimalNumber(new_value, { color = m.GREY_A })
    new_mob:match_height(value_mob)
    new_mob:next_to(target, m.UP, m.SMALL_BUFF)
    anims[#anims + 1] = m.Transform(value_mob, new_mob)
  end
  scene:play(m.FadeOut(ex_rhs, { shift = m.UP * 0.5 }), m.FadeIn(threes_rhs, { shift = m.UP * 0.5 }))
  local new_sum = m.DecimalNumber(math.exp(3), { num_decimal_places = 4, font_size = 36 }):move_to(sum_value)
  anims[#anims + 1] = m.Transform(sum_value, new_sum)
  scene:play(unpack(anims))
  scene:play(m.FadeOut(lhs, { shift = m.UP * 0.5 }), m.FadeIn(new_lhs, { shift = m.UP * 0.5 }))
  scene:wait()

  -- Isolate polynomial
  scene:section('Other inputs', { source = 132 })
  local real_lhs = m.VGroup(real_equation[1], real_equation[2], real_equation[3], real_label, real_arrow)
  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(new_lhs, threes_rhs, term_brace, sum_value, rects, term_values)),
    real_lhs:animate():set_opacity(0.2), randy:animate():change('erm', real_equation),
    morty:animate():change('thinking', real_equation), { run_time = 1 })
  scene:play(m.Blink(morty))

  -- Alternate inputs
  local pii_rhs = series('(\\pi i)', m.BLUE)
  pii_rhs:match_width(real_rhs)
  local mat_tex = '\\left[ \\begin{array}{ccc} 3 & 1 & 4 \\\\ 1 & 5 & 9 \\\\ 2 & 6 & 5 \\end{array} \\right]'
  local mat_rhs = series(mat_tex, m.TEAL)
  mat_rhs:scale(0.5)
  pii_rhs:next_to(real_rhs, m.DOWN, 0.7)
  mat_rhs:next_to(pii_rhs, m.DOWN, 0.7)
  scene:play(m.FlashAround(real_rhs))
  scene:wait()
  scene:play(morty:animate():change('raise_right_hand', pii_rhs), m.FadeTransform(real_rhs:copy(), pii_rhs))
  scene:play(m.Blink(randy))
  scene:play(m.FadeTransform(real_rhs:copy(), mat_rhs))
  scene:play(randy:animate():change('maybe', mat_rhs))
  scene:wait()
  local why = m.Text('Why?', { font_size = 36 })
  why:next_to(randy, m.UP, m.MED_SMALL_BUFF, m.LEFT)
  scene:play(randy:animate():change('confused', mat_rhs:get_corner(m.UL)), m.Write(why))
  scene:play(m.Blink(randy))
  local reassurance = m.VGroup(m.Text('I know it looks complicated.', { font_size = 24 }),
    m.Text("Don't panic.", { font_size = 24 }))
  reassurance:arrange(m.DOWN)
  reassurance:next_to(morty, m.LEFT, m.MED_SMALL_BUFF, m.UP)
  reassurance:set_color(m.GREY_A)
  for _, words in ipairs(reassurance.submobjects) do scene:play(m.FadeIn(words)) end
  scene:play(m.Blink(morty))

  -- Describe exp
  scene:section('exp of other things', { source = 146 })
  local to_right_group = m.VGroup(real_lhs, real_rhs, mat_rhs, pii_rhs)
  to_right_group:generate_target()
  to_right_group.target:to_edge(m.RIGHT, m.SMALL_BUFF)
  to_right_group.target[3]:to_edge(m.RIGHT, m.SMALL_BUFF)
  scene:play(m.MoveToTarget(to_right_group), m.FadeOut(why), m.FadeOut(reassurance),
    randy:animate():change('pondering', mat_rhs), morty:animate():change('tease'))
  local pii_lhs = m.Tex('\\text{exp}', '\\left(\\pi i \\right)', '=')
  pii_lhs[2]:set_color(m.BLUE)
  pii_lhs:next_to(to_right_group.target[4], m.LEFT)
  local mat_lhs = m.Tex('\\text{exp}', '\\left(' .. mat_tex .. '\\right)', '=')
  mat_lhs[2]:set_color(m.TEAL)
  mat_lhs:match_height(to_right_group.target[3])
  mat_lhs:next_to(to_right_group.target[3], m.LEFT)
  scene:play(m.FadeIn(pii_lhs), randy:animate():change('tease', pii_lhs))
  scene:play(m.FadeIn(mat_lhs))
  scene:play(m.Blink(randy))
  scene:play(m.LaggedStart(m.FlashAround(pii_lhs[1]), m.FlashAround(mat_lhs[1]), { lag_ratio = 0.3, run_time = 2 }),
    randy:animate():change('raise_left_hand', pii_lhs))
  scene:wait()

  -- Transition to e^x notation
  scene:section('Abbreviated as e to the X', { source = 160 })
  local crosses = m.VGroup(m.Cross(pii_lhs[1], { stroke_width = 3 }):scale(1.3),
    m.Cross(mat_lhs[1], { stroke_width = 3 }):scale(1.3))
  local new_defs = {}
  for k, lhs_k in ipairs({ pii_lhs, mat_lhs }) do
    -- The exponent is the part inside exp's parentheses (pii_lhs_pi_part,
    -- mat_lhs_mat_part in the source): no parentheses on e's power.
    local power = m.Tex(k == 1 and '\\pi i' or mat_tex, { color = k == 1 and m.BLUE or m.TEAL })
    power:set_height(lhs_k[2]:get_height() * (k == 1 and 0.62 or 0.9))
    local e = m.Tex('e', { font_size = 60 })
    local equal = m.Tex(':=')
    if power:get_height() > 0.7 then power:set_height(0.7) end
    power:next_to(e, m.UR, 0.05)
    local group = m.VGroup(e, power, equal)
    equal:next_to(m.VGroup(e, power), m.RIGHT, m.MED_SMALL_BUFF)
    equal:set_y(e:get_y())
    if k == 2 then equal:shift(0.1 * m.UP) end
    group:shift(lhs_k:get_right() - equal:get_right())
    new_defs[k] = group
  end
  scene:play(m.ShowCreation(crosses), randy:animate():change('hesitant', crosses))
  scene:play(m.Blink(randy))
  scene:play(real_lhs:animate():set_opacity(1))
  scene:play(m.FadeOut(crosses), m.ReplacementTransform(pii_lhs, new_defs[1]),
    m.ReplacementTransform(mat_lhs, new_defs[2]), randy:animate():change('sassy', new_defs[1]))
  scene:wait()

  -- Theorem vs. definition
  scene:section('Theorem and definition', { source = 175 })
  local real_part = m.VGroup(real_lhs, real_rhs)
  local pii_part = m.VGroup(new_defs[1], pii_rhs)
  local mat_part = m.VGroup(new_defs[2], mat_rhs)
  local def_parts = m.VGroup(pii_part, mat_part)
  real_part:generate_target()
  real_part.target:set_x(0):shift(m.DOWN)
  def_parts:generate_target()
  def_parts.target:set_x(0):to_edge(m.DOWN)
  scene:play(m.FadeOut(randy, { shift = m.DOWN }), m.FadeOut(morty, { shift = m.DOWN }), m.MoveToTarget(real_part),
    m.MoveToTarget(def_parts))
  local real_rect = m.SurroundingRectangle(real_part, { color = m.YELLOW, stroke_width = 2 })
  local theorem_label = m.Text('Theorem'):next_to(real_rect, m.UP)
  local def_rect = m.SurroundingRectangle(def_parts, { color = m.BLUE, stroke_width = 2 })
  local def_label = m.Text('Definition'):next_to(def_rect, m.UP)
  scene:play(m.ShowCreation(real_rect), m.FadeIn(theorem_label, { shift = m.UP * 0.5 }))
  scene:wait()
  scene:play(m.ShowCreation(def_rect), m.FadeIn(def_label, { shift = m.UP * 0.5 }))
  -- A still of this frame fills parts/04's screen, as in the video.
  scene.theorem_still = m.VGroup(theorem_label, real_rect, real_part, def_label, def_rect, def_parts):copy()
  scene:wait()

  -- Abuse?  Or the beauty of discovery...
  scene:section('Discovery and invention', { source = 181 })
  local randy2 = m.Randolph({ height = 1.5 })
  randy2:next_to(def_rect, m.UP, m.SMALL_BUFF, m.LEFT)
  randy2:change('angry', mat_rhs)
  scene:play(m.FadeIn(randy2))
  scene:play(m.Blink(randy2))
  local discovery_label = m.Text('Discovery'):move_to(theorem_label, m.DOWN)
  local invention_label = m.Text('Invention'):move_to(def_label, m.DOWN)
  scene:play(m.FadeOut(theorem_label, { shift = m.UP }), m.FadeIn(discovery_label, { shift = m.UP }),
    randy2:animate():change('hesitant', theorem_label))
  scene:play(m.FadeOut(def_label, { shift = m.UP }), m.FadeIn(invention_label, { shift = m.UP }))
  scene:wait(2)

  -- Isolate matrix right hand side
  scene:section('Powers of a matrix', { source = 190 })
  local to_fade = m.VGroup(randy2, discovery_label, invention_label, real_rect, def_rect, real_part, pii_part, new_defs[2])
  mat_rhs:generate_target()
  mat_rhs.target:set_width(m.FRAME_WIDTH - 1):center():to_edge(m.UP)
  randy:change('pondering', mat_rhs.target)
  morty:change('pondering', mat_rhs.target)
  scene:play(m.MoveToTarget(mat_rhs), m.LaggedStartMap(m.FadeOut, to_fade),
    m.FadeIn(m.VGroup(randy, morty), { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))

  -- Matrix powers
  local A = { { 3, 1, 4 }, { 1, 5, 9 }, { 2, 6, 5 } }
  local A2 = matmul(A, A)
  local mat = mat_rhs[8]
  local mat_brace = m.Brace(m.VGroup(mat, mat_rhs[9]), m.DOWN, { buff = m.SMALL_BUFF })
  local m1 = m.IntegerMatrix(A)
  local m2 = m.IntegerMatrix(A)
  local result = m.IntegerMatrix(A2, { h_buff = 1.3, v_buff = 0.7 })
  local square_eq = m.VGroup(m1, m2, m.Tex('='), result)
  square_eq:set_height(1.5)
  square_eq:arrange(m.RIGHT, m.SMALL_BUFF)
  square_eq:next_to(mat_brace, m.DOWN)
  for _, e in ipairs(result:get_entries().submobjects) do e:set_opacity(0) end
  local entries = {}
  for i, e in ipairs(result:get_entries().submobjects) do
    entries[i] = e:copy():set_opacity(1)
  end
  scene:play(m.GrowFromCenter(mat_brace))
  scene:play(m.LaggedStart(m.TransformFromCopy(mat, m1, { path_arc = 45 * m.DEGREES }), m.TransformFromCopy(mat, m2),
    m.Write(square_eq[3]), m.Write(result:get_brackets())), randy:animate():change('pondering', square_eq))
  show_mat_mult(scene, 3, m1:get_entries().submobjects, m2:get_entries().submobjects, entries)

  -- Show matrix cubed
  scene:section('Cubing the matrix', { source = 208 })
  local A3 = matmul(A, A2)
  local mat_cubed = m.IntegerMatrix(A3, { h_buff = 1.8, v_buff = 0.7, element_alignment_corner = m.ORIGIN })
  local cube_top = m.VGroup(m.IntegerMatrix(A), m.IntegerMatrix(A), m.IntegerMatrix(A)):arrange(m.RIGHT, m.SMALL_BUFF)
  local cube_mid = m.VGroup(m.IntegerMatrix(A), m.IntegerMatrix(A2, { h_buff = 1.3, v_buff = 0.7 })):arrange(m.RIGHT, m.SMALL_BUFF)
  local cube_eq = m.VGroup(cube_top, m.Tex('='):rotate(90 * m.DEGREES), cube_mid, m.Tex('='):rotate(90 * m.DEGREES), mat_cubed)
  for _, mob in ipairs({ cube_top, cube_mid, mat_cubed }) do mob:set_height(1.0) end
  cube_eq:arrange(m.DOWN)
  local brace_target = m.Brace(m.VGroup(mat_rhs[12], mat_rhs[13]), m.DOWN, { buff = m.SMALL_BUFF })
  cube_eq:next_to(brace_target, m.DOWN)
  local entry_group = m.VGroup(unpack(entries))
  scene:play(m.Transform(mat_brace, brace_target), m.ReplacementTransform(m1, cube_top[2]),
    m.ReplacementTransform(m2, cube_top[3]), m.ReplacementTransform(square_eq[3], cube_eq[2]),
    m.ReplacementTransform(m.VGroup(result, entry_group), cube_mid[2]), randy:animate():change('happy', cube_eq))
  for _, e in ipairs(mat_cubed:get_entries().submobjects) do e:set_opacity(0) end
  local cubed_entries = {}
  for i, e in ipairs(mat_cubed:get_entries().submobjects) do cubed_entries[i] = e:copy():set_opacity(1) end
  scene:play(m.LaggedStart(m.FadeIn(cube_top[1]), m.FadeIn(cube_mid[1]), m.FadeIn(cube_eq[4]),
    m.FadeIn(mat_cubed:get_brackets())), randy:animate():change('tease', cube_eq))
  show_mat_mult(scene, 3, cube_mid[1]:get_entries().submobjects, cube_mid[2]:get_entries().submobjects, cubed_entries, 0.1, 0.1)
  scene:play(m.Blink(morty))

  -- Scaling
  scene:section('Scaling a matrix', { source = 233 })
  local example_matrix = m.Matrix({ { 'a', 'b', 'c' }, { 'd', 'e', 'f' }, { 'g', 'h', 'i' } })
  local example_scaled_matrix = m.Matrix({ { 'a / n!', 'b / n!', 'c / n!' }, { 'd / n!', 'e / n!', 'f / n!' },
    { 'g / n!', 'h / n!', 'i / n!' } }, { h_buff = 1.8 })
  local factor = m.Tex('1 \\over n!')
  factor:scale(1.5)
  factor:next_to(example_matrix, m.LEFT, m.MED_SMALL_BUFF)
  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(mat_brace, cube_top, cube_eq[2], cube_mid, cube_eq[4]),
    { run_time = 1 }), m.FadeIn(factor), m.FadeOut(m.VGroup(mat_cubed, m.VGroup(unpack(cubed_entries)))),
    m.FadeIn(example_matrix))
  scene:wait()
  scene:play(m.TransformMatchingShapes(m.VGroup(factor, example_matrix), example_scaled_matrix),
    randy:animate():change('pondering', example_scaled_matrix))
  scene:wait()

  -- Adding
  scene:section('Adding matrices', { source = 243 })
  local mat1 = { { 2, 7, 1 }, { 8, 2, 8 }, { 1, 8, 2 } }
  local mat2 = { { 8, 4, 5 }, { 9, 0, 4 }, { 5, 2, 3 } }
  local sums = {}
  for i = 1, 3 do
    sums[i] = {}
    for j = 1, 3 do sums[i][j] = mat1[i][j] .. ' + ' .. mat2[i][j] end
  end
  local sum_eq = m.VGroup(m.IntegerMatrix(mat1), m.Tex('+'), m.IntegerMatrix(mat2), m.Tex('='), m.Matrix(sums, { h_buff = 1.8 }))
  sum_eq:set_height(1.5)
  sum_eq:arrange(m.RIGHT)
  sum_eq:center()
  local sum_entries = sum_eq[5]:get_entries().submobjects
  for _, e in ipairs(sum_entries) do e:set_opacity(0) end
  scene:play(m.FadeOut(example_scaled_matrix, { shift = m.UP }),
    m.FadeIn(m.VGroup(sum_eq[1], sum_eq[2], sum_eq[3], sum_eq[4]), { shift = m.UP }),
    m.FadeIn(sum_eq[5]:get_brackets(), { shift = m.UP }), morty:animate():change('raise_right_hand', sum_eq),
    randy:animate():change('thinking', sum_eq))
  local last_rects = m.VGroup()
  local shown = m.VGroup()
  for k = 1, 9 do
    local rects_k = m.VGroup(m.SurroundingRectangle(sum_eq[1]:get_entries()[k]),
      m.SurroundingRectangle(sum_eq[3]:get_entries()[k]))
    local e3 = sum_entries[k]:copy():set_opacity(1)
    shown:add(e3)
    scene:add(e3, rects_k)
    scene:play(m.FadeOut(last_rects), { run_time = 0.2 })
    scene:wait(0.1)
    last_rects = rects_k
  end
  scene:play(m.FadeOut(last_rects))

  -- Ask about infinity
  scene:section('Going to infinity?', { source = 249 })
  local content = m.TexText('But...going\\\\to $\\infty$?')
  scene:play(m.PiCreatureSays(randy, content, { target_mode = 'sassy' }), m.FadeOut(m.VGroup(sum_eq, shown), { shift = m.UP }),
    morty:animate():change('guilty', randy.eyes))
  scene:play(m.Blink(randy))
  scene:wait()
  local kept = content:copy()
  kept:next_to(randy, m.RIGHT, m.MED_SMALL_BUFF, m.UP)
  scene:play(m.FadeOut(randy.bubble), m.Transform(content, kept), randy:animate():change('pondering', mat_rhs),
    morty:animate():change('pondering', mat_rhs))
  randy.bubble = nil

  -- Replace matrix
  scene:section('The matrix with pi off the diagonal', { source = 260 })
  local pi_mat_tex = '\\left[ \\begin{array}{cc} 0 & -\\pi \\\\ \\pi & 0 \\end{array} \\right]'
  local pi_mat_rhs = series(pi_mat_tex, m.BLUE)
  pi_mat_rhs:match_width(mat_rhs)
  pi_mat_rhs:move_to(mat_rhs)
  local pi_mat = pi_mat_rhs[1]:copy()
  pi_mat:scale(1.5)
  pi_mat:next_to(morty, m.UL)
  scene:play(morty:animate():change('raise_right_hand'), m.FadeIn(pi_mat, { shift = m.UP }))
  scene:play(m.Blink(morty))
  -- The landed copy stays on screen: it leaves with pi_mat_rhs below.
  local pi_mat_landed = pi_mat_rhs[1]:copy()
  scene:play(m.FadeOut(mat_rhs), m.FadeIn(pi_mat_rhs), m.ReplacementTransform(pi_mat, pi_mat_landed),
    morty:animate():change('tease'))
  scene:remove(pi_mat)
  scene:wait()

  -- Show various partial sum values
  scene:section('Partial sums', { source = 267 })
  local P = { { 0, -math.pi }, { math.pi, 0 } }
  local curr_matrix = { { 1, 0 }, { 0, 1 } }
  local curr_sum = { { 1, 0 }, { 0, 1 } }
  local curr_sum_mob = m.IntegerMatrix(curr_matrix)
  curr_sum_mob:set_height(1.5)
  local first_terms = { { 1, 2 }, { 3, 4, 5 }, { 6, 7, 8, 9 }, { 10, 11, 12, 13 }, { 14, 15, 16, 17 } }
  local function upto(k)
    local g = m.VGroup()
    for i = 1, first_terms[k][#first_terms[k]] do g:add(pi_mat_rhs[i]) end
    return g
  end
  local brace2 = m.Brace(m.VGroup(pi_mat_rhs[1], pi_mat_rhs[2]), m.DOWN)
  curr_sum_mob:next_to(brace2, m.DOWN)
  curr_sum_mob:shift_onto_screen()
  scene:play(m.GrowFromCenter(brace2), m.FadeTransform(pi_mat_rhs[1]:copy(), curr_sum_mob),
    randy:animate():change('erm', curr_sum_mob))
  scene:wait()
  local last_n_label = nil
  for n = 1, 17 do
    local step_anims = {}
    local target_brace = brace2
    if n < 5 then
      target_brace = m.Brace(upto(n + 1), m.DOWN)
      step_anims[#step_anims + 1] = m.Transform(brace2, target_brace)
    else
      local n_label = m.Tex('n = ' .. n, { font_size = 24 })
      n_label:next_to(brace2:get_corner(m.DR), m.DL, m.SMALL_BUFF)
      step_anims[#step_anims + 1] = m.FadeIn(n_label)
      if last_n_label then step_anims[#step_anims + 1] = m.FadeOut(last_n_label) end
      last_n_label = n_label
    end
    curr_matrix = matmul(curr_matrix, P)
    for i = 1, 2 do for j = 1, 2 do curr_matrix[i][j] = curr_matrix[i][j] / n end end
    for i = 1, 2 do for j = 1, 2 do curr_sum[i][j] = curr_sum[i][j] + curr_matrix[i][j] end end
    local nd = math.min(n + 1, 4)
    local new_sum_mob = m.DecimalMatrix({ { curr_sum[1][1], curr_sum[1][2] }, { curr_sum[2][1], curr_sum[2][2] } }, {
      element_alignment_corner = m.RIGHT, element_to_mobject_config = { num_decimal_places = nd, font_size = 36 },
      h_buff = n < 2 and 1.3 or 0.45 * (nd + 3) })
    new_sum_mob:match_height(curr_sum_mob)
    new_sum_mob:next_to(target_brace, m.DOWN)
    step_anims[#step_anims + 1] = m.FadeOut(curr_sum_mob)
    step_anims[#step_anims + 1] = m.FadeIn(new_sum_mob)
    step_anims[#step_anims + 1] = randy:animate():look_at(new_sum_mob)
    step_anims[#step_anims + 1] = { run_time = n < 5 and 1 or 1 / 60 }
    scene:play(unpack(step_anims))
    scene:wait()
    curr_sum_mob = new_sum_mob
  end
  scene:play(m.FadeOut(last_n_label), randy:animate():change('confused', curr_sum_mob))

  -- Ask why
  scene:section('Why negative identity?', { source = 303 })
  local why2 = m.Text('Why?')
  why2:move_to(content, m.UL)
  local epii = m.Tex('e^{\\pi i} = -1')
  epii:next_to(morty, m.UL)
  local later_text = m.Text('...but that comes later', { font_size = 24, color = m.GREY_A })
  later_text:next_to(epii, m.DOWN, m.MED_SMALL_BUFF, m.RIGHT)
  scene:play(randy:animate():change('maybe'), m.FadeIn(why2, { shift = m.UP }), m.FadeOut(content, { shift = m.UP }))
  scene:wait()
  scene:play(morty:animate():change('raise_right_hand'), m.FadeIn(epii, { shift = m.UP }))
  scene:play(m.Blink(morty))
  scene:play(m.Write(later_text, { run_time = 1 }), randy:animate():change('hesitant', morty.eyes))

  -- Show partial sums
  scene:section('Every matrix settles down', { source = 313 })
  local new_mat_rhs = series(mat_tex, m.TEAL)
  new_mat_rhs:replace(pi_mat_rhs)
  local brace3 = m.Brace(new_mat_rhs, m.DOWN)
  scene:play(m.FadeOut(pi_mat_rhs), m.FadeOut(pi_mat_landed), m.FadeIn(new_mat_rhs), m.FadeOut(curr_sum_mob, { shift = m.DOWN }),
    m.Transform(brace2, brace3), m.LaggedStartMap(m.FadeOut, m.VGroup(why2, epii, later_text), { shift = m.DOWN }),
    randy:animate():change('pondering', new_mat_rhs), morty:animate():change('pondering', new_mat_rhs))
  local cur = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  local psum = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  local function psm_of(s)
    local width = #m.format_number(s[1][1], 2)
    local psm = m.DecimalMatrix(s, { element_to_mobject_config = { num_decimal_places = 2 },
      element_alignment_corner = m.ORIGIN, h_buff = 0.3 * width + 0.6, v_buff = 1.0 })
    psm:set_height(math.min(psm:get_height(), 2.6))
    psm:next_to(brace2, m.DOWN, m.MED_LARGE_BUFF)
    return psm
  end
  local shown_psm = psm_of(psum)
  scene:add(shown_psm)
  scene:wait(0.5)
  local n_label = nil
  for n = 1, 49 do
    cur = matmul(cur, A)
    for i = 1, 3 do for j = 1, 3 do cur[i][j] = cur[i][j] / n end end
    for i = 1, 3 do for j = 1, 3 do psum[i][j] = psum[i][j] + cur[i][j] end end
    local psm = psm_of(psum)
    scene:remove(shown_psm)
    scene:add(psm)
    shown_psm = psm
    if n >= 6 then
      if n_label then scene:remove(n_label) end
      n_label = m.Tex('n = ' .. n, { color = m.GREY_B })
      n_label:next_to(brace2:get_corner(m.DR), m.DL, m.SMALL_BUFF)
      scene:add(n_label)
      scene:wait(0.1)
    else
      scene:wait(0.5)
    end
  end
  scene:play(randy:animate():change('erm'), morty:animate():change('tease'))
  scene:play(m.Blink(morty))
  scene:play(m.Blink(randy))
  scene:wait()
end
