-- WalkThroughEquationSolution (derivatives.py): the driven oscillator's
-- equation transformed term by term (the second derivative's rule worked
-- out twice over), X(s) factored out, initial conditions set to zero, the
-- polynomial as the equation's mirror image, the cosine's transform, the
-- division that gives X(s), and the question where its denominator is zero.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function box(parts) return C.rect(parts, { buff = 0.05, stroke_width = 0 }) end

return function(scene)
  C.start(scene, 'Transforming the equation', 499)
  local XC = C.X_COLORS
  -- Add ode
  local ode = C.tex('m', ' @a', ' +', ' \\mu', ' @v', ' +', ' k', ' @x', ' =', ' F_0 \\cos(@w t)')
  ode:to_edge(m.UP)
  local xt, dxt, ddxt = ode[8], ode[5], ode[2]
  scene:add(ode)

  -- Transform of the full equation
  local L = C.tex('m', '\\Big(', '@s^2 X(@s)', ' - @s @p - @q', '\\Big)', ' +', ' \\mu', '\\Big(', '@s X(@s)',
    ' - @p', '\\Big)', ' +', ' k', ' X(@s)', { font_size = 40 })
  L:move_to({ 0, 1.3, 0 })
  local x_lt, dx_lt, ddx_lt = { L[14] }, { L[9], L[10] }, { L[3], L[4] }
  local F = C.tex('X(@s)', '\\big(', 'm', '@s^2', ' +', ' \\mu', '@s', ' +', ' k', '\\big)', ' - m @q - (m@s + \\mu)@p',
    { font_size = 40 })
  F:next_to(L, m.DOWN, 1.5)

  local xt_rect = C.rect(xt, { buff = 0.05, color = XC[1], stroke_width = 2 })
  local dxt_rect = C.rect(dxt, { buff = 0.05, color = XC[2], stroke_width = 2 })
  local ddxt_rect = C.rect(ddxt, { buff = 0.05, color = XC[3], stroke_width = 2 })
  local xt_arrow = C.lt_arrow(xt_rect, box(x_lt))
  local dxt_arrow = C.lt_arrow(dxt_rect, box(dx_lt))
  local ddx_arrow = C.lt_arrow(ddxt_rect, box(ddx_lt))

  scene:play(m.Create(xt_rect))
  scene:play(C.grow_lt_arrow(xt_arrow), m.FadeTransform(xt:copy(), L[14]))
  scene:wait()
  scene:section('The first derivative', { source = 504 })
  scene:play(m.Create(dxt_rect))
  scene:play(C.grow_lt_arrow(dxt_arrow), m.FadeTransform(dxt:copy(), m.VGroup(L[9], L[10])))
  scene:wait()

  -- Ask about L{x''(t)}
  scene:section('The second derivative', { source = 523 })
  local ddx_lt_rect = C.rect(ddx_lt, { buff = 0.1, color = m.RED, stroke_width = 1 })
  scene:play(m.Create(ddxt_rect))
  scene:play(m.LaggedStart(C.grow_lt_arrow(ddx_arrow), m.TransformFromCopy(ddxt_rect, ddx_lt_rect)))

  -- TryItAsAnExercise (derivative_supplements.py), cut in.
  scene:section('Try it as an exercise', { source = 526 })
  C.save('walk', scene)
  scene:clear()
  local morty = m.Mortimer()
  scene:add(morty)
  scene:play(m.PiCreatureSays(morty, m.Text('Try it as\nan exercise'), { target_mode = 'tease' }))
  scene:play(m.Blink(morty))
  scene:wait(3)
  C.restore('walk', scene)
  scene:section('Applying the rule once', { source = 530 })

  -- Show second derivative rule
  local lhs = C.tex('\\mathcal{L}\\Big\\{@a\\Big\\}')
  lhs:to_edge(m.DOWN, 1.5):to_edge(m.LEFT, 2.0)
  local r0 = C.tex('= @s \\mathcal{L}\\Big\\{@v\\Big\\} - ', "x'(0)")
  local r1 = C.tex('= @s \\mathcal{L}\\Big\\{@v\\Big\\} - ', '@q')
  local r2 = C.tex('= @s \\Big(@sX(@s) - @p \\Big) - @q')
  local r3 = C.tex('=', ' @s^2 X(@s) - @s @p - @q')
  r0:next_to(lhs, m.RIGHT); r1:next_to(lhs, m.RIGHT)
  r2:next_to(r1, m.RIGHT); r3:next_to(r1, m.RIGHT)
  scene:play(m.FadeTransform(ddx_arrow[2]:copy(), lhs), m.TransformFromCopy(ddxt, lhs))
  scene:wait()
  scene:play(m.TransformMatchingShapes(lhs:copy(), r0, { path_arc = 30 * m.DEGREES }), { run_time = 1 })
  scene:wait()
  local v0_rect = C.rect(r0[2], { color = XC[2], stroke_width = 2 })
  scene:play(m.Create(v0_rect))
  scene:play(m.ReplacementTransform(r0, r1), m.Transform(v0_rect, C.rect(r1[2], { color = XC[2], stroke_width = 2 })),
    { run_time = 1 })
  scene:play(m.FadeOut(v0_rect))
  scene:wait()
  scene:section('Applying the rule twice', { source = 552 })
  scene:play(m.TransformMatchingShapes(r1:copy(), r2, { path_arc = 30 * m.DEGREES }), { run_time = 1.5 })
  scene:wait()
  scene:play(m.TransformMatchingShapes(r2, r3, { path_arc = 30 * m.DEGREES }), { run_time = 1.5 })
  scene:wait()
  scene:play(m.FadeOut(lhs), m.FadeOut(r1), m.FadeOut(r3[1]), m.FadeTransform(r3[2], m.VGroup(L[3], L[4])),
    { run_time = 2 })
  scene:play(m.FadeOut(ddx_lt_rect))
  scene:wait()

  -- Bring along constants
  scene:section('Bringing the constants along', { source = 560 })
  local lhs_parts = {}
  for i = 1, 8 do lhs_parts[i] = ode[i] end
  local ode_lhs_rect = C.rect(lhs_parts, { color = m.BLUE, stroke_width = 2 })
  local L_rect = C.rect(L, { color = m.YELLOW, stroke_width = 2 })
  local lhs_arrow = C.lt_arrow(ode_lhs_rect, L_rect:copy():shift(m.RIGHT * 0.5))
  scene:play(
    m.LaggedStart(m.TransformFromCopy(ode[1], L[1]), m.TransformFromCopy(ode[4], L[7]),
      m.TransformFromCopy(ode[7], L[13]), { lag_ratio = 0.5 }),
    m.FadeIn(m.VGroup(L[2], L[5], L[8], L[11], L[6], L[12])))
  scene:wait()
  scene:play(m.LaggedStart(
    m.FadeOut(xt_arrow), m.FadeOut(ddx_arrow), m.FadeOut(xt_rect), m.FadeOut(ddxt_rect),
    m.ReplacementTransform(dxt_rect, ode_lhs_rect), m.ReplacementTransform(dxt_arrow, lhs_arrow),
    m.FadeIn(L_rect)))
  scene:wait()

  -- Factor out X(s)
  scene:section('Factoring out X(s)', { source = 572 })
  local Xs_parts = { { L[1], L[3] }, { L[7], L[9] }, { L[13], L[14] } }
  local Xs_rects = m.VGroup()
  for _, parts in ipairs(Xs_parts) do Xs_rects:add(C.rect(parts, { buff = 0.1, stroke_width = 2 })) end
  local others = m.VGroup(L[2], L[4], L[5], L[6], L[8], L[10], L[11], L[12])
  scene:play(m.FadeOut(L_rect), m.FadeIn(Xs_rects), others:animate():set_opacity(0.35))
  scene:wait()
  scene:play(m.LaggedStart(
    m.TransformFromCopy(L[14], F[1]), m.TransformFromCopy(L[1], F[3]), m.TransformFromCopy(L[3], F[4]),
    m.TransformFromCopy(L[7], F[6]), m.TransformFromCopy(L[9], F[7]), m.TransformFromCopy(L[13], F[9]),
    m.Write(m.VGroup(F[2], F[5], F[8], F[10])),
    { lag_ratio = 0.1, run_time = 3 }))
  scene:wait()

  -- Show initial conditions
  scene:section('Initial conditions', { source = 587 })
  local ic_rects = m.VGroup(C.rect(L[4], { buff = 0.1, color = m.TEAL, stroke_width = 2 }),
    C.rect(L[10], { buff = 0.1, color = m.TEAL, stroke_width = 2 }))
  local xs_group = m.VGroup(L[1], L[3], L[7], L[9], L[13], L[14])
  scene:play(m.FadeOut(Xs_rects), m.FadeIn(ic_rects), xs_group:animate():set_opacity(0.25),
    m.VGroup(L[4], L[10], L[1], L[2], L[5], L[7], L[8], L[11]):animate():set_opacity(1))
  scene:play(m.Write(F[11]))
  scene:wait()
  local ic_rect = C.rect(F[11], { buff = 0.15, color = m.TEAL, stroke_width = 3 })
  local ic_words = m.Text('Initial conditions'):next_to(ic_rect, m.DOWN)
  local zero_ic = C.tex('\\text{Let\'s assume } @p = @q = 0'):next_to(ic_words, m.DOWN)
  scene:play(m.Create(ic_rect), m.Write(ic_words), { run_time = 1 })
  scene:wait()
  scene:section('Starting at rest', { source = 604 })
  scene:play(m.FadeIn(zero_ic, { shift = m.DOWN * 0.5 }))
  scene:wait()

  local poly_part = C.tex('X(@s)', '\\big(', 'm', '@s^2', ' +', ' \\mu', '@s', ' +', ' k', '\\big)')
  local lt_equals = m.Tex('='):move_to({ ode[9]:get_x(), L:get_y(), 0 })
  poly_part:next_to(lt_equals, m.LEFT)
  local F_poly = m.VGroup()
  for i = 1, 10 do F_poly:add(F[i]) end
  scene:play(m.FadeOut(L, { shift = m.UP }), m.FadeOut(ic_rects, { shift = m.UP }),
    m.ReplacementTransform(F_poly, poly_part))
  scene:play(m.LaggedStart(m.FadeOut(F[11]), m.FadeOut(ic_rect), m.FadeOut(ic_words), m.FadeOut(zero_ic),
    { lag_ratio = 0.25 }), { run_time = 2 })
  scene:wait()

  -- Mirror image
  scene:section('A mirror image', { source = 619 })
  local ode_rhs = ode[10]
  scene:play(ode_rhs:animate():set_opacity(0.25), m.Indicate(ode_lhs_rect))
  scene:wait()
  local pairs_ = { { 1, 3 }, { 2, 4 }, { 3, 5 }, { 4, 6 }, { 5, 7 }, { 6, 8 }, { 7, 9 } }
  local forward, back = {}, {}
  for _, pr in ipairs(pairs_) do
    forward[#forward + 1] = m.TransformFromCopy(ode[pr[1]], poly_part[pr[2]])
    back[#back + 1] = m.TransformFromCopy(poly_part[pr[2]], ode[pr[1]])
  end
  forward.lag_ratio, back.lag_ratio = 0.025, 0.025
  scene:play(m.LaggedStart(unpack(forward)))
  scene:wait()
  scene:play(m.LaggedStart(unpack(back)))
  scene:wait(8)

  -- Transform cosine
  scene:section('The cosine on the right', { source = 650 })
  local ode_lt_rhs = C.dtex('{F_0 @s \\over @s^2 + @w^2}')
  ode_lt_rhs:next_to(lt_equals, m.RIGHT)
  local rhs_arrow = C.lt_arrow(C.rect(ode_rhs, { buff = 0.05, stroke_width = 0 }), ode_lt_rhs)
  scene:play(m.Write(lt_equals), m.TransformFromCopy(lhs_arrow, rhs_arrow), ode_rhs:animate():set_opacity(1),
    m.Transform(ode_lhs_rect, C.rect(ode_rhs, { color = m.BLUE, stroke_width = 2 })))
  scene:wait()
  scene:play(m.FadeTransform(ode_rhs:copy(), ode_lt_rhs))
  scene:wait()

  -- Walk through cosine transform
  scene:section('The transform of a cosine', { source = 663 })
  local cos_parts = {
    C.tex('\\mathcal{L}\\big\\{\\cos(@w t)\\big\\}'),
    C.dtex('= \\mathcal{L}\\left\\{\\frac{1}{2}e^{i @w t} + \\frac{1}{2} e^{- i @w t} \\right\\}'),
    C.dtex('= \\frac{1}{2} \\mathcal{L}\\big\\{e^{i @w t}\\big\\} + \\frac{1}{2} \\mathcal{L}\\big\\{e^{- i @w t}\\big\\}'),
    C.dtex('= \\frac{1}{2} {1 \\over @s - @w i} + \\frac{1}{2} {1 \\over @s + @w i}'),
    C.dtex('= {@s \\over @s^2 + @w^2}'),
  }
  cos_parts[1]:to_edge(m.DOWN, 1.5):to_edge(m.LEFT, 0.5)
  for i = 2, 4 do cos_parts[i]:next_to(cos_parts[1], m.RIGHT) end
  cos_parts[5]:next_to(cos_parts[4], m.RIGHT)
  scene:play(m.FadeTransform(rhs_arrow[2]:copy(), cos_parts[1]))
  scene:wait()
  scene:play(m.TransformMatchingShapes(cos_parts[1]:copy(), cos_parts[2]), { run_time = 1 })
  scene:wait(3)
  scene:play(m.TransformMatchingShapes(cos_parts[2], cos_parts[3]), { run_time = 1 })
  scene:wait(3)
  scene:section('Two poles at plus and minus omega i', { source = 676 })
  scene:play(m.TransformMatchingShapes(cos_parts[3], cos_parts[4], { path_arc = 30 * m.DEGREES }), { run_time = 1 })
  scene:wait(8)
  scene:play(m.Write(cos_parts[5], { run_time = 1 }))
  -- PolesAtOmegaI (derivative_supplements.py), the cut-in under it.
  local pole_words = m.VGroup(C.tex('\\text{Pole at } @s = +@w i'), C.tex('\\text{Pole at } @s = -@w i'))
  pole_words:arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT }):next_to(cos_parts[4], m.UP, 0.4):shift(m.RIGHT * 2)
  for i = 1, 2 do
    scene:play(m.Write(pole_words[i]))
    scene:wait()
  end
  scene:wait(8)
  scene:play(m.FadeOut(cos_parts[1]), m.FadeOut(cos_parts[4]), m.FadeOut(cos_parts[5]), m.FadeOut(ode_lhs_rect),
    m.FadeOut(pole_words))
  scene:wait()

  -- Divide out
  scene:section('Dividing out', { source = 704 })
  local A = C.dtex('X(@s) =', ' {F_0 @s', ' \\over ', '\\left(@s^2 + @w^2 \\right)', '\\big(m@s^2 + \\mu@s + k\\big)}')
  A:next_to(lt_equals, m.DOWN, 1.5)
  local true_poly = m.VGroup()
  for i = 2, 10 do true_poly:add(poly_part[i]) end
  local poly_rect = C.rect(true_poly, { buff = 0.1, color = m.TEAL, stroke_width = 2 })
  scene:play(m.Create(poly_rect))
  scene:play(m.LaggedStart(
    m.AnimationGroup(m.FadeTransform(true_poly:copy(), A[5]),
      m.Transform(poly_rect, C.rect(A[5], { buff = 0.1, color = m.TEAL, stroke_width = 2 }))),
    m.FadeTransform(poly_part[1]:copy(), A[1]),
    m.FadeTransform(ode_lt_rhs:copy(), m.VGroup(A[2], A[3], A[4])),
    { lag_ratio = 0.1, run_time = 3 }))
  scene:play(m.FadeOut(poly_rect))
  scene:wait()

  -- Pull up final answer
  scene:section('The transform of the solution', { source = 710 })
  local A_target = A:copy():next_to(ode:copy():scale(0.75, { about_edge = m.UP }), m.DOWN, 0.5):shift(m.RIGHT)
  local ode_target = ode:copy():scale(0.75, { about_edge = m.UP })
  scene:play(
    m.LaggedStart(m.FadeOut(lhs_arrow), m.FadeOut(rhs_arrow), m.FadeOut(poly_part), m.FadeOut(lt_equals),
      m.FadeOut(ode_lt_rhs), { lag_ratio = 0.2, run_time = 1 }),
    m.Transform(A, A_target, { run_time = 2 }), m.Transform(ode, ode_target, { run_time = 2 }))
  scene:wait()

  -- Write L{x(t)}
  scene:section('Inverting comes later', { source = 719 })
  local final_lhs = C.tex('\\mathcal{L}\\left\\{@x\\right\\} = ')
  final_lhs:next_to(A, m.LEFT):shift(m.UP * 0.1)
  scene:play(m.TransformFromCopy(xt, final_lhs))
  scene:wait()
  local inverse_equation = C.dtex('@x = \\mathcal{L}^{-1}\\left\\{ {F_0 @s \\over \\left(@s^2 + @w^2 \\right)' ..
    '\\big(m@s^2 + \\mu@s + k\\big)} \\right\\}')
  inverse_equation:next_to(A, m.DOWN, 1.0):set_x(0)
  scene:play(m.TransformFromCopy(m.VGroup(final_lhs, A), inverse_equation, { run_time = 1.5 }))
  scene:wait(3)
  scene:play(m.FadeOut(inverse_equation, { shift = m.DOWN }))

  -- Ask about denominator
  scene:section('Where are the poles?', { source = 734 })
  local rect = C.rect({ A[2], A[3], A[4], A[5] }, { buff = 0.05, stroke_width = 2 })
  local zero_question = m.Text('When is this 0?'):next_to(rect, m.DOWN)
  scene:play(m.Create(rect))
  scene:wait()
  local denom_rect = C.rect({ A[4], A[5] }, { buff = 0.05, stroke_width = 2 })
  zero_question:next_to(denom_rect, m.DOWN)
  scene:play(final_lhs:animate():set_opacity(0.5), m.VGroup(A[1], A[2], A[3]):animate():set_opacity(0.5),
    m.Transform(rect, denom_rect), m.FadeIn(zero_question, { lag_ratio = 0.1 }))
  scene:wait(8)

  -- Show quadratic formula
  scene:section('The quadratic formula', { source = 749 })
  local poly_box = C.rect(A[5], { buff = 0.05, stroke_width = 2 })
  local implies = m.Tex('\\Longrightarrow', { font_size = 72 }):rotate(-90 * m.DEGREES)
  implies:next_to(poly_box, m.DOWN)
  local eq_0 = m.Tex('=0', { font_size = 36 }):next_to(implies, m.RIGHT, 0)
  local quadratic = C.dtex('@s = {-\\mu \\pm \\sqrt{\\mu^2 - 4mk} \\over 2m}', { font_size = 36 })
  quadratic:next_to(m.VGroup(implies, eq_0), m.DOWN)
  scene:play(m.FadeTransform(zero_question, eq_0), m.Write(implies), m.Transform(rect, poly_box),
    A[4]:animate():set_opacity(0.5))
  scene:wait()
  scene:play(m.TransformMatchingShapes(A[5]:copy(), quadratic))
  scene:wait()
end
