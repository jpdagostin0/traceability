-- AverageOfSineStart (chapter9.py) and the scenes built on it as steps on a
-- state table: axes from -1 to 5 pi / 2 with labels at multiples of pi / 2,
-- the graph of sin x, its arch between the bounds 0 and pi, vertical lines
-- up to the graph and the line that slides between them.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local S = {}
local PI = math.pi

local DEFAULTS = {
  y_min = -2, y_max = 2, x_min = -1, x_max = 2.5 * PI, x_leftmost_tick = 0, x_tick_frequency = PI / 4,
  x_axis_width = 12, graph_origin = m.LEFT * 5, x_label_scale_val = 0.75, func = math.sin,
  graph_color = m.BLUE, bounds = { 0, PI },
}

--- The scene's state for `config` (AverageOfSineStart's CONFIG, overridden
--- by a subclass's), with its axes.
function S.new(config)
  local s = {}
  for k, v in pairs(DEFAULTS) do s[k] = v end
  for k, v in pairs(config or {}) do s[k] = v end
  s.axes = m.GraphAxes({
    x_min = s.x_min, x_max = s.x_max, x_leftmost_tick = s.x_leftmost_tick, x_tick_frequency = s.x_tick_frequency,
    x_axis_width = s.x_axis_width, x_labeled_nums = s.x_labeled_nums, x_axis_label = s.x_axis_label,
    y_min = s.y_min, y_max = s.y_max, y_axis_height = s.y_axis_height, y_tick_frequency = s.y_tick_frequency,
    y_labeled_nums = s.y_labeled_nums, y_axis_label = s.y_axis_label, graph_origin = s.graph_origin,
  })
  return s
end

--- GraphScene.setup_axes plus the pi / 2 labels (`s.x_axis_labels`).
function S.setup_axes(scene, s)
  scene:add(s.axes)
  S.add_x_axis_labels(scene, s)
end

function S.add_x_axis_labels(scene, s)
  s.x_axis_labels = m.VGroup()
  for _, entry in ipairs({ { '\\pi/2', PI / 2 }, { '\\pi', PI }, { '3\\pi/2', 3 * PI / 2 }, { '2\\pi', 2 * PI } }) do
    local tex = m.Tex(entry[1]):scale(s.x_label_scale_val)
    tex:move_to(s.axes:c2p(entry[2], -0.3))
    scene:add(tex)
    s.x_axis_labels:add(tex)
  end
end

--- The graph of sin x and its label; `run_time` 0 adds them at once.
function S.add_graph(scene, s, run_time)
  s.graph = s.axes:get_graph(s.func, { color = s.graph_color })
  s.graph_label = s.axes:get_graph_label(s.graph, '\\sin(x)', { direction = m.UP })
  if run_time == 0 then
    scene:add(s.graph, s.graph_label)
  else
    scene:play(m.Create(s.graph), m.Write(s.graph_label), { run_time = run_time or 1 })
  end
end

--- The graph between the bounds, in yellow.
function S.graph_portion(s)
  s.graph_portion_between_bounds = s.axes:get_graph(s.func, { x_range = s.bounds, color = m.YELLOW })
  return s.graph_portion_between_bounds
end

--- A vertical line from the x axis at `x` to `graph`; it remembers its
--- `x`, so `v_line_change` can slide it.
function S.v_line(s, x, graph, opts)
  local line = s.axes:get_vertical_line_to_graph(x, graph, opts)
  line.vl_x, line.vl_graph, line.vl_opts = x, graph, opts or {}
  return line
end

--- AverageOfContinuousVariable.get_v_line_change_anim: the line slides to
--- `target_x` on `graph` (its own graph by default).
function S.v_line_change(s, v_line, target_x, opts)
  opts = opts or {}
  local start_x, graph = v_line.vl_x, opts.graph or v_line.vl_graph
  local line_opts = v_line.vl_opts
  v_line.vl_x, v_line.vl_graph = target_x, graph
  local axes = s.axes
  return m.UpdateFromAlphaFunc(v_line, function(l, alpha)
    local x = start_x + (target_x - start_x) * alpha
    l:become(axes:get_vertical_line_to_graph(x, graph, line_opts))
  end, { run_time = opts.run_time or 1, rate_func = opts.rate_func })
end

--- TryToAddInfinitelyManyPoints.add_graph: axes, graph and arch at once,
--- the label moved to the right.
function S.add_graph_at_once(scene, s)
  S.setup_axes(scene, s)
  S.add_graph(scene, s, 0)
  scene:add(S.graph_portion(s))
  s.graph_label:to_edge(m.RIGHT)
  s.graph_label:shift(m.DOWN)
end

--- FiniteSample.get_sample_lines: lines up to the graph every `dx` strictly
--- inside the bounds.
function S.sample_lines(s, dx, color, stroke_width)
  local group = m.VGroup()
  local x = s.bounds[1] + dx
  while x < s.bounds[2] - 1e-9 do
    group:add(s.axes:get_vertical_line_to_graph(x, s.graph, { color = color or m.YELLOW, stroke_width = stroke_width or 2 }))
    x = x + dx
  end
  return group
end

--- FiniteSample.show_finite_sample: sample lines, then copies of them laid
--- side by side with plus signs, over "(Num. samples)".
function S.show_finite_sample(scene, s)
  local v_lines = S.sample_lines(s, s.dx)
  local summed = v_lines:copy()
  local plusses = m.VGroup()
  local numerator = m.VGroup()
  for i = 1, summed:len() do
    numerator:add(summed[i])
    if i < summed:len() then
      local plus = m.Tex('+'):scale(0.75)
      plusses:add(plus)
      numerator:add(plus)
    end
  end
  numerator:arrange(m.RIGHT, m.SMALL_BUFF, { aligned_edge = m.DOWN })
  numerator:scale(0.5)
  -- The 0.05 sample is wider than the frame in the original; keep it in sight.
  if numerator:get_width() > m.FRAME_WIDTH - 1 then numerator:set_width(m.FRAME_WIDTH - 1) end
  numerator:move_to(s.axes:c2p(3 * PI / 2, 0))
  numerator:to_edge(m.UP)
  numerator:shift_onto_screen()
  local frac_line = m.Line(m.LEFT, m.RIGHT, { color = m.WHITE, stroke_width = 3 })
  frac_line:set_width(numerator:get_width())
  frac_line:next_to(numerator, m.DOWN)
  local denominator = m.TexText('(Num. samples)')
  denominator:next_to(frac_line, m.DOWN)

  scene:play(m.Create(v_lines, { run_time = 3 }))
  scene:wait()
  scene:play(m.ReplacementTransform(v_lines:copy(), summed, { run_time = 3, lag_ratio = 0.5 }),
    m.Write(plusses, { rate_func = m.squish_rate_func(m.smooth, 0.3, 1) }))
  scene:play(m.Write(frac_line, { run_time = 1 }))
  scene:play(m.Write(denominator))
  scene:wait()
  s.plusses = plusses
  s.numerator, s.frac_line, s.denominator = numerator, frac_line, denominator
  s.average = m.VGroup(numerator, frac_line, denominator)
  s.v_lines = v_lines
end

--- FiniteSample.construct with `config` (dx 0.1 or 0.05).
function S.finite_sample(scene, config)
  local c = { dx = 0.1, graph_origin = m.LEFT * 6 + m.DOWN * 0.5 }
  for k, v in pairs(config or {}) do c[k] = v end
  local s = S.new(c)
  S.add_graph_at_once(scene, s)
  S.show_finite_sample(scene, s)
  return s
end

return S
