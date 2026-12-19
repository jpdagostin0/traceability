-- manim's GraphScene in the port: axes from a GraphScene CONFIG, graph
-- labels, derivative graphs and Riemann rectangles coloured from a start to
-- an end colour, so the Essence of Calculus scenes (all GraphScenes) port
-- line by line.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local abs = math.abs
local tovec = I.tovec
local Axes = I.Axes

--- GraphScene's defaults (manimlib/scene/graph_scene.py, 2017).
local DEFAULTS = {
  x_min = -1, x_max = 10, x_axis_width = 9, x_tick_frequency = 1, x_axis_label = '$x$',
  y_min = -1, y_max = 10, y_axis_height = 6, y_tick_frequency = 1, y_axis_label = '$y$',
  axes_color = M.GREY, exclude_zero_label = true,
}

--- Axes set up as GraphScene's `setup_axes()` does from its CONFIG: `x_min`,
--- `x_max`, `x_axis_width`, `x_tick_frequency`, `x_labeled_nums`,
--- `x_axis_label` (and the same for y, with `y_axis_height`), `axes_color`,
--- `graph_origin` (where (0, 0) lands; 2.5 DOWN + 4 LEFT by default),
--- `exclude_zero_label`, and `x_leftmost_tick`/`y_bottom_tick` (the first
--- tick, else the range's start). Labels (kept inside the frame) are
--- `axes.x_axis_label_mob` and
--- `axes.y_axis_label_mob`, part of the axes; numbers are `x_axis.numbers`.
function M.GraphAxes(config)
  local c = {}
  for k, v in pairs(DEFAULTS) do c[k] = v end
  for k, v in pairs(config or {}) do c[k] = v end
  local origin = c.graph_origin and tovec(c.graph_origin) or (M.DOWN * 2.5 + M.LEFT * 4)
  local axes = M.Axes({
    x_range = { c.x_min, c.x_max, c.x_tick_frequency },
    y_range = { c.y_min, c.y_max, c.y_tick_frequency },
    x_length = c.x_axis_width, y_length = c.y_axis_height,
    axis_config = { include_tip = false, color = c.axes_color },
    x_axis_config = { leftmost_tick = c.x_leftmost_tick },
    y_axis_config = { leftmost_tick = c.y_bottom_tick },
  })
  axes:shift(origin - axes:c2p(0, 0))
  local function labeled(nums)
    if not nums then return nil end
    local out = {}
    for _, n in ipairs(nums) do
      if not (c.exclude_zero_label and abs(n) < 1e-9) then out[#out + 1] = n end
    end
    return out
  end
  if c.x_labeled_nums then axes.x_axis:add_numbers(labeled(c.x_labeled_nums), { font_size = 28 }) end
  if c.y_labeled_nums then
    axes.y_axis:add_numbers(labeled(c.y_labeled_nums), { font_size = 28, direction = M.LEFT })
  end
  if c.x_axis_label and c.x_axis_label ~= '' then
    local label = M.TexText(c.x_axis_label)
    label:next_to(axes.x_axis:get_right(), M.UR, M.SMALL_BUFF)
    label:shift_onto_screen(M.SMALL_BUFF)
    axes.x_axis_label_mob = label
    axes.x_axis:add(label)
  end
  if c.y_axis_label and c.y_axis_label ~= '' then
    local label = M.TexText(c.y_axis_label)
    label:next_to(axes.y_axis:get_top(), M.UR, M.SMALL_BUFF)
    label:shift_onto_screen(M.SMALL_BUFF)
    axes.y_axis_label_mob = label
    axes.y_axis:add(label)
  end
  axes.graph_config = c
  return axes
end

--- Where GraphScene labels a graph when no `x_val` is given: the rightmost
--- x whose point is below the top of the frame, here also with `mob` placed
--- there (towards `direction`) inside the frame, so `shift_onto_screen`
--- need not push the label onto the curve.
local function rightmost_on_screen(axes, graph, mob, direction, buff)
  local x0, x1 = graph.x_range[1], graph.x_range[2]
  local radii = I.frame_radii or { M.FRAME_WIDTH / 2, M.FRAME_HEIGHT / 2 }
  local edge = M.DEFAULT_MOBJECT_TO_EDGE_BUFF
  local first
  for i = 0, 99 do
    local x = x1 + (x0 - x1) * i / 99
    local point = axes:i2gp(x, graph)
    if point[2] < radii[2] then
      first = first or x
      mob:next_to(point, direction, buff)
      if mob:get_top()[2] <= radii[2] - edge and mob:get_right()[1] <= radii[1] - edge then return x end
    end
  end
  return first or x0
end

--- A label for `graph` (TeX, `label` 'f(x)' by default) beside its point
--- at `x_val` (the rightmost point inside the frame), towards `direction`
--- (UP + RIGHT), in the graph's colour, moved back inside the frame if it
--- sticks out.
function Axes:get_graph_label(graph, label, opts)
  opts = opts or {}
  local mob = type(label) == 'table' and label or M.Tex(label or 'f(x)')
  local direction, buff = opts.direction or M.UR, opts.buff or M.MED_SMALL_BUFF
  local x = opts.x_val or rightmost_on_screen(self, graph, mob, direction, buff)
  local point = self:i2gp(x, graph)
  mob:next_to(point, direction, buff)
  mob:set_color(opts.color or graph:get_color())
  -- GraphScene keeps the label on screen.
  return mob:shift_onto_screen()
end

--- The graph of `graph`'s derivative, by central differences.
function Axes:get_derivative_graph(graph, opts)
  opts = opts or {}
  local f, h = graph.underlying_function, opts.dx or 1e-4
  local o = { x_range = graph.x_range, color = opts.color or M.GREEN }
  for k, v in pairs(opts) do o[k] = v end
  return self:plot(function(x) return (f(x + h) - f(x - h)) / (2 * h) end, o)
end

local riemann = Axes.get_riemann_rectangles

--- Rectangles under `graph` of width `dx`, as GraphScene draws them:
--- `x_min`/`x_max` or `x_range`, colours from `start_color` (BLUE) to
--- `end_color` (GREEN) or `colors`, `stroke_width` (1), `fill_opacity`.
function Axes:get_riemann_rectangles(graph, opts)
  opts = opts or {}
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  if opts.x_min or opts.x_max then
    o.x_range = { opts.x_min or graph.x_range[1], opts.x_max or graph.x_range[2] }
  end
  if not opts.colors and (opts.start_color or opts.end_color) then
    o.colors = { opts.start_color or M.BLUE, opts.end_color or M.GREEN }
  end
  return riemann(self, graph, o)
end

--- A list of Riemann rectangle groups for `dx` halving `n_iterations`
--- times from `max_dx` (manim's get_riemann_rectangles_list), strokes
--- thinning with them.
function Axes:get_riemann_rectangles_list(graph, n_iterations, opts)
  opts = opts or {}
  local list = {}
  local max_dx = opts.max_dx or 0.5
  for n = 0, n_iterations - 1 do
    local o = {}
    for k, v in pairs(opts) do o[k] = v end
    o.dx = max_dx / 2 ^ n
    o.stroke_width = (opts.stroke_width or 1) / 2 ^ n
    list[#list + 1] = self:get_riemann_rectangles(graph, o)
  end
  return list
end
