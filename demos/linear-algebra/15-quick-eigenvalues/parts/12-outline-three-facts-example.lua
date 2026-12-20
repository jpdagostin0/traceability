-- OutlineThreeFacts, third part: the mean m and product p read straight off
-- [[8, 4], [2, 6]]: m = 7, p = 40. Then the third fact is left to the viewer.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'Mean m and product p', 162)
  local o = ctx.otf
  C.resume(scene, o.saved)
  local eq_m = m.TexText('=', ' $' .. C.M .. '$', '\\quad (mean)', { arg_separator = ' ' })
  eq_m:next_to(o.tr_rhs, m.RIGHT)
  local eq_p = m.TexText('=', ' $' .. C.P .. '$', '\\quad (product)', { arg_separator = ' ' })
  eq_p:next_to(o.det_rhs, m.RIGHT)

  local form_lhs = o.lambdas:copy()
  local form_rhs = m.Tex('= ' .. C.M .. ' \\pm \\sqrt{\\,' .. C.M .. '^2 - ' .. C.P .. '}')
  form_lhs:next_to(o.indices[3], m.RIGHT)
  form_rhs:next_to(form_lhs, m.RIGHT)
  local placeholder = m.Text("(We'll get to this...)", { font_size = 30, color = m.GREY_C })
  placeholder:next_to(o.indices[3], m.RIGHT, m.MED_LARGE_BUFF)
  local form = m.VGroup(o.indices[3], form_lhs, form_rhs)
  local rect = m.SurroundingRectangle(form, { buff = m.MED_SMALL_BUFF })

  local randy = m.Randolph({ height = 2 })
  randy:next_to(rect, m.RIGHT)
  randy:to_edge(m.DOWN)
  scene:play(m.FadeIn(placeholder), m.VFadeIn(randy), randy:animate():change('erm', placeholder))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(randy:animate():change('thinking', eq_m), m.Write(eq_m))
  scene:play(randy:animate():look_at(eq_p), m.Write(eq_p),
    o.mat:animate():set_height(1, { about_edge = m.DOWN }))
  scene:play(m.Blink(randy))
  scene:wait()

  scene:section('Example: the mean is 7', { source = 169 })
  local ex_mat = m.IntegerMatrix({ { 8, 4 }, { 2, 6 } })
  ex_mat:set_height(1.25)
  ex_mat:set_column_colors(C.COL_COLORS[1], C.COL_COLORS[2])
  ex_mat:next_to(randy, m.RIGHT, nil, m.UP)
  local m_eq = C.row({ C.M, '=', '7' })
  local p_eq1 = C.row({ C.P, '=', '48', '-', '8' })
  local p_eq2 = C.row({ C.P, '=', '40' })
  for _, mob in ipairs({ m_eq, p_eq1, p_eq2 }) do mob:next_to(ex_mat, m.RIGHT, m.MED_LARGE_BUFF) end
  m_eq:shift(0.5 * m.UP)
  p_eq1:shift(0.5 * m.DOWN)
  p_eq2:shift(0.5 * m.DOWN)
  p_eq2:align_to(p_eq1, m.LEFT)
  local diag_rects = C.get_diag_rects(ex_mat, C.PROD_COLOR)
  local off_diag_rects = C.get_diag_rects(ex_mat, C.PROD_COLOR, true)
  local mean_rect = m.SurroundingRectangle(m_eq[3], { color = C.MEAN_COLOR })
  local tr_rect = m.SurroundingRectangle(m.VGroup(o.indices[1], o.tr, eq_m), { color = C.MEAN_COLOR })
  local det_rect = m.SurroundingRectangle(m.VGroup(o.indices[2], o.det, eq_p), { color = C.PROD_COLOR })

  scene:play(randy:animate():change('raise_right_hand', ex_mat), m.FadeIn(ex_mat, { shift = m.RIGHT }),
    m.FadeOut(o.group, { shift = m.RIGHT }))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.FadeIn(tr_rect), randy:animate():change('pondering', o.tr_rhs))
  scene:play(m.Write(m.VGroup(m_eq[1], m_eq[2])),
    m.LaggedStartMap(m.ShowCreation, diag_rects, { lag_ratio = 0.5, run_time = 1 }),
    randy:animate():look_at(m_eq))
  scene:wait()
  scene:remove(diag_rects)
  scene:play(m.TransformFromCopy(diag_rects, mean_rect),
    m.FadeTransform(ex_mat:get_entries()[1]:copy(), m_eq[3]),
    m.FadeTransform(ex_mat:get_entries()[4]:copy(), m_eq[3]:copy()))
  scene:play(m.Blink(randy))
  scene:wait()

  scene:section('Example: the product is 40', { source = 179 })
  scene:play(m.FadeOut(tr_rect), m.FadeIn(det_rect), randy:animate():look_at(o.tr_rhs))
  scene:play(m.Write(m.VGroup(p_eq1[1], p_eq1[2])), randy:animate():change('hesitant', p_eq1), m.FadeOut(mean_rect))
  scene:play(C.det_path_anim(ex_mat))
  scene:wait()
  scene:play(m.FadeIn(diag_rects), m.FadeIn(p_eq1[3]))
  scene:play(m.FadeOut(diag_rects), m.FadeIn(off_diag_rects), m.FadeIn(m.VGroup(p_eq1[4], p_eq1[5])))
  scene:play(m.FadeOut(off_diag_rects))
  scene:play(randy:animate():change('tease', p_eq2), m.FadeOut(p_eq1), m.FadeIn(p_eq2))
  scene:play(m.FadeOut(det_rect))
  scene:wait()

  scene:section('Can you find two numbers from their mean and product?', { source = 192 })
  local full_rect = m.FullScreenFadeRectangle({ fill_opacity = 1 })
  local ex = m.VGroup(ex_mat, m_eq, p_eq2)
  scene:add(full_rect)
  scene:remove(randy, ex)
  scene:add(randy, ex)
  scene:play(m.FadeIn(full_rect), randy:animate():change('pondering', m.ORIGIN))
  for _, blink in ipairs({ true, false, false, true, false, true, false, false, true, false }) do
    if blink then scene:play(m.Blink(randy)) else scene:wait() end
  end
  o.ex, o.randy, o.full_rect, o.form_lhs, o.form_rhs, o.rect, o.placeholder = ex, randy, full_rect, form_lhs,
    form_rhs, rect, placeholder
  o.m_eq, o.p_eq2 = m_eq, p_eq2
  o.saved = C.stash(scene)
end
