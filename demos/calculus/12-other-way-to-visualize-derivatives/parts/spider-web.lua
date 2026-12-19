-- RepeatedApplicationGraphically: iterating f on its graph, vertically to
-- the graph, horizontally to y = x, again and again (the cobweb).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-one-plus-one-over-x'

return function(scene, cfg)
  scene:clear()
  local s = G.setup(scene)
  G.draw_graphs(s, false)
  local axes = s.axes
  local randy = m.Randolph({ height = 2 })
  randy:flip()
  randy:to_corner(m.DR)
  scene:add(randy)

  local x_val, curr_output = cfg.starting_value, 0
  local dot = m.Dot(axes:c2p(x_val, curr_output), { color = m.RED, fill_opacity = 0.7 })
  scene:play(m.FadeIn(dot, { shift = m.UR * 2 }))
  scene:wait()
  local modes = { 'confused', 'erm', 'maybe' }
  for n = 1, cfg.n_jumps do
    local new_output = G.func(x_val)
    local func_graph_point = axes:c2p(x_val, new_output)
    local id_graph_point = axes:c2p(new_output, new_output)
    local v_line = m.DashedLine(dot:get_center(), func_graph_point)
    local h_line = m.DashedLine(func_graph_point, id_graph_point)
    x_val = new_output
    for _, line in ipairs({ v_line, h_line }) do
      if n % 3 == 1 then randy:change_mode(modes[(n % #modes) + 1]) end
      scene:play(m.Create(line), dot:animate():move_to(line:get_end()))
      scene:wait(cfg.line_wait or 1)
    end
    if n <= cfg.n_times_to_show_identity_property then
      local lines = m.VGroup(m.Line(dot:get_center(), axes:c2p(new_output, 0)),
        m.Line(dot:get_center(), axes:c2p(0, new_output)))
      lines:set_color(m.YELLOW)
      scene:play(m.ShowCreationThenDestruction(lines, { run_time = 2 }))
      scene:wait(0.25)
    end
  end
end
