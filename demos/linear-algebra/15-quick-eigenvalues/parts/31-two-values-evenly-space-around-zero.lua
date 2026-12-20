-- TwoValuesEvenlySpaceAroundZero: lambda_1 = -d, lambda_2 = d, their
-- product -d^2; it is -1 only at d = 1.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Evenly spaced around zero, product -1', 613)
  local nl = m.NumberLine({ x_range = { -2, 2, 0.25 }, length = 6 })
  local nums = m.VGroup()
  for x = -2, 2 do
    local t = m.Tex(string.format('%.1f', x), { font_size = 24 })
    t:next_to(nl:n2p(x), m.DOWN, m.MED_SMALL_BUFF)
    nums:add(t)
  end
  local d = m.ValueTracker(2)
  local live = m.always_redraw(function()
    local v = d:get_value()
    local g = m.VGroup()
    for i, x in ipairs({ -v, v }) do
      local dot = m.Dot(nl:n2p(x), { color = C.EIGEN_COLORS[i] })
      local label = m.Tex('\\lambda_' .. i, { color = C.EIGEN_COLORS[i] })
      label:next_to(dot, m.UP, m.SMALL_BUFF)
      g:add(dot, label)
    end
    local prod = m.Tex(C.L1 .. C.L2 .. ' = ' .. string.format('%.2f', -v * v))
    prod:move_to(m.vec(0, 1.6, 0))
    g:add(prod)
    return g
  end)
  scene:add(nl, nums, live)
  scene:play(m.ChangeValue(d, 0.5, { run_time = 3 }))
  scene:play(m.ChangeValue(d, 1.5, { run_time = 3 }))
  scene:play(m.ChangeValue(d, 1.0, { run_time = 2 }))
  scene:wait()
end
