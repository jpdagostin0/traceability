-- PauliMatricesWithCharacteristicPolynomial, first part: for these matrices
-- the characteristic polynomial is just as quick, lambda^2 - 1, and the
-- last one is already diagonal. Continued in parts 28, 30 and 32.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'The traditional way is just as fast here', 528)
  local lhss, matrices, group = C.pauli_lhss_and_matrices()
  group:to_edge(m.LEFT)
  local L = C.tc(C.EIGEN_COLORS[2], '-\\lambda')
  local rows = {
    { { L, '1' }, { '1', L } },
    { { L, '-i' }, { 'i', L } },
    { { '1 ' .. L, '0' }, { '0', '-1 ' .. L } },
  }
  local arrows, det_terms = m.VGroup(), m.VGroup()
  for i = 1, 3 do
    local mat = matrices[i]
    mat:set_height(1.0, { about_edge = m.LEFT })
    local new_mat = m.Matrix(rows[i], { v_buff = 0.7, h_buff = i == 3 and 1.7 or 1.3 })
    new_mat:set_height(mat:get_height())
    new_mat:move_to(mat)
    new_mat:shift(3.75 * m.RIGHT)
    local term = C.get_det_mod_mat(new_mat)
    det_terms:add(term)
    arrows:add(m.Arrow(mat:get_right(), term[1]:get_left(), { buff = 0.2 }))
  end
  scene:add(lhss, matrices)
  scene:wait()
  scene:play(m.LaggedStart(m.TransformFromCopy(matrices[1], det_terms[1]), m.TransformFromCopy(matrices[2], det_terms[2]),
    m.TransformFromCopy(matrices[3], det_terms[3]), { lag_ratio = 0.8 }),
    m.LaggedStartMap(m.GrowArrow, arrows, { lag_ratio = 0.8 }))
  scene:wait()

  local lam = C.LAMBDA
  local rhss = m.VGroup(
    m.Tex('= ' .. lam .. '^2 - 1 = 0'),
    m.Tex('= ' .. lam .. '^2 - 1 = 0'),
    m.Tex('= (1 - ' .. lam .. ')(-1 - ' .. lam .. ') = 0', { font_size = 40 }))
  local lpm1s = m.VGroup()
  for i = 1, 3 do
    local rhs = rhss[i]
    rhs:next_to(det_terms[i], m.RIGHT, m.SMALL_BUFF)
    if i == 1 then scene:section('Take a look at the first one', { source = 538 }) end
    scene:play(m.LaggedStart(C.det_path_anim(det_terms[i][3]),
      m.TransformFromCopy(det_terms[i][3]:get_entries(), rhs), { lag_ratio = 0.5 }))
    if i == 1 then scene:wait(3) end
    if i < 3 then
      scene:section(i == 1 and 'Roots plus and minus 1' or 'The same for the second', { source = i == 1 and 541 or 548 })
      scene:play(m.FlashUnder(rhs))
      scene:wait()
      local lpm1 = m.Tex(lam .. ' = \\pm 1')
      lpm1:next_to(rhs, m.DOWN, 0.75)
      lpm1s:add(lpm1)
      scene:play(m.TransformFromCopy(rhs, lpm1))
      scene:wait()
    end
  end

  scene:section('Already diagonal', { source = 553 })
  local rect = m.SurroundingRectangle(matrices[3])
  local words = m.Text('Already diagonal!', { font_size = 24, color = m.YELLOW })
  words:next_to(rect, m.UP)
  local diag_rects = C.get_diag_rects(matrices[3], C.EIGEN_COLORS[2])
  scene:play(m.FadeIn(rect, { scale = 3 }))
  scene:play(m.Write(words, { run_time = 1 }))
  scene:wait()
  scene:play(m.ShowCreation(diag_rects))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(arrows, det_terms, rhss, lpm1s, rect, words, diag_rects)))
  ctx.pauli = { lhss = lhss, matrices = matrices }
  ctx.pauli.saved = C.stash(scene)
end
