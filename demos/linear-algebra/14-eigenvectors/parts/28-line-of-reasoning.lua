-- LineOfReasoning: A v = lambda v, step by step, to det(A - lambda I) = 0.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The line of reasoning', { source = 546 })
  scene:clear()
  local V, Y, L = C.V, m.YELLOW, C.LAMBDA
  local rows = {
    { { 'A', V, '=', '\\lambda', V }, { nil, Y, nil, L, Y }, 3 },
    { { 'A', V, '-', '\\lambda', 'I', V, '=', '0' }, { nil, Y, nil, L, nil, Y }, 7 },
    { { '(', 'A', '-', '\\lambda', 'I)', V, '=', '0' }, { nil, nil, nil, L, nil, Y }, 7 },
    { { '\\det(A-', '\\lambda', 'I)', '=', '0' }, { nil, L }, 4 },
  }
  local exprs = m.VGroup()
  for _, r in ipairs(rows) do
    local e = C.row(r[1], { colors = r[2], buff = 0.1 })
    e.equals = e[r[3]]
    exprs:add(e)
  end
  exprs:arrange(m.DOWN, m.LARGE_BUFF / 2)
  for _, e in ipairs(exprs.submobjects) do
    e:shift(m.LEFT * e.equals:get_center()[1])
    scene:play(m.FadeIn(e))
  end
  scene:wait()
end
