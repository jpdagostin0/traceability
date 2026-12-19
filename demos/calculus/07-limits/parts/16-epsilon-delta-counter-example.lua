-- EpsilonDeltaCounterExample: for the jump, epsilon = 0.4 around 1.5 (or
-- 2, or 1) is too small: however small delta gets, the outputs above the
-- input range spread wider than the epsilon band.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'
local C = require 'parts.counter-example'

return function(scene)
  scene:section('When a limit does not exist', { source = 565 })
  scene:clear()
  local s = C.setup(scene)
  s.hole_radius = 0.04
  C.draw_graph(scene, s)

  -- introduce_epsilon
  scene:section('Epsilon = 0.4', { source = 569 })
  local epsilon_group = G.get_epsilon_group(s, 0.4, 1.5)
  local rhs = m.Tex('=0.4')
  rhs:next_to(epsilon_group.labels[2], m.RIGHT)
  epsilon_group:add(rhs)
  scene:play(m.Create(epsilon_group.limit_line))
  scene:play(m.ReplacementTransform(epsilon_group.limit_line:copy(), epsilon_group.epsilon_lines[1]),
    m.ReplacementTransform(epsilon_group.limit_line:copy(), epsilon_group.epsilon_lines[2]),
    m.GrowFromCenter(epsilon_group.braces[1]), m.GrowFromCenter(epsilon_group.braces[2]))
  scene:play(m.Write(epsilon_group.labels[1]), m.Write(epsilon_group.labels[2]))
  scene:play(m.Write(rhs))
  scene:wait()

  -- introduce_epsilon_delta_group
  scene:section('No delta is small enough', { source = 576 })
  local ed_group = G.get_epsilon_delta_group(s, s.big_delta)
  scene:play(m.Create(ed_group.delta_lines[1]), m.Create(ed_group.delta_lines[2]))
  scene:play(m.Create(ed_group.input_range))
  scene:play(m.ReplacementTransform(ed_group.input_range:copy(), ed_group.output_range, { run_time = 2 }))
  scene:remove(s.graph_holes)
  scene:play(m.GrowFromCenter(ed_group.epsilon_lines[1]), m.GrowFromCenter(ed_group.epsilon_lines[2]))
  scene:wait(2)
  G.animate_change(scene, s, ed_group, s.small_delta, { run_time = 3 })
  ed_group.delta = s.small_delta
  scene:wait()

  -- move_epsilon_group_up_and_down
  local function shake_ed_group()
    G.animate_change(scene, s, ed_group, s.big_delta, {
      rate_func = function(t) return 0.2 * m.there_and_back((2 * t) % 1) end,
    })
  end
  for _, pair in ipairs({ { 2, 1.5 }, { 1, 2 }, { 1.5, 1 } }) do
    local vect = G.c2p(s, 0, pair[1]) - G.c2p(s, 0, pair[2])
    scene:play(epsilon_group:animate():shift(vect))
    scene:wait()
    shake_ed_group()
    scene:wait()
  end
end
