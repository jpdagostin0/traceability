-- GeneralCharPoly: det(A - lambda I) = lambda^2 - (a + d) lambda + (ad - bc),
-- whose coefficients are the trace and the determinant.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Prove it: the general characteristic polynomial', 740)
  local A, B = C.COL_COLORS[1], C.COL_COLORS[2]
  local a, b, c, d = C.tc(A, 'a'), C.tc(B, 'b'), C.tc(A, 'c'), C.tc(B, 'd')
  local L = C.LAMBDA
  local det = C.get_det_mod_mat(C.get_mod_mat({ { a, b }, { c, d } }))
  local rhs1 = m.Tex('= (' .. a .. ' - ' .. L .. ')(' .. d .. ' - ' .. L .. ')', ' - ' .. b .. c)
  local rhs2 = C.row({ '= ' .. L .. '^2', '- (' .. a .. ' + ' .. d .. ')' .. L, '+ (' .. a .. d .. ' - ' .. b .. c .. ')' }, 0.12)
  rhs1:next_to(det, m.RIGHT)
  rhs2:next_to(rhs1, m.DOWN, m.LARGE_BUFF, m.LEFT)
  local all = m.VGroup(det, rhs1, rhs2)
  all:center()
  if all:get_width() > 13 then all:set_width(13) end
  scene:add(det)
  scene:wait()
  local e = det[3]:get_entries()
  scene:play(m.TransformFromCopy(m.VGroup(e[1], e[4]), rhs1[1]))
  scene:play(m.TransformFromCopy(m.VGroup(e[2], e[3]), rhs1[2], { path_arc = 45 * m.DEGREES }))
  scene:wait()
  scene:play(m.TransformFromCopy(rhs1, rhs2, { run_time = 1.5 }))
  scene:wait()
  scene:play(m.ShowCreation(m.SurroundingRectangle(rhs2[2], { buff = 0.05, color = C.MEAN_COLOR })))
  scene:play(m.ShowCreation(m.SurroundingRectangle(rhs2[3], { buff = 0.05, color = C.PROD_COLOR })))
  scene:wait()
end
