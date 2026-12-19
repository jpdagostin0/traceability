-- Antiderivative: the derivative takes t squared to 2t; the antiderivative
-- goes back, and here it must find what gives t(8 - t). But first, area.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local A = require 'parts.antiderivative'

return function(scene)
  scene:section('The antiderivative', { source = 139 })
  scene:clear()
  local pi_creature = A.pi_creature()
  local functions = A.get_functions('t^2', '2t')
  local alt_functions = A.get_functions('???', 't(8-t)')
  local arcs = A.get_arcs(functions)
  local labels = A.get_arc_labels(arcs)
  local group = m.VGroup(functions, arcs, labels)
  scene:add(pi_creature, functions, arcs[1], labels[1])
  scene:wait()
  scene:play(m.Create(arcs[2]), m.Write(labels[2]), pi_creature:animate():change_mode('raise_right_hand'))
  scene:wait(2)
  for i = 2, 1, -1 do
    scene:play(m.Transform(functions[i], alt_functions[i]), pi_creature:animate():change_mode('pondering'))
  end
  scene:wait(2)
  scene:section('But first', { source = 147 })
  local staging = m.TeacherStudents(scene)
  scene:play(group:animate():to_edge(m.LEFT))
  staging:says(pi_creature, 'But first!', { target_mode = 'surprised', run_time = 1 })
  scene:wait()
end
