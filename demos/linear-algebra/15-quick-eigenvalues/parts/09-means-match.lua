-- MeansMatch: mean(a, d) = mean(lambda_1, lambda_2).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The means match', 134)
  local A, B = C.COL_COLORS[1], C.COL_COLORS[2]
  local lhs = m.Tex('{' .. C.tc(A, 'a') .. ' + ' .. C.tc(B, 'd') .. ' \\over 2}', { display = true })
  local eq = m.Tex('=')
  local rhs = m.Tex('{' .. C.L1 .. ' + ' .. C.L2 .. ' \\over 2}', { display = true })
  local equation = m.VGroup(lhs, eq, rhs):arrange(m.RIGHT)
  local mlhs = m.Tex('\\text{mean}(' .. C.tc(A, 'a') .. ', ' .. C.tc(B, 'd') .. ')')
  local meq = m.Tex('=')
  local mrhs = m.Tex('\\text{mean}(' .. C.L1 .. ', ' .. C.L2 .. ')')
  local mean_eq = m.VGroup(mlhs, meq, mrhs):arrange(m.RIGHT)
  mean_eq:next_to(equation, m.DOWN, m.LARGE_BUFF)
  scene:add(equation)
  scene:play(m.TransformFromCopy(rhs, mrhs))
  scene:wait()
  scene:play(m.TransformFromCopy(m.VGroup(lhs, eq), m.VGroup(mlhs, meq)))
  scene:wait()
end
