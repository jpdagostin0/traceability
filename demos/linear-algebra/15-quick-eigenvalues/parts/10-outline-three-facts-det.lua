-- OutlineThreeFacts, second part: fact 2, the determinant is the product of
-- the eigenvalues.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'Fact 2: the determinant is the product', 141)
  local o = ctx.otf
  C.resume(scene, o.saved)
  local A, B = C.COL_COLORS[1], C.COL_COLORS[2]
  local det_mat = o.mat:copy()
  local det = o.bracket_call('det', det_mat)
  det:scale(0.8)
  det:next_to(o.indices[2], m.RIGHT, m.MED_LARGE_BUFF)
  local det_rhs = C.row({ '=', C.tc(A, 'a') .. C.tc(B, 'd'), '-', C.tc(B, 'b') .. C.tc(A, 'c'), '=',
    C.L1 .. C.L2 }, 0.1, { font_size = 40 })
  det_rhs:next_to(det, m.RIGHT)
  scene:play(m.TransformFromCopy(o.mat, det_mat), m.Write(m.VGroup(det[1], det[2], det[4])))
  scene:play(C.det_path_anim(det_mat),
    m.LaggedStart(m.Wait(0.7), m.FadeIn(m.VGroup(det_rhs[1], det_rhs[2], det_rhs[3])),
      m.FadeIn(m.VGroup(det_rhs[4], det_rhs[5])), { lag_ratio = 0.7 }))
  scene:wait()
  scene:play(m.TransformFromCopy(o.lambdas, det_rhs[6]))
  scene:wait()
  o.det, o.det_rhs = det, det_rhs
  o.saved = C.stash(scene)
end
