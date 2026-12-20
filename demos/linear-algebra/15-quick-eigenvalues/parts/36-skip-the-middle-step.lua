-- SkipTheMiddleStep: from the matrix straight to the eigenvalues, never
-- writing the characteristic polynomial; the quadratic formula never could
-- have done that.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Skip the middle step', 696)
  local matrix = m.IntegerMatrix({ { 3, 1 }, { 4, 1 } })
  matrix:set_column_colors(C.COL_COLORS[1], C.COL_COLORS[2])
  local L = C.tc(C.EIGEN_COLORS[1], '\\lambda')
  local char_poly = m.Tex(L .. '^2 - 4' .. L .. ' - 1')
  local two = C.tc(C.MEAN_COLOR, '2')
  local mp_formula = C.mp_formula(two, C.tc(C.PROD_COLOR, '(-1)'))
  local group = m.VGroup(matrix, char_poly, mp_formula)
  group:arrange(m.RIGHT, 1.2)
  if group:get_width() > 12 then group:set_width(12) end
  local labels = m.VGroup(m.TexText('Matrix', { color = C.COL_COLORS[1] }),
    m.TexText('Characteristic\\\\ polynomial', { color = C.EIGEN_COLORS[1] }),
    m.TexText('Eigenvalues', { color = C.MEAN_COLOR }))
  for i = 1, 3 do
    labels[i]:next_to(group[i], m.DOWN, m.MED_LARGE_BUFF)
    labels[i]:align_to(labels[1], m.UP)
  end
  local arrows = m.VGroup(
    m.CurvedArrow and m.CurvedArrow(matrix:get_corner(m.UR), char_poly:get_top(), { angle = -90 * m.DEGREES })
      or m.Arrow(matrix:get_corner(m.UR), char_poly:get_top()),
    m.CurvedArrow and m.CurvedArrow(char_poly:get_top(), mp_formula:get_top(), { angle = -90 * m.DEGREES })
      or m.Arrow(char_poly:get_top(), mp_formula:get_top()),
    m.CurvedArrow and m.CurvedArrow(matrix:get_corner(m.UR), mp_formula:get_top(), { angle = -72 * m.DEGREES })
      or m.Arrow(matrix:get_corner(m.UR), mp_formula:get_top()))
  arrows:shift(0.5 * m.UP)
  scene:add(matrix, labels[1])
  scene:play(m.DrawBorderThenFill(arrows[1]), m.GrowFromPoint(char_poly, matrix:get_top()),
    m.FadeTransform(labels[1]:copy(), labels[2]))
  scene:wait()
  scene:play(m.DrawBorderThenFill(arrows[2]), m.TransformFromCopy(char_poly, mp_formula),
    m.FadeTransform(labels[2]:copy(), labels[3]))
  scene:wait()
  scene:section('Read the mean and product off the matrix', { source = 706 })
  scene:play(m.VFadeInThenOut(C.get_diag_rects(matrix), { run_time = 2 }),
    m.LaggedStart(m.ShowCreationThenFadeOut(m.SurroundingRectangle(mp_formula.mean, { buff = 0.1, color = m.WHITE })),
      m.ShowCreationThenFadeOut(mp_formula:inner_rect('mean', { buff = 0.1, color = m.WHITE }))))
  scene:play(C.det_path_anim(matrix),
    m.ShowCreationThenFadeOut(mp_formula:inner_rect('prod', { buff = 0.1, color = m.WHITE })))
  scene:wait()
  scene:section('Jump straight to the roots', { source = 708 })
  scene:play(m.Transform(arrows[1], arrows[3]), m.Transform(arrows[2], arrows[3]:copy()),
    m.VGroup(char_poly, labels[2]):animate():set_opacity(0.15))
  scene:wait()

  scene:section('The quadratic formula never could have worked', { source = 713 })
  local a, b, c = C.tc(m.BLUE_B, 'a'), C.tc(m.BLUE_C, 'b'), C.tc(m.BLUE_D, 'c')
  local quad_form = m.Tex('\\frac{-' .. b .. ' \\pm \\sqrt{\\,' .. b .. '^2 - 4' .. a .. c .. '}}{2' .. a .. '}',
    { display = true })
  local words = m.TexText('Never could\\\\ have worked!')
  local top = m.VGroup(quad_form, words)
  top:arrange(m.RIGHT, m.LARGE_BUFF)
  top:next_to(arrows, m.UP, m.LARGE_BUFF)
  local cross = m.Cross(quad_form, { stroke_width = { 1, 3, 3, 1 } })
  scene:move_camera({ focus = { 0, 1, 0 }, added_anims = { m.FadeIn(quad_form, { shift = m.DOWN }) } })
  scene:wait()
  scene:play(m.Write(words), m.ShowCreation(cross))
  scene:wait()

  -- The video stays on this picture while it wraps up.
  scene:section('A very specific trick', { source = 720 })
  scene:wait(23)
end
