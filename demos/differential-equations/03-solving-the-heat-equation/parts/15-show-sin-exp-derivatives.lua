-- ShowSinExpDerivatives (_2019/diffyq/part3/wordy_scenes.py): checking that
-- T(x, t) = sin(x) e^{-alpha t} solves the heat equation: two x-derivatives
-- down one side (the exponential rides along as a constant), one
-- t-derivative down the other (the sine does), and both give
-- -alpha sin(x) e^{-alpha t}.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'Checking the partial derivatives', 344)
  -- A row of separate terms, so each has its own box (boxes and labels
  -- sit on the terms).
  local function row(...)
    local g = m.VGroup()
    for _, t in ipairs({ ... }) do g:add(H.tex(t, { display = true })) end
    return g:arrange(m.RIGHT, 0.15)
  end
  local pde = row('{\\partial T \\over \\partial {t}}', '=', '\\alpha \\cdot', '{\\partial^2 T \\over \\partial {x}^2}')
  pde:to_edge(m.UP)
  local new_rhs = H.tex('= -\\alpha \\cdot T', { display = true })
  local top = m.VGroup(pde:copy(), new_rhs):arrange(m.RIGHT, 0.2)
  top:center():to_edge(m.UP)
  local pde_target = top[1]

  local equation1 = H.tex('T({x}, 0) = \\sin\\left({x}\\right)')
  local eq2_sin = H.tex('T({x}, {t}) = \\sin\\left({x}\\right)')
  local eq2_exp = H.tex('e^{-\\alpha {t}}')
  local equation2 = m.VGroup(eq2_sin, eq2_exp):arrange(m.RIGHT, 0.08)
  equation1:next_to(pde, m.DOWN, m.MED_LARGE_BUFF)
  equation2:next_to(pde, m.DOWN, m.MED_LARGE_BUFF)

  scene:add(pde, equation1)
  scene:wait()
  scene:play(m.Transform(pde, pde_target), m.FadeIn(new_rhs, { shift = m.LEFT }))
  scene:wait()
  scene:section('The proposed solution', { source = 347 })
  scene:play(m.ReplacementTransform(equation1, eq2_sin), m.FadeIn(eq2_exp))
  local exp_rect = m.SurroundingRectangle(eq2_exp, { color = m.RED, stroke_width = 3 })
  scene:play(m.Create(exp_rect))
  scene:wait()
  scene:play(m.FadeOut(exp_rect))

  -- Partial derivatives with respect to x.
  scene:section('Two derivatives in x', { source = 352 })
  local q_mark = m.Tex('?', { color = m.RED })
  q_mark:next_to(pde[2], m.UP, 0.1)
  q_mark:shift(m.DOWN * 0.15)
  local pde_ddx_rect = m.SurroundingRectangle(pde[4], { color = m.GREEN })
  local arrow1 = m.Arrow(m.ORIGIN, m.vec(0.4, -1.15, 0), { buff = 0, color = m.WHITE })
  arrow1:next_to(eq2_exp:get_corner(m.DL), m.DOWN, m.MED_LARGE_BUFF)
  local function ddx_label(arrow)
    local l = H.tex('{\\partial \\over \\partial {x}}', { display = true }):scale(0.7)
    l:next_to(arrow:point_from_proportion(0.8), m.UR, m.SMALL_BUFF)
    return l
  end
  local dx = H.tex('\\cos\\left({x}\\right)', 'e^{-\\alpha {t}}')
  dx:next_to(arrow1, m.DOWN)
  dx:shift(m.RIGHT * 0.8)
  local arrow2 = arrow1:copy()
  arrow2:next_to(dx, m.DOWN)
  arrow2:shift(m.RIGHT * 0.25)
  local ddx = H.tex('-\\sin\\left({x}\\right)', 'e^{-\\alpha {t}}')
  ddx:next_to(arrow2, m.DOWN)
  ddx:shift(m.RIGHT * 0.8)
  local label1, label2 = ddx_label(arrow1), ddx_label(arrow2)

  scene:play(m.FadeInFromDown(q_mark))
  scene:play(m.Create(pde_ddx_rect))
  scene:wait()
  scene:play(m.LaggedStart(m.GrowArrow(arrow1), m.GrowArrow(arrow2)),
    m.FadeTransform(pde[4]:copy(), label1), m.FadeTransform(pde[4]:copy(), label2))
  scene:wait()
  scene:section('The exponential comes along', { source = 360 })
  scene:play(m.TransformFromCopy(equation2, dx))
  scene:wait()
  local ride = m.SurroundingRectangle(eq2_exp)
  scene:play(m.FadeIn(ride))
  scene:play(m.Transform(ride, m.SurroundingRectangle(dx)))
  scene:play(m.FadeOut(ride))
  scene:wait()
  scene:section('Second derivative in x', { source = 370 })
  scene:play(m.TransformFromCopy(dx, ddx))
  scene:play(m.FadeIn(m.SurroundingRectangle(ddx, { color = m.GREEN })))
  scene:wait()

  -- Partial derivative with respect to t.
  scene:section('The derivative in t', { source = 377 })
  local pde_ddt_rect = m.SurroundingRectangle(pde[1], { color = m.YELLOW })
  local dt_arrow = m.Arrow(arrow1:get_start(), arrow2:get_end() + m.RIGHT, { buff = 0, color = m.WHITE })
  dt_arrow:flip(m.UP)
  dt_arrow:next_to(m.VGroup(arrow1, arrow2), m.LEFT, m.MED_LARGE_BUFF)
  dt_arrow:shift(m.LEFT * 1.2)
  local dt_label = H.tex('{\\partial \\over \\partial {t}}', { display = true })
  dt_label:next_to(dt_arrow:get_center(), m.UL, m.SMALL_BUFF)
  local rhs_copy = H.tex('\\sin\\left({x}\\right)', 'e^{-\\alpha {t}}')
  rhs_copy:next_to(dt_arrow:get_end(), m.DOWN)
  rhs_copy:match_y(ddx)
  local minus_alpha = m.Tex('-\\alpha \\cdot')
  minus_alpha:next_to(rhs_copy, m.LEFT, 0.12)
  local exp_alpha = m.Tex('-\\alpha', { color = m.RED })
  exp_alpha:move_to(rhs_copy[2]:get_center() + m.vec(0.05, 0.25, 0))
  exp_alpha:scale(0.7)

  scene:play(m.TransformFromCopy(pde_ddx_rect, pde_ddt_rect))
  scene:play(m.GrowArrow(dt_arrow), m.FadeTransform(pde[1]:copy(), dt_label))
  scene:wait()
  scene:play(m.FadeTransform(eq2_sin:copy(), rhs_copy))
  scene:section('Minus alpha comes down', { source = 385 })
  scene:play(m.FadeIn(exp_alpha))
  scene:play(exp_alpha:animate():scale(1 / 0.7):set_color(m.WHITE):move_to(minus_alpha, m.LEFT),
    { path_arc = math.pi / 2 })
  scene:play(m.FadeIn(minus_alpha), m.FadeOut(exp_alpha))
  scene:wait()
  scene:play(m.FadeIn(m.SurroundingRectangle(m.VGroup(minus_alpha, rhs_copy))))
  scene:wait()

  -- They match.
  scene:section('It solves the equation', { source = 391 })
  local check = m.Tex('\\checkmark', { color = m.GREEN })
  check:move_to(q_mark, m.DOWN)
  scene:play(m.FadeInFromDown(check), m.FadeOut(q_mark, { shift = m.UP }))
  scene:wait()
end
