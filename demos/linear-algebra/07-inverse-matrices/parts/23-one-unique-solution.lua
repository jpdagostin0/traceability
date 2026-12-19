-- OneUniqueSolution: two equations, two unknowns: one unique solution, probably.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('One unique solution', { source = 340 })
  scene:clear()
  local system = m.VGroup(
    C.row({ 'a', 'x', '+', 'c', 'y', '=', 'e' }),
    C.row({ 'b', 'x', '+', 'd', 'y', '=', 'f' })
  )
  system:arrange(m.DOWN, nil, { aligned_edge = m.RIGHT })
  for _, eq in ipairs(system.submobjects) do
    eq[2]:set_color(C.X)
    eq[5]:set_color(C.Y)
  end
  local brace = m.Brace(system, m.UP)
  brace:set_color(m.YELLOW)
  local words = m.VGroup(m.TexText('One unique solution \\dots'), m.TexText('probably'))
  words:arrange(m.RIGHT)
  words:next_to(brace, m.UP, m.SMALL_BUFF)
  words:set_color(m.YELLOW)
  words[2]:set_color(m.GREEN)
  scene:add(system)
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(words[1]))
  scene:wait()
  scene:play(m.Write(words[2], { run_time = 1 }))
  scene:wait()
end
