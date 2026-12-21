-- ExampleApproximationWithCos: cos(theta) and 1 - theta^2/2 agree near
-- theta = 0, and Randy wonders how anyone found that quadratic.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('Cosine and its quadratic approximation', { source = 83 })
  scene:clear()
  local p = G.new('ExampleApproximationWithCos', { with_pi_labels = true })
  G.example_approximation(scene, p)
  local randy = m.Randolph({ color = m.BLUE_C }):to_corner(m.DL)
  local high_graph = G.graph(p, function() return 4 end)
  local function v_lines(dx)
    local g = m.VGroup()
    for _, u in ipairs({ -1, 1 }) do
      g:add(p.axes:get_vertical_line_to_graph(u * dx, high_graph, { line_class = 'DashedLine', color = m.YELLOW }))
    end
    return g
  end
  local lines = v_lines(0.01)
  scene:play(m.Create(lines[1]), m.Create(lines[2]), { run_time = 2 })
  scene:play(m.Transform(lines, v_lines(0.7), { run_time = 2 }))
  scene:play(m.FadeIn(randy))
  local bubble = randy:get_bubble('How...?', { kind = 'thought' })
  scene:play(m.GrowFromCenter(bubble.shape), m.Write(bubble.content),
    randy:animate():change('confused', p.axes:c2p(0, 0)))
  scene:wait(2)
  scene:play(m.Blink(randy))
  scene:wait()
  scene:section('Why polynomials', { source = 101 })
  -- The video replays ExampleApproximationWithExp and ...WithSine here
  -- (an edit), quicker than the originals.
  scene:wait(1)
  for _, name in ipairs({ 'ExampleApproximationWithExp', 'ExampleApproximationWithSine' }) do
    scene:clear()
    G.example_approximation(scene, G.new(name), { run_time = 1.5, wait = 0.5, final_wait = 0.3 })
  end
end
