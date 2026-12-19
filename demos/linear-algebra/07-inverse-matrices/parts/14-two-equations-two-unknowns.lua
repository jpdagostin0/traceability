-- SystemOfTwoEquationsTwoUnknowns: two equations, two unknowns: A, x and v.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Two equations, two unknowns', { source = 194 })
  scene:clear()
  local system = m.VGroup(
    C.row({ '2', 'x', '+', '2', 'y', '=', '-4' }),
    C.row({ '1', 'x', '+', '3', 'y', '=', '-1' })
  )
  system:arrange(m.DOWN, nil, { aligned_edge = m.RIGHT })
  for _, eq in ipairs(system.submobjects) do
    eq[2]:set_color(C.X)
    eq[5]:set_color(C.Y)
  end
  system:to_edge(m.UP)
  local matrix = m.Matrix({ { 2, 2 }, { 1, 3 } })
  local v = m.Matrix({ -4, -1 })
  local x = m.Matrix({ 'x', 'y' })
  x:get_entries():set_color_by_gradient(C.X, C.Y)
  local matrix_system = m.VGroup(matrix, x, m.Tex('='), v)
  matrix_system:arrange(m.RIGHT)
  matrix_system:next_to(system, m.DOWN, 1)
  matrix.label, matrix.label_color = 'A', m.WHITE
  x.label, x.label_color = C.vec('x'), m.PINK
  v.label, v.label_color = C.vec('v'), m.YELLOW
  for _, mob in ipairs({ matrix, x, v }) do
    local brace = m.Brace(mob)
    local label = m.Tex(mob.label):next_to(brace, m.DOWN, m.SMALL_BUFF)
    label:set_color(mob.label_color)
    mob.brace = m.VGroup(brace, label)
  end
  scene:add(system)
  scene:play(m.Write(matrix_system))
  scene:wait()
  for _, mob in ipairs({ matrix, v, x }) do
    scene:play(m.Write(mob.brace))
    scene:wait()
  end
end
