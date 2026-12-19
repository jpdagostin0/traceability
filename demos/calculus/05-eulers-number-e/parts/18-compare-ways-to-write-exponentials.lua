-- CompareWaysToWriteExponentials: rather than a^t, exponentials are
-- written e^(ct): 2^t = e^(0.6931... t), 3^t = e^(1.0986... t), ...
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Writing exponentials as e^(ct)', { source = 653 })
  scene:clear()
  local axes = m.GraphAxes({ y_max = 50, y_tick_frequency = 5, x_max = 7 })
  scene:add(axes)
  local bases = { 2, 3, 4, 5, 6 }
  local graphs = {}
  for k, base in ipairs(bases) do
    local x_end = math.log(50) / math.log(base)
    graphs[k] = axes:get_graph(function(t) return base ^ t end, { color = m.GREEN, x_range = { -1, x_end } })
  end
  local graph = graphs[1]
  local a_to_t = m.Tex('a^t')
  a_to_t:move_to(axes:c2p(6, 45))
  local cross = m.Tex('\\times')
  cross:set_color(m.RED)
  cross:replace(a_to_t, { stretch = true })
  local e_to_ct = m.Tex('e^', '{c', 't}')
  e_to_ct:set_color_by_tex('c', m.BLUE)
  e_to_ct:scale(1.5)
  e_to_ct:next_to(a_to_t, m.DOWN)
  local equations = m.VGroup()
  for _, base in ipairs(bases) do
    local log_str = string.format('%.4f\\dots', math.log(base))
    local eq = m.Tex(tostring(base), '^t', '=', 'e^', '{(' .. log_str, ')t}')
    eq:set_color_by_tex(log_str, m.BLUE)
    eq:scale(1.2)
    equations:add(eq)
  end
  equations:next_to(e_to_ct, m.DOWN, m.LARGE_BUFF, m.LEFT)
  equations:shift(m.LEFT * 2)
  local equation = equations[1]
  scene:play(m.Create(graph), m.Write(a_to_t, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }), { run_time = 2 })
  scene:play(m.Write(cross, { run_time = 2 }))
  scene:play(m.Write(e_to_ct, { run_time = 2 }))
  scene:wait(2)
  scene:play(m.Write(equation))
  scene:wait(2)
  for k = 2, #bases do
    scene:play(m.Transform(graph, graphs[k]), m.Transform(equation, equations[k]))
    scene:wait(2)
  end
  scene:wait()
end
