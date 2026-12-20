-- PartialFractionDecomposition (derivatives.py): the four roots of X(s)'s
-- denominator, X(s) split into four fractions c_n / (s - r_n) (with a box
-- on how to find the c_n), each fraction inverted into c_n e^{r_n t}, and
-- the forcing pair's terms combined, for small mu, into a cosine whose
-- amplitude depends on k/m - omega^2.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- Boxes for a fraction's numerator (c) and denominator's r_n, by its ink.
local function top_rect(part, color)
  local c, w, h = C.ink_box(part)
  return m.Rectangle({ width = w * 0.5 + 0.1, height = h * 0.45 + 0.1, color = color or m.BLUE, stroke_width = 2 })
    :move_to({ c[1], c[2] + h * 0.27, 0 })
end
local function bottom_right_rect(part, color)
  local c, w, h = C.ink_box(part)
  return m.Rectangle({ width = w * 0.4 + 0.1, height = h * 0.45 + 0.1, color = color or m.YELLOW, stroke_width = 2 })
    :move_to({ c[1] + w * 0.28, c[2] - h * 0.27, 0 })
end
-- In c_n e^{r_n t}: the c is the left third, the r_n up and to the right.
local function left_rect(part, color)
  local c, w, h = C.ink_box(part)
  return m.Rectangle({ width = w * 0.3 + 0.05, height = h * 0.8, color = color or m.YELLOW, stroke_width = 2 })
    :move_to({ c[1] - w * 0.35, c[2] - h * 0.05, 0 })
end
local function exponent_rect(part, color)
  local c, w, h = C.ink_box(part)
  return m.Rectangle({ width = w * 0.35, height = h * 0.5, color = color or m.YELLOW, stroke_width = 2 })
    :move_to({ c[1] + w * 0.2, c[2] + h * 0.2, 0 })
end

return function(scene)
  C.start(scene, 'Partial fractions', 931)
  -- manim's 42; MathJax's glyphs run ~5% wider, and X(s) = c_1/(s - r_1) + ...
  -- passed the right edge.
  local kw = { font_size = 40 }
  local denom = '\\left(@s^2 + @w^2 \\right)\\big(m@s^2 + \\mu@s + k\\big)'
  local final_answer = C.dtex('X(@s) = {F_0 @s \\over ' .. denom .. '}', kw)
  final_answer:to_corner(m.UL)
  final_answer:save_state()
  final_answer:center():scale(1.5)
  scene:add(final_answer)

  -- Show the roots
  local denom_rect = m.Rectangle({ width = final_answer:get_width() * 0.62, height = final_answer:get_height() * 0.5,
    color = m.TEAL, stroke_width = 3 }):move_to(final_answer:get_center() + m.RIGHT * final_answer:get_width() * 0.17
    + m.DOWN * final_answer:get_height() * 0.25)
  local saved = final_answer.saved_state or final_answer:copy()
  local title = m.Text('Roots of denominator', { font_size = 36 })
  local roots = m.VGroup(
    C.tex('r_1 = +@w i', kw), C.tex('r_2 = -@w i', kw),
    C.tex('r_3 = \\left(-\\mu + \\sqrt{\\mu^2 - 4mk} \\right) / 2m', kw),
    C.tex('r_4 = \\left(-\\mu - \\sqrt{\\mu^2 - 4mk} \\right) / 2m', kw))
  roots:arrange(m.DOWN, 0.5, { aligned_edge = m.LEFT })
  scene:play(m.Create(denom_rect))
  scene:play(m.Restore(final_answer), m.FadeOut(denom_rect))
  title:next_to(final_answer, m.DOWN, 1.25):align_to(final_answer, m.LEFT)
  local underline = m.Line(title:get_corner(m.DL), title:get_corner(m.DR), { stroke_width = 2 }):shift(m.DOWN * 0.1)
  roots:next_to(title, m.DOWN, 0.75):align_to(title, m.LEFT)
  local root_anims = { lag_ratio = 0.15 }
  for i = 1, 4 do root_anims[i] = m.FadeTransform(final_answer:copy(), roots[i]) end
  scene:play(m.FadeIn(title), m.Create(underline), m.LaggedStart(unpack(root_anims)))
  scene:wait()

  -- Break apart fraction
  scene:section('Four simple fractions', { source = 939 })
  local rhs_parts = { ' = ' }
  for n = 1, 4 do
    if n > 1 then rhs_parts[#rhs_parts + 1] = ' + ' end
    rhs_parts[#rhs_parts + 1] = string.format('{c_%d \\over @s - r_%d}', n, n)
  end
  rhs_parts[#rhs_parts + 1] = kw
  local rhs = C.dtex(unpack(rhs_parts))
  rhs:next_to(final_answer, m.RIGHT)
  local fracs = { rhs[2], rhs[4], rhs[6], rhs[8] }
  local copies = { lag_ratio = 0.2 }
  for n = 1, 4 do copies[n] = m.FadeTransform(roots[n]:copy(), fracs[n]) end
  scene:play(m.LaggedStart(unpack(copies)), m.FadeIn(m.VGroup(rhs[1], rhs[3], rhs[5], rhs[7])))
  scene:wait()

  -- Highlight c terms
  scene:section('Solving for the constants', { source = 946 })
  local c_rects, q_marks = m.VGroup(), m.VGroup()
  for n = 1, 4 do
    local r = top_rect(fracs[n])
    c_rects:add(r)
    q_marks:add(m.Tex('???', { font_size = 36 }):next_to(r, m.UP, 0.1))
  end
  scene:play(m.LaggedStartMap(m.Create, c_rects, { lag_ratio = 0.2 }), m.LaggedStartMap(m.FadeIn, q_marks, { lag_ratio = 0.2 }))
  scene:wait()

  -- Write up the partial fraction decomposition idea
  scene:section('Partial fraction decomposition', { source = 950 })
  local pfd_group = m.VGroup(
    m.Text("It's easiest to rewrite our fraction as", { font_size = 42 }),
    C.dtex('{F_0 @s / m \\over (@s - r_1)(@s - r_2)(@s - r_3)(@s - r_4)}', kw),
    m.TexText('To calculate each term $c_i$, remove the $(s - r_i)$ term', kw),
    m.TexText('from our fraction and plug in $s = r_i$. For example,', kw),
    C.dtex('c_1 = {F_0 r_1 / m \\over (r_1 - r_2)(r_1 - r_3)(r_1 - r_4)}', kw),
    m.TexText('Why? This essentially amounts to multiplying both sides', kw),
    m.TexText('of our equation by $(s - r_1)$ and taking the limit as $s \\to r_1$', kw))
  pfd_group:arrange(m.DOWN, 0.35)
  for _, i in ipairs({ 1, 3, 4, 6, 7 }) do pfd_group[i]:align_to(pfd_group, m.LEFT) end
  local pfd_box = C.rect(pfd_group, { buff = 0.5, color = m.WHITE, stroke_width = 2, fill_color = m.GREY_E, fill_opacity = 1 })
  pfd_group:add_to_back(pfd_box)
  pfd_group:set_width(7.0)
  pfd_group:to_corner(m.DR)
  local pfd_title = m.Text('Partial Fraction Decomposition'):next_to(pfd_box, m.UP)
  pfd_group:add_to_back(pfd_title)
  scene:play(m.FadeIn(pfd_group, { lag_ratio = 5e-3, run_time = 2 }))
  scene:wait(5)
  scene:play(m.FadeOut(pfd_group), m.FadeOut(c_rects), m.FadeOut(q_marks))

  -- Show inverse laplace process
  scene:section('Inverting each fraction', { source = 961 })
  local exp_parts = {}
  for n = 1, 4 do
    if n > 1 then exp_parts[#exp_parts + 1] = ' + ' end
    exp_parts[#exp_parts + 1] = string.format('c_%d e^{r_%d @t}', n, n)
  end
  exp_parts[#exp_parts + 1] = { font_size = 46 }
  local exp_sum = C.tex(unpack(exp_parts))
  local rhs_tail = m.VGroup()
  for i = 2, 8 do rhs_tail:add(rhs[i]) end
  exp_sum:next_to(m.VGroup(rhs[2], rhs[8]), m.DOWN, 1.5)
  local exps = { exp_sum[1], exp_sum[3], exp_sum[5], exp_sum[7] }
  local inv_arrows = m.VGroup()
  local frac_rects = m.VGroup()
  for n = 1, 4 do
    local fr = C.rect(fracs[n], { color = m.YELLOW, stroke_width = 2 })
    frac_rects:add(fr)
    inv_arrows:add(C.lt_arrow(fr, C.rect(exps[n], { buff = 0.05, stroke_width = 0 }), { label_tex = '\\mathcal{L}^{-1}' }))
  end
  scene:play(m.LaggedStartMap(m.Create, frac_rects, { lag_ratio = 0.2 }))
  local grows, morphs = { lag_ratio = 0.2 }, { lag_ratio = 0.1, run_time = 2 }
  for n = 1, 4 do
    grows[n] = C.grow_lt_arrow(inv_arrows[n])
    morphs[n] = m.TransformMatchingShapes(fracs[n]:copy(), exps[n])
  end
  scene:play(m.LaggedStart(unpack(grows)), m.LaggedStart(unpack(morphs)),
    m.FadeIn(m.VGroup(exp_sum[2], exp_sum[4], exp_sum[6])))
  scene:wait()

  -- Highlight rs then cs
  scene:section('Poles become exponents', { source = 976 })
  local upper_r, lower_r, upper_c, lower_c = m.VGroup(), m.VGroup(), m.VGroup(), m.VGroup()
  for n = 1, 4 do
    upper_r:add(bottom_right_rect(fracs[n])); lower_r:add(exponent_rect(exps[n]))
    upper_c:add(top_rect(fracs[n], m.YELLOW)); lower_c:add(left_rect(exps[n]))
  end
  scene:play(m.ReplacementTransform(frac_rects, upper_r))
  scene:wait()
  scene:play(m.TransformFromCopy(upper_r, lower_r))
  scene:wait()
  scene:section('Constants stay constants', { source = 984 })
  scene:play(m.ReplacementTransform(upper_r, upper_c), m.ReplacementTransform(lower_r, lower_c))
  scene:wait()
  scene:play(m.FadeOut(upper_c), m.FadeOut(lower_c))

  -- Highlight cosine part
  scene:section('The forcing pair', { source = 991 })
  local cos_part_rect = C.rect({ exp_sum[1], exp_sum[2], exp_sum[3] }, { buff = 0.1, color = m.BLUE, stroke_width = 2 })
  local const_tex = '{F_0 \\over 2m(k/m - @w^2)}'
  local cos_exprs = {
    C.tex('c_1 e^{+@w i t} + c_2 e^{-@w i t}'),
    C.dtex(const_tex, ' \\left(e^{+@w i t} + e^{-@w i t} \\right)'),
    C.dtex(const_tex, ' 2\\cos(@w t)'),
    C.dtex('{F_0 \\over m(', 'k/m - @w^2', ')}', '\\cos(@w t)'),
  }
  for _, e in ipairs(cos_exprs) do e:next_to(cos_part_rect, m.DOWN, 0.7):align_to(cos_part_rect, m.LEFT) end
  local const_values = m.VGroup(
    C.dtex('{F_0 \\over 2m(k/m - @w^2)', ' + 2\\mu @w i}', { font_size = 24 }),
    C.dtex('{F_0 \\over 2m(k/m - @w^2)', ' - 2\\mu @w i}', { font_size = 24 }))
  const_values:arrange(m.RIGHT, 0.7):next_to(cos_exprs[1], m.DOWN, 0.7):align_to(cos_exprs[1], m.LEFT)
  local mu_assumption = m.Tex('\\text{Assume } \\mu \\approx 0', { font_size = 36 }):next_to(const_values, m.DOWN)
  local dim = m.VGroup(exp_sum[4], exp_sum[5], exp_sum[6], exp_sum[7], inv_arrows, roots[3], roots[4], title, underline)
  scene:play(m.Create(cos_part_rect), dim:animate():set_opacity(0.25))
  scene:wait()
  scene:section('Two imaginary exponentials', { source = 1002 })
  scene:play(m.FadeIn(cos_exprs[1], { shift = m.DOWN }))
  scene:wait()
  local value_rects = m.VGroup(C.rect(const_values[1], { buff = 0.05, color = m.RED, stroke_width = 1 }),
    C.rect(const_values[2], { buff = 0.05, color = m.RED, stroke_width = 1 }))
  scene:play(m.LaggedStartMap(m.Create, value_rects, { lag_ratio = 0.35 }),
    m.LaggedStart(m.FadeTransform(cos_exprs[1]:copy(), const_values[1]),
      m.FadeTransform(cos_exprs[1]:copy(), const_values[2]), { lag_ratio = 0.35 }))
  scene:wait()
  scene:section('If mu is small', { source = 1009 })
  scene:play(m.Write(mu_assumption))
  scene:play(const_values[1][2]:animate():set_opacity(0.25), const_values[2][2]:animate():set_opacity(0.25))
  scene:wait(4)
  local mu_target = mu_assumption:copy():next_to(cos_exprs[2], m.DOWN, 0.4)
  scene:play(m.FadeOut(m.VGroup(const_values, value_rects)), m.ReplacementTransform(cos_exprs[1], cos_exprs[2]),
    m.Transform(mu_assumption, mu_target))
  scene:wait()
  local rect = C.rect(cos_exprs[2][1], { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(rect))
  scene:wait()
  scene:section('A cosine', { source = 1019 })
  scene:play(m.Transform(rect, C.rect(cos_exprs[2][2], { color = m.YELLOW, stroke_width = 2 })))
  scene:wait()
  scene:play(m.TransformMatchingShapes(cos_exprs[2], cos_exprs[3]),
    m.Transform(rect, C.rect(cos_exprs[3][2], { color = m.YELLOW, stroke_width = 2 })), { run_time = 1 })
  scene:wait(3)
  scene:section('Its amplitude', { source = 1030 })
  scene:play(m.TransformMatchingShapes(cos_exprs[3], cos_exprs[4]),
    m.Transform(rect, C.rect({ cos_exprs[4][1], cos_exprs[4][2], cos_exprs[4][3] }, { color = m.YELLOW, stroke_width = 2 })),
    { run_time = 1 })
  scene:wait(5)
  scene:section('Close to resonance', { source = 1040 })
  scene:play(m.Transform(rect, C.rect(cos_exprs[4][2], { color = m.YELLOW, stroke_width = 2 })))
  scene:wait()
end
