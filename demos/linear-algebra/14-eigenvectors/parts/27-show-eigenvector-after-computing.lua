-- ShowEigenVectorAfterComputing: (2, -1) is an eigenvector of A with eigenvalue 1: it stays put.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('An eigenvector with eigenvalue 1', { source = 520 })
  -- The video stays on TweakLambda's det = 0 and unravels the equation below
  -- it, lined up on the equals sign, before ShowEigenVectorAfterComputing.
  local V, Y, L = C.V, m.YELLOW, C.LAMBDA
  local forms = {
    { C.row({ '(A-', '\\lambda', 'I)', V, '=', '\\vec{\\textbf{0}}' }, { colors = { nil, L, nil, Y } }), 5 },
    { C.row({ 'A', V, '-', '(', '\\lambda', 'I', ')', V, '=', '\\vec{\\textbf{0}}' },
      { colors = { nil, Y, nil, nil, L, nil, nil, Y } }), 9 },
    { C.row({ 'A', V, '=', '(', '\\lambda', 'I', ')', V }, { colors = { nil, Y, nil, nil, L, nil, nil, Y } }), 3 },
    { C.row({ 'A', V, '=', '\\lambda', V }, { colors = { nil, Y, nil, L, Y } }), 3 },
  }
  for _, f in ipairs(forms) do
    f[1]:scale(1.4)
    f[1]:shift(m.vec(-2.6, -1.9, 0) - f[1][f[2]]:get_center())
    C.boxed(f[1])
  end
  local shown = forms[1][1]
  scene:play(m.Write(shown))
  for k = 2, 4 do
    scene:wait(2)
    scene:play(m.ReplacementTransform(shown, forms[k][1]))
    shown = forms[k][1]
  end
  scene:wait()
  local t = { { 2, 1 }, { 2, 3 } }
  scene:setup_linear_transformation({ t_matrix = t, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_WIDTH, secondary_line_ratio = 1 } })
  local matrix = C.matrix_of(t, { colors = false })
  matrix:next_to(m.ORIGIN, m.RIGHT)
  matrix:shift(m.RIGHT * 2)
  scene:add_foreground_mobject(matrix, shown)
  local v_label = C.boxed(C.row({ C.V, '=', '1', C.V }, { colors = { m.YELLOW, nil, C.LAMBDA, m.YELLOW }, buff = 0.08 }))
  v_label:next_to(matrix, m.RIGHT)
  local v = scene:add_vector({ 2, -1 })
  local eigenvector = C.boxed(m.TexText('Eigenvector'))
  eigenvector:next_to(m.ORIGIN, m.DR)
  eigenvector:rotate(math.atan2(-1, 2), { about_point = m.ORIGIN })
  scene:play(m.Write(eigenvector))
  scene:add_foreground_mobject(eigenvector)
  local line = C.span_line({ 2, -1 }, 4)
  scene:play(m.Write(v_label))
  scene:add_foreground_mobject(v_label)
  scene:play(m.Create(line))
  scene:add(v)
  scene:wait()
  scene:apply_transposed_matrix(t)
  scene:wait()
end
