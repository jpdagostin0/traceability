-- PauliMatricesWithCharacteristicPolynomial, third part: with a^2 + b^2 +
-- c^2 = 1 the mean is still 0 and the product still -1.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'Mean 0, product -1', 594)
  local o = ctx.pauli
  C.resume(scene, o.saved)
  local Y = function(i, s) return C.tc(o.colors[i], s) end
  local normalized_eq = m.Tex('\\left(' .. Y(1, 'a') .. '^2 + ' .. Y(2, 'b') .. '^2 + ' .. Y(3, 'c') .. '^2 = 1\\right)')
  normalized_eq:next_to(o.row2, m.DOWN, m.LARGE_BUFF)
  normalized_eq:to_edge(m.DOWN)
  normalized_eq:match_x(o.full_mat)
  scene:play(m.TransformFromCopy(o.row2, normalized_eq))
  scene:wait()
  scene:play(m.FadeOut(o.lhss), m.FadeOut(o.matrices))

  local full_mat = o.full_mat
  local randy = m.Randolph({ height = 2 })
  randy:next_to(full_mat, m.LEFT)
  randy:to_edge(m.DOWN)
  local diag_rects = C.get_diag_rects(full_mat)
  local m_eq = m.Tex(C.M .. ' = 0')
  local p_eq = m.Tex(C.P .. ' = ??')
  local bubble = randy:get_bubble(m.VGroup(m.Tex('\\phantom{p = ??}')), { kind = 'thought' })
  m_eq:move_to(bubble.content)
  p_eq:move_to(bubble.content)
  local p_eq2 = m.Tex(C.P .. ' = -1')
  p_eq2:next_to(full_mat, m.RIGHT, nil, m.DOWN)
  scene:play(m.VFadeIn(randy), randy:animate():change('hesitant', full_mat))
  scene:play(m.ShowCreation(diag_rects))
  scene:section('The mean of the eigenvalues is still 0', { source = 598 })
  scene:play(m.Write(bubble.shape), m.Write(m_eq), randy:animate():change('pondering', bubble))
  scene:play(randy:animate():change('thinking', bubble))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:section('The product is still -1', { source = 604 })
  local m_target = m_eq:copy()
  m_target:next_to(full_mat, m.RIGHT, nil, m.UP)
  scene:play(m.FadeIn(p_eq, { shift = 0.25 * m.UP }), m.Transform(m_eq, m_target),
    randy:animate():change('hesitant', full_mat), m.FadeOut(diag_rects))
  scene:play(C.det_path_anim(full_mat))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.FadeOut(bubble.shape), randy:animate():change('tease', p_eq2), m.Transform(p_eq, p_eq2))
  scene:play(m.Blink(randy))
  scene:wait()
  o.randy = randy
  o.saved = C.stash(scene)
end
