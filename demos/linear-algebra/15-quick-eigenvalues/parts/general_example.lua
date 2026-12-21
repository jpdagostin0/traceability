-- GeneralExample: the mean m from the diagonal, the product p from the
-- determinant, then m +- sqrt(m^2 - p) simplified (Example2, Example3).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, matrix, final_simplification, opts)
  opts = opts or {}
  local mat = m.IntegerMatrix(matrix)
  mat:move_to(2 * m.LEFT)
  mat:set_column_colors(C.COL_COLORS[1], C.COL_COLORS[2])
  local a, b, c, d = matrix[1][1], matrix[1][2], matrix[2][1], matrix[2][2]
  local mean = (a + d) / 2
  local prod = a * d - b * c
  local mean_s = m.format_number(mean, mean == math.floor(mean) and 0 or 1)
  local mean_tex = C.tc(C.MEAN_COLOR, mean_s)
  local prod_tex = C.tc(C.PROD_COLOR, prod < 0 and ('(' .. prod .. ')') or tostring(prod))
  scene:add(mat)
  -- The video's Example2 opens with "Try another!" under the matrix (editing).
  local try = m.Text('Try another!')
  try:next_to(mat, m.DOWN, m.LARGE_BUFF)
  if opts.try_another then scene:add(try) end
  scene:wait()

  local mean_eq = C.row({ C.M, '=', mean_tex })
  mean_eq:next_to(mat, m.UP, m.LARGE_BUFF)
  local diag_rects = C.get_diag_rects(mat)
  scene:play(m.FadeIn(m.VGroup(mean_eq[1], mean_eq[2]), { shift = 0.25 * m.UP }))
  scene:play(m.LaggedStartMap(m.ShowCreation, diag_rects, { lag_ratio = 0.3, run_time = 1 }))
  scene:play(m.FadeTransform(diag_rects[1]:copy(), mean_eq[3]), m.FadeTransform(diag_rects[2]:copy(), mean_eq[3]))
  if opts.try_another then
    scene:play(m.FadeOut(diag_rects), m.FadeOut(try))
  else
    scene:play(m.FadeOut(diag_rects))
  end

  local formula = C.mp_formula(mean_tex, prod_tex, { font_size = 60 })
  formula:next_to(mat, m.RIGHT, 1.5)
  local sqrt_a = formula:sqrt_tex(true, false)
  scene:play(m.Write(formula.pm), m.FadeTransform(mean_eq[3]:copy(), formula.mean),
    m.FadeTransform(mean_eq[3]:copy(), sqrt_a))
  scene:wait()

  local P = function(s) return C.tc(C.COL_COLORS[1], s) end
  local prod_eq = C.row({ C.P, '=', P(tostring(a * d)), '-', P(tostring(b * c)), '=', C.tc(C.PROD_COLOR, tostring(prod)) })
  prod_eq:move_to(mean_eq)
  scene:play(m.FadeIn(m.VGroup(prod_eq[1], prod_eq[2])), mean_eq:animate():shift(m.UP))
  scene:play(m.FadeIn(prod_eq[3]), m.VFadeInThenOut(C.get_diag_rects(mat, m.YELLOW), { run_time = 1.5 }))
  scene:play(m.FadeIn(m.VGroup(prod_eq[4], prod_eq[5])),
    m.VFadeInThenOut(C.get_diag_rects(mat, m.YELLOW, true), { run_time = 1.5 }))
  scene:wait()
  scene:play(m.Write(m.VGroup(prod_eq[6], prod_eq[7])))
  scene:play(m.FadeTransform(prod_eq[7]:copy(), formula.sqrt), m.FadeOut(sqrt_a))
  scene:wait()

  local inside = m.format_number(mean * mean - prod)
  local line2 = m.Tex((mean == 0 and '' or mean_tex) .. '\\pm\\sqrt{\\,' .. inside .. '}', { font_size = 60 })
  line2:next_to(formula, m.DOWN, 0.7, m.LEFT)
  scene:play(m.TransformFromCopy(formula, line2))
  scene:wait()
  local answer = line2
  if final_simplification then
    local line3 = m.Tex(final_simplification, { font_size = 60 })
    line3:next_to(line2, m.DOWN, 0.7, m.LEFT)
    scene:play(m.FadeIn(line3, { shift = m.DOWN }))
    scene:wait()
    answer = line3
  end
  scene:play(m.ShowCreation(m.SurroundingRectangle(answer)))
  scene:wait()
end
