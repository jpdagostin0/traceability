-- ThreeDTransformXToV: in 3D too, x is the vector that A sends to v.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local space = require 'parts.space'

return function(scene)
  scene:section('Three equations, three unknowns', { source = 353 })
  scene:clear()
  local A = space.A
  local x_coords = { 1, 0.5, 1 }
  local view = space.new(scene)
  view:add_basis()
  local v = view:add_vector(space.apply(A, x_coords), { color = m.YELLOW, fixed = true, opacity = 0 })
  local x = view:add_vector(x_coords, { color = m.PINK, opacity = 0 })
  local system = m.VGroup(
    m.Tex('2x + 0y - 1z = 1'), m.Tex('1x + 1y + 0z = 1.5'), m.Tex('0x + 1y + 1z = 1.5'))
  system:arrange(m.DOWN, nil, { aligned_edge = m.RIGHT })
  system:to_corner(m.UL)
  system:add_background_rectangle()
  local equation = C.row({ 'A', C.vec('x'), '=', C.vec('v') })
  equation[2]:set_color(m.PINK)
  equation[4]:set_color(m.YELLOW)
  equation:scale(1.5) -- as LinearSystemTransformationScene's (the video's size)
  equation:to_corner(m.UL)
  equation:add_background_rectangle()
  scene:add(view.mob)
  scene:play(m.Write(system))
  scene:wait(4)
  scene:play(m.ReplacementTransform(system, equation))
  scene:play(view:fade_to(v, 1))
  scene:wait()
  scene:play(view:fade_to(x, 1))
  scene:wait()
  view:apply_matrix(A)
  scene:wait(3)
end
