-- GraphCarTrajectory's setup, shared by the graph scenes: the axes of a
-- car's distance over its 10 s journey, the sigmoid distance function and
-- its change lines, plus the chapter's colours and a speech helper for pi
-- creatures outside a TeacherStudentsScene (PiCreatureSays).
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local G = {}

G.DISTANCE_COLOR, G.TIME_COLOR, G.VELOCITY_COLOR = m.BLUE, m.YELLOW, m.GREEN

--- GraphCarTrajectory's CONFIG.
G.CONFIG = {
  x_min = 0, x_max = 10, x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 },
  x_axis_label = 'Time (seconds)',
  y_min = 0, y_max = 110, y_tick_frequency = 10,
  y_labeled_nums = { 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 },
  y_axis_label = 'Distance traveled \\\\ (meters)',
  graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  time_of_journey = 10,
}

--- A state table: `config` (CONFIG with `opts` over it) and `axes`.
function G.new(opts)
  local c = {}
  for k, v in pairs(G.CONFIG) do c[k] = v end
  for k, v in pairs(opts or {}) do c[k] = v end
  local g = { config = c }
  g.axes = m.GraphAxes(c)
  return g
end

--- 100 smooth(t / 10): the car's distance, as the 2017 sigmoid smooth.
function G.sigmoid_trajectory(t) return 100 * m.sigmoid_smooth(t / 10) end
function G.shallow_slope(t) return 100 * m.sigmoid_smooth(t / 10, 4) end
function G.steep_slope(t) return 100 * m.sigmoid_smooth(t / 10, 25) end
function G.double_smooth(t)
  if t < 5 then return 50 * m.sigmoid_smooth(t / 5) end
  return 50 * (1 + m.sigmoid_smooth((t - 5) / 5))
end
function G.sin_wiggle(t)
  return (10 / (2 * math.pi / 10)) * (math.sin(2 * math.pi * t / 10) + 2 * math.pi * t / 10)
end

--- The graph of `f` over the axes' x range (GraphScene's get_graph).
function G.get_graph(g, f, opts)
  opts = opts or {}
  return g.axes:get_graph(f, { x_range = { g.config.x_min, g.config.x_max },
    color = opts.color or G.DISTANCE_COLOR, stroke_width = opts.stroke_width })
end

--- The velocity graph of `graph` (green).
function G.get_derivative_graph(g, graph)
  return g.axes:get_derivative_graph(graph, { color = G.VELOCITY_COLOR })
end

--- The run (dt, yellow) and rise (ds, blue) from `curr_time` to
--- `curr_time + delta_t` on `graph`, with a brace on the rise.
function G.get_change_lines(g, graph, curr_time, delta_t)
  delta_t = delta_t or 1
  local p1 = g.axes:i2gp(curr_time, graph)
  local p2 = g.axes:i2gp(curr_time + delta_t, graph)
  local interim = m.vec(p2[1], p1[2], 0)
  local dt_line = m.Line(p1, interim, { color = G.TIME_COLOR })
  local ds_line = m.Line(interim, p2, { color = G.DISTANCE_COLOR })
  local brace = m.Brace(ds_line, m.RIGHT, { buff = m.SMALL_BUFF })
  return m.VGroup(dt_line, ds_line, brace)
end

--- A line from `a` to `b` that follows: moves `line` onto them.
function G.put(line, a, b)
  line:put_start_and_end_on(a, b)
  return line
end

--- PiCreatureSays outside a TeacherStudentsScene: `creature` says
--- `content` (TeX text or a mobject). Returns the bubble.
function G.says(scene, creature, content, opts)
  opts = opts or {}
  local bubble = creature:get_bubble(content)
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  scene:play(m.GrowFromCenter(bubble.shape), m.Write(bubble.content), { run_time = opts.run_time or 1.5 })
  creature.bubble = bubble
  return bubble
end

return G
