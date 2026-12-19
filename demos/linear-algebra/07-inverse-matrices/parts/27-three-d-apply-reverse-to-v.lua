-- ThreeDApplyReverseToV: follow v back under A inverse to find x.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local space = require 'parts.space'

return function(scene)
  scene:section('Follow v back', { source = 393 })
  scene:clear()
  local view = space.new(scene)
  view:add_basis()
  for i = 1, 3 do for j = 1, 3 do view.entries[(i - 1) * 3 + j]:set_value(space.A[i][j]) end end
  local x_coords = { 1, 0.5, 1 }
  local v = view:add_vector(x_coords, { color = m.YELLOW })
  local equation = C.row({ C.vec('x'), '=', 'A^{-1}', C.vec('v') })
  equation[1]:set_color(m.PINK)
  equation[3]:set_color(m.GREEN)
  equation[4]:set_color(m.YELLOW)
  equation:to_corner(m.UL)
  equation:add_background_rectangle()
  scene:add(view.mob, equation)
  scene:wait()
  view:reset()
  local pink = view:add_vector(x_coords, { color = m.PINK, opacity = 0 })
  scene:play(view:fade_to(pink, 1), view:fade_to(v, 0))
  scene:wait(4)
end
