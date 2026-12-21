-- EigenvalueEquationRearranging: A v = lambda v becomes (A - lambda I) v = 0,
-- so det(A - lambda I) = 0.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  -- Still inside RecapWrapper's screen, over VisualizeEigenvector (parts/04).
  scene:section('Rearranging the eigenvalue equation', { source = 39 })
  local v = C.tc(m.YELLOW, '\\vec{\\textbf{v}}')
  local zero = '\\vec{\\textbf{0}}'
  local A = C.tc(m.BLUE, 'A')
  local lam = C.LAMBDA
  local function line(...)
    local t = m.Tex(...)
    local eq = t:get_part_by_tex('=', { substring = false })
    t:shift(-eq:get_center())
    -- Composited in the screen's lower left, as in the video.
    t:shift(m.vec(-3, -0.75, 0))
    return t
  end
  local lines = {
    line(A, v, '=', lam, v),
    line(A, v, '=', lam, 'I', v),
    line(A, v, '-', lam, 'I', v, '=', zero),
    line('(', A, '-', lam, 'I)', v, '=', zero),
    line('\\text{det}', '(', A, '-', lam, 'I)', '=', '0'),
  }

  local mat_prod_brace = m.Brace(m.VGroup(lines[1][1], lines[1][2]))
  local mat_prod_label = m.Text('Matrix product', { color = m.BLUE, font_size = 24 })
  mat_prod_label:next_to(mat_prod_brace, m.DOWN, m.SMALL_BUFF, m.RIGHT)
  local scalar_prod_brace = m.Brace(m.VGroup(lines[1][4], lines[1][5]))
  local scalar_prod_label = m.Text('Scalar product', { color = C.EIGEN_COLORS[2], font_size = 24 })
  scalar_prod_label:next_to(scalar_prod_brace, m.DOWN, m.SMALL_BUFF, m.LEFT)

  scene:add(lines[1])
  scene:play(
    m.LaggedStart(m.GrowFromCenter(mat_prod_brace), m.GrowFromCenter(scalar_prod_brace), { lag_ratio = 0.3 }),
    m.LaggedStart(m.FadeIn(mat_prod_label, { shift = 0.25 * m.DOWN }),
      m.FadeIn(scalar_prod_label, { shift = 0.25 * m.DOWN }), { lag_ratio = 0.3 }))
  scene:wait()

  local id_brace = m.Brace(lines[2][5])
  local id_label = m.Text('Identity matrix', { font_size = 24 })
  id_label:next_to(id_brace, m.DOWN, m.SMALL_BUFF, m.LEFT)
  local dx = lines[2]:get_left() - lines[1]:get_left()
  scene:play(
    m.TransformMatchingTex(lines[1], lines[2]),
    m.ReplacementTransform(scalar_prod_brace, id_brace),
    m.FadeTransform(scalar_prod_label, id_label),
    m.VGroup(mat_prod_label, mat_prod_brace):animate():shift(dx))
  scene:wait()

  for k = 3, 5 do lines[k]:shift((k - 2) * 0.75 * m.DOWN) end

  scene:section('A minus lambda I sends v to zero', { source = 49 })
  scene:play(
    m.TransformFromCopy(lines[2], lines[3], { path_arc = -45 * m.DEGREES }),
    m.FadeOut(m.VGroup(mat_prod_label, mat_prod_brace, id_brace, id_label), { shift = 0.5 * m.DOWN }))
  scene:wait()
  scene:play(m.TransformFromCopy(lines[3], lines[4]))
  scene:wait()

  local v_part = lines[4][6]
  local nz_label = m.Text('Non-zero vector', { color = m.YELLOW, font_size = 24 })
  nz_label:next_to(v_part, m.DR, m.MED_LARGE_BUFF)
  local arrow = m.Arrow(nz_label:get_corner(m.UL), v_part:get_center() + m.vec(0.1, -0.15, 0),
    { color = m.YELLOW, buff = 0.1, stroke_width = 3, tip_length = 0.2 })
  scene:play(m.Write(nz_label, { run_time = 2 }), m.GrowArrow(arrow))
  scene:wait()

  scene:section('So the determinant is zero', { source = 58 })
  scene:play(m.TransformFromCopy(lines[4], lines[5]), m.FadeOut(nz_label), m.FadeOut(arrow))
  scene:wait()
end
