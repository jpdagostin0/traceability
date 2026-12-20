-- PauliMatricesWithCharacteristicPolynomial, last part: the characteristic
-- polynomial of the general combination is much more cumbersome.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'The characteristic polynomial would be cumbersome', 619)
  local o = ctx.pauli
  C.resume(scene, o.saved)
  local Y = function(i, s) return C.tc(o.colors[i], s) end
  local mod_mat = m.Matrix({ { Y(3, 'c') .. ' - ' .. C.LAMBDA, Y(1, 'a') .. ' - ' .. Y(2, 'b') .. 'i' },
    { Y(1, 'a') .. ' + ' .. Y(2, 'b') .. 'i', '-' .. Y(3, 'c') .. ' - ' .. C.LAMBDA } }, { h_buff = 2.0 })
  local char_poly = C.get_det_mod_mat(mod_mat)
  char_poly:next_to(o.randy, m.UL)
  char_poly:shift_onto_screen()
  local randy = o.randy
  scene:play(m.TransformFromCopy(o.full_mat, char_poly, { run_time = 2 }),
    randy:animate():change('raise_left_hand', char_poly))
  scene:play(randy:animate():change('horrified', char_poly))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(randy:animate():change('tired'))
  scene:wait()
end
