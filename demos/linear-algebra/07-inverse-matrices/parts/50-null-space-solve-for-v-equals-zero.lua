-- NullSpaceSolveForVEqualsZero: with v the zero vector, the null space is every solution.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local null = require 'parts.null'

return function(scene)
  scene:section('Solutions when v is zero', { source = 645 })
  scene:setup_linear_transformation({ show_basis_vectors = false })
  local equation = C.row({ 'A', C.vec('x'), '=', C.vec('v') })
  local x, v = equation[2], equation[4]
  x:set_color(m.PINK)
  v:set_color(m.YELLOW)
  local zero_vector = m.Matrix({ 0, 0 })
  zero_vector:set_color(m.YELLOW)
  zero_vector:scale(0.7)
  zero_vector:move_to(v, m.LEFT)
  m.VGroup(equation, zero_vector):next_to(m.ORIGIN, m.LEFT):to_edge(m.UP)
  local zero_rect = m.BackgroundRectangle(zero_vector)
  equation:add_background_rectangle()
  scene:play(m.Write(equation))
  scene:wait()
  scene:play(m.ShowCreation(zero_rect), m.Transform(v, zero_vector))
  scene:wait()
  scene:add_foreground_mobject(zero_rect, equation)
  null.collapse_and_line(scene)
end
