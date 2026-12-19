-- LimitCounterExample: a function that jumps at h = 0 approaches 2 from the
-- right and 1 from the left, so its limit there is not defined; however
-- small the input range, the outputs straddle a range that can't get
-- smaller.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'
local C = require 'parts.counter-example'

return function(scene)
  scene:section('A limit that does not exist', { source = 419 })
  scene:clear()
  local s = C.setup(scene)
  C.draw_graph(scene, s)

  -- approach_zero
  scene:section('Approaching 0 from each side', { source = 426 })
  local ed_group = G.get_epsilon_delta_group(s, s.big_delta)
  local left_v_line, right_v_line = ed_group.delta_lines[1], ed_group.delta_lines[2]
  local bottom_h_line, top_h_line = ed_group.epsilon_lines[1], ed_group.epsilon_lines[2]
  ed_group.delta_lines:save_state()
  ed_group.epsilon_lines:save_state()
  for _, lines in ipairs({ { right_v_line, top_h_line, 1 }, { left_v_line, bottom_h_line, -1 } }) do
    local v_line, h_line, sign = lines[1], lines[2], lines[3]
    local pair = m.VGroup(v_line, h_line)
    scene:play(m.Create(v_line), m.Create(h_line))
    scene:play(m.UpdateFromAlphaFunc(pair, function(g, alpha)
      local x_val = sign * (s.big_delta + (0.00001 - s.big_delta) * alpha)
      g[1]:move_to(G.c2p(s, x_val, 0), m.DOWN)
      g[2]:move_to(G.c2p(s, 0, s.func(x_val)))
    end, { run_time = 3 }))
    scene:play(pair:animate():set_stroke(m.GREY, 3))
    scene:wait()
  end

  -- write_limit_not_defined
  scene:section('The limit is not defined', { source = 435 })
  local limit = m.Tex('\\lim', '_{h', '\\to 0}', 'f(', 'h', ')')
  limit:set_color_by_tex('h', m.GREEN)
  limit:move_to(G.c2p(s, 2, 1.5))
  local words = m.TexText('is not defined')
  words:set_color(m.RED)
  words:next_to(limit, m.RIGHT)
  local limit_group = m.VGroup(limit, words)
  scene:play(m.Write(limit))
  scene:wait()
  scene:play(m.Write(words))
  scene:wait()
  scene:play(limit_group:animate():to_corner(m.UL))
  scene:wait()

  -- show_epsilon_delta_intuition
  scene:section('Outputs that never narrow in', { source = 445 })
  scene:play(m.Restore(ed_group.delta_lines), m.Restore(ed_group.epsilon_lines))
  scene:play(m.Create(ed_group.input_range))
  scene:wait()
  scene:play(m.ReplacementTransform(ed_group.input_range:copy(), ed_group.output_range, { run_time = 2 }))
  s.graph:remove(s.graph_holes[1], s.graph_holes[2])
  scene:remove(s.graph_holes)
  scene:wait()
  G.animate_change(scene, s, ed_group, s.small_delta, { run_time = 6 })
  s.hole_radius = s.smaller_hole_radius

  local brace = m.Brace(ed_group.epsilon_lines, m.RIGHT, { buff = m.SMALL_BUFF })
  local brace_text = m.TexText("Can't get \\\\ smaller")
  brace_text:next_to(brace, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  for _, pair in ipairs({
    { 3, function(t) return 1 - m.there_and_back(t) end },
    { 1, function(t) return 1 - 0.2 * m.there_and_back((3 * t) % 1) end },
    { 1, function(t) return 1 - 0.2 * m.there_and_back((5 * t) % 1) end },
  }) do
    G.animate_change(scene, s, ed_group, s.small_delta, { run_time = pair[1], rate_func = pair[2] })
    scene:wait()
  end
end
