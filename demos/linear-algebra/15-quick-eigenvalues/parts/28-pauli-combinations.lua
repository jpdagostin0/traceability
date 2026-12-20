-- PauliMatricesWithCharacteristicPolynomial, second part: a general
-- combination a sigma_x + b sigma_y + c sigma_z.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'A combination of the three', 567)
  local o = ctx.pauli
  C.resume(scene, o.saved)
  local colors = { m.YELLOW_B, m.YELLOW_C, m.YELLOW_D }
  local function combo(items)
    local g = m.VGroup()
    for i = 1, 3 do
      g:add(m.Tex(({ 'a', 'b', 'c' })[i], { color = colors[i] }), items[i])
      if i < 3 then g:add(m.Tex('+')) end
    end
    g:arrange(m.RIGHT, 0.15)
    return g
  end
  local sigmas = {}
  for i, c in ipairs({ 'x', 'y', 'z' }) do sigmas[i] = m.Tex('\\sigma_' .. c, { color = C.PAULI_COLORS[i] }) end
  local row1 = combo(sigmas)
  local row2 = combo({ o.matrices[1]:copy(), o.matrices[2]:copy(), o.matrices[3]:copy() })
  local rows = m.VGroup(row1, row2)
  rows:arrange(m.DOWN, m.LARGE_BUFF)
  rows:to_corner(m.UR, m.LARGE_BUFF)
  local Y = function(i, s) return C.tc(colors[i], s) end
  local full_mat = m.Matrix({ { Y(3, 'c'), Y(1, 'a') .. ' - ' .. Y(2, 'b') .. 'i' },
    { Y(1, 'a') .. ' + ' .. Y(2, 'b') .. 'i', '-' .. Y(3, 'c') } }, { h_buff = 1.5 })
  full_mat:next_to(row2, m.DOWN, m.LARGE_BUFF)
  scene:play(m.TransformFromCopy(o.lhss, row1))
  scene:wait()
  scene:play(m.TransformFromCopy(row1, row2))
  scene:wait()
  scene:play(m.TransformFromCopy(row2, full_mat))
  scene:wait()
  o.row1, o.row2, o.full_mat, o.colors = row1, row2, full_mat, colors
  o.saved = C.stash(scene)
end
