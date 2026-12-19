-- GraphLimitExpression's GraphScene and helpers (chapter7.py), shared with
-- LimitCounterExample, EpsilonDeltaExample, EpsilonDeltaCounterExample and
-- the L'Hopital scenes, which subclass it: their CONFIGs, the epsilon-delta
-- group (dashed delta lines at limit_x +- delta, the input range on the x
-- axis, the output range on the graph above it, dashed epsilon lines at the
-- output range's bottom and top), its animated change, holes, and the
-- epsilon and delta braces.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local G = {}

local function range(a, b, step)
  local out = {}
  for v = a, b, step do out[#out + 1] = v end
  return out
end

--- GraphLimitExpression's CONFIG.
G.GRAPH_LIMIT = {
  start_x = 2, h_color = m.GREEN, f_color = m.YELLOW, two_color = m.RED,
  graph_origin = m.DOWN * 3 + m.LEFT, x_min = -8, x_max = 5, x_axis_label = '$h$',
  x_labeled_nums = range(-8, 4, 2), y_min = 0, y_max = 20, y_tick_frequency = 1,
  y_labeled_nums = range(5, 20, 5), y_axis_label = '', big_delta = 0.7, small_delta = 0.01,
  kind = 'graph_limit',
}

--- LimitCounterExample's CONFIG (on GraphLimitExpression's).
G.COUNTER = {
  x_min = -8, x_max = 8, x_labeled_nums = range(-8, 8, 2), x_axis_width = m.FRAME_WIDTH - m.LARGE_BUFF,
  y_min = -4, y_max = 4, y_labeled_nums = range(-2, 3, 1), y_axis_height = m.FRAME_HEIGHT + 2 * m.LARGE_BUFF,
  graph_origin = m.DOWN, graph_color = m.BLUE, hole_radius = 0.075, smaller_hole_radius = 0.04,
  big_delta = 1.5, small_delta = 0.05, kind = 'counter',
}

--- LHopitalExample's CONFIG (on LimitCounterExample's).
G.LHOPITAL = {
  graph_origin = m.ORIGIN, x_axis_width = m.FRAME_WIDTH, x_min = -5, x_max = 5,
  x_labeled_nums = range(-4, 4, 2), x_axis_label = '$x$', y_axis_height = m.FRAME_HEIGHT,
  y_min = -3.1, y_max = 3.1, y_labeled_nums = { -2, 2 }, y_axis_label = '', x_color = m.RED,
  hole_radius = 0.07, big_delta = 0.5, small_delta = 0.01, dx = 0.06, dx_color = m.WHITE,
  tex_scale_value = 0.9, sin_color = m.GREEN, parabola_color = m.YELLOW, kind = 'lhopital',
  zoom_factor = 10, zoomed_rect_center_coords = { 1 + 0.1, -0.03 },
}

--- A state for a scene with the CONFIGs `...` merged in order (later ones
--- win): fields of the CONFIG plus `axes` (not yet shown) and `func`.
function G.new(...)
  local s = {}
  for _, config in ipairs({ ... }) do
    for k, v in pairs(config) do s[k] = v end
  end
  s.axes = m.GraphAxes(s)
  if s.x_color and s.axes.x_axis_label_mob then s.axes.x_axis_label_mob:set_color(s.x_color) end
  s.graph_origin = s.axes:c2p(0, 0)
  return s
end

function G.c2p(s, x, y) return s.axes:c2p(x, y) end

--- GraphScene's get_graph: `opts.color`, `x_min`, `x_max` (the axes').
function G.get_graph(s, f, opts)
  opts = opts or {}
  return s.axes:get_graph(f, { x_range = { opts.x_min or s.x_min, opts.x_max or s.x_max },
    color = opts.color or m.BLUE, samples = opts.samples, clip = opts.clip })
end

--- A hole at `x, y`: a circle filled with black.
function G.get_hole(s, x, y, opts)
  opts = opts or {}
  return m.Circle({ radius = opts.radius or s.hole_radius or 0.07, stroke_color = opts.color or m.BLUE,
    fill_color = m.BLACK, fill_opacity = 1 }):move_to(G.c2p(s, x, y))
end

local basically_zero = 0.00001

--- The epsilon-delta group for `delta` around `opts.limit_x` (0):
--- `delta_lines`, `input_range`, `output_range`, `epsilon_lines`; the
--- counterexample and L'Hopital scenes put holes in the ranges.
function G.get_epsilon_delta_group(s, delta, opts)
  opts = opts or {}
  local limit_x = opts.limit_x or 0
  local stroke = opts.dashed_line_stroke_width or 3
  local length = opts.dashed_line_length or m.FRAME_HEIGHT
  local color = opts.input_range_color or m.YELLOW
  local width = opts.input_range_stroke_width or 6
  local result = m.VGroup()
  result.delta, result.limit_x, result.opts = delta, limit_x, opts

  local up = s.func(limit_x) < 0 and m.DOWN or m.UP
  result.delta_lines = m.VGroup()
  for _, x in ipairs({ limit_x - delta, limit_x + delta }) do
    local p = G.c2p(s, x, 0)
    result.delta_lines:add(m.DashedLine(p, p + up * length, { stroke_width = stroke }))
  end
  local function ranged(f)
    local group = m.VGroup()
    for _, r in ipairs({ { limit_x - delta, limit_x - basically_zero }, { limit_x + basically_zero, limit_x + delta } }) do
      group:add(s.axes:get_graph(f, { x_range = r, color = color, samples = 48, stroke_width = width }))
    end
    return group
  end
  result.input_range = ranged(function() return 0 end)
  result.output_range = ranged(s.func)
  result.epsilon_lines = m.VGroup()
  local cx = G.c2p(s, limit_x, 0)[1]
  for _, y in ipairs({ result.output_range:get_bottom()[2], result.output_range:get_top()[2] }) do
    result.epsilon_lines:add(m.DashedLine(m.vec(cx - length / 2, y, 0), m.vec(cx + length / 2, y, 0),
      { stroke_width = stroke }))
  end

  local radius = math.min(delta / 2, s.hole_radius or 0.07)
  if s.kind == 'counter' then
    for _, pair in ipairs({
      { result.input_range[1], 0, 0 }, { result.input_range[2], 0, 0 },
      { result.output_range[1], 0, 1 }, { result.output_range[2], 0, 2 },
    }) do
      pair[1]:add(G.get_hole(s, pair[2], pair[3], { color = color, radius = radius }))
    end
  elseif s.kind == 'lhopital' then
    result.input_range[2]:add(G.get_hole(s, limit_x, 0, { color = color, radius = radius }))
    result.output_range[2]:add(G.get_hole(s, limit_x, s.func(limit_x), { color = color, radius = radius }))
  end

  result:add(result.delta_lines, result.input_range, result.output_range, result.epsilon_lines)
  return result
end

--- The group changing to `target_delta` (animate_epsilon_delta_group_change
--- as an animation). As in manim, `group.delta` stays the start.
function G.get_change(s, group, target_delta, opts)
  opts = opts or {}
  local start = group.delta
  return m.UpdateFromAlphaFunc(group, function(g, alpha)
    g:become(G.get_epsilon_delta_group(s, start + (target_delta - start) * alpha, group.opts))
  end, { run_time = opts.run_time, rate_func = opts.rate_func })
end

--- Plays `get_change` with `opts.added_anims`.
function G.animate_change(scene, s, group, target_delta, opts)
  opts = opts or {}
  local anims = { G.get_change(s, group, target_delta, opts) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
end

--- EpsilonDeltaExample's epsilon group: the line at `limit_value` (12, RED),
--- lines `epsilon` above and below (MAROON_B), braces and epsilon labels.
function G.get_epsilon_group(s, epsilon, limit_value)
  limit_value = limit_value or 12
  local result = m.VGroup()
  local line_length = m.FRAME_HEIGHT
  local lines = {}
  for i, nudge in ipairs({ 0, -epsilon, epsilon }) do
    local p = G.c2p(s, 0, limit_value + nudge)
    lines[i] = m.Line(p + m.LEFT * (line_length / 2), p + m.RIGHT * (line_length / 2))
  end
  result.limit_line = lines[1]:set_stroke(m.RED, 3)
  result.epsilon_lines = m.VGroup(lines[2], lines[3]):set_stroke(m.MAROON_B, 2)
  result.braces, result.labels = m.VGroup(), m.VGroup()
  for i = 2, 3 do
    local group = m.VGroup(lines[1], lines[i])
    local brace = m.Brace(m.Line(m.ORIGIN, m.UP * group:get_height()), m.RIGHT)
    brace:next_to(group, m.RIGHT, m.SMALL_BUFF)
    result.braces:add(brace)
    local label = m.Tex('\\epsilon'):scale(1.2)
    label:set_height(math.min(label:get_height(), 0.8 * brace:get_height()))
    label:next_to(brace, m.RIGHT, m.SMALL_BUFF)
    result.labels:add(label)
  end
  result:add(result.limit_line, result.epsilon_lines, result.braces, result.labels)
  return result
end

--- EpsilonDeltaExample's delta group: braces under the input range on both
--- sides of 0 and delta labels, `zoom_factor` times smaller (seen zoomed).
function G.get_delta_group(s, delta, zoom_factor, hole_height)
  local result = m.VGroup()
  local w = G.c2p(s, delta, 0)[1] - s.graph_origin[1]
  result.braces, result.labels = m.VGroup(), m.VGroup()
  for _, x in ipairs({ -delta / 2, delta / 2 }) do
    local brace = m.Brace(m.Line(m.ORIGIN, m.RIGHT * w), m.DOWN)
    brace:stretch_to_fit_height(math.max(w * 0.2, 0.01))
    brace:move_to(G.c2p(s, x, 0))
    brace:shift(m.DOWN * (hole_height + brace:get_height() / 2))
    result.braces:add(brace)
    local label = m.Tex('\\delta'):scale(1 / zoom_factor)
    label:next_to(brace, m.DOWN, m.SMALL_BUFF / zoom_factor)
    result.labels:add(label)
  end
  result:add(result.braces, result.labels)
  return result
end

return G
