-- MeansMatch: mean(a, d) = mean(lambda_1, lambda_2).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  -- The video composites this scene's mean line into OutlineThreeFacts,
  -- between facts 1 and 2 (parts/10 resumes the outline without it).
  scene:section('The means match', { source = 134 })
  local A, B = C.COL_COLORS[1], C.COL_COLORS[2]
  local lhs = m.Tex('{' .. C.tc(A, 'a') .. ' + ' .. C.tc(B, 'd') .. ' \\over 2}')
  local eq = m.Tex('=')
  local rhs = m.Tex('{' .. C.L1 .. ' + ' .. C.L2 .. ' \\over 2}')
  local equation = m.VGroup(lhs, eq, rhs):arrange(m.RIGHT)
  local mlhs = m.Tex('\\text{mean}(' .. C.tc(A, 'a') .. ', ' .. C.tc(B, 'd') .. ')')
  local meq = m.Tex('=')
  local mrhs = m.Tex('\\text{mean}(' .. C.L1 .. ', ' .. C.L2 .. ')')
  local mean_eq = m.VGroup(mlhs, meq, mrhs):arrange(m.RIGHT)
  mean_eq:move_to(m.vec(0.15, 1.0, 0))
  local o = ctx.otf
  scene:wait(1.5)
  scene:play(m.TransformFromCopy(o.tr_rhs, mrhs))
  scene:wait(1.5)
  scene:play(m.FadeIn(m.VGroup(mlhs, meq), { shift = 0.25 * m.DOWN }))
  scene:wait()
end
