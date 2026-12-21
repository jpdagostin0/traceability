-- PlotVelocity's setup (chapter8.py) and the helpers shared by its
-- subclasses: the velocity v(t) = t(8 - t) on GraphScene axes, Riemann
-- rectangles refining the way GraphScene's transform_between_riemann_rects
-- does, and AreaIsDerivative's area up to a moving right end T.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

local V = {
  VELOCITY_COLOR = m.GREEN, TIME_COLOR = m.YELLOW, DISTANCE_COLOR = m.BLUE,
}

function V.v_func(t) return t * (8 - t) end
function V.s_func(t) return 4 * t * t - t * t * t / 3 end
function V.v_rate_func(t) return 4 * t - 4 * t * t end
function V.s_rate_func(t) return 3 * t * t - 2 * t * t * t end

--- PlotVelocity's CONFIG.
V.CONFIG = {
  x_min = -1, x_max = 9, x_axis_width = 9, x_tick_frequency = 1, x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8 },
  x_axis_label = '$t$', y_min = 0, y_max = 25, y_axis_height = 6, y_tick_frequency = 5,
  y_labeled_nums = { 5, 10, 15, 20, 25 }, y_axis_label = 'Velocity in $\\frac{\\text{meters}}{\\text{second}}$',
}

--- setup_axes with PlotVelocity's CONFIG overridden by `config`.
function V.axes(config)
  local c = {}
  for k, v in pairs(V.CONFIG) do c[k] = v end
  for k, v in pairs(config or {}) do c[k] = v end
  local axes = m.GraphAxes(c)
  axes.graph_origin = axes:c2p(0, 0)
  return axes
end

--- get_v_graph_and_label: the graph of v over [0, 8] and `v(t) = t(8-t)`.
function V.get_v_graph_and_label(axes)
  local graph = axes:get_graph(V.v_func, { x_range = { 0, 8 }, color = V.VELOCITY_COLOR })
  local label = m.Tex('v(t)', '=t(8-t)')
  label:set_color_by_tex('v(t)', V.VELOCITY_COLOR)
  label:next_to(graph:point_from_proportion(7 / 8), m.UR)
  return graph, label
end

--- Every rectangle of `rects` split in two halves, the right one empty
--- (align_family plus the fade of every other rectangle).
local function halves(rects)
  local out = m.VGroup()
  for _, rect in ipairs(rects.submobjects) do
    local x0, w = rect:get_left()[1], rect:get_width()
    local left = rect:copy():apply_points(function(x, y, z) return x0 + (x - x0) / 2, y, z end)
    local right = rect:copy():apply_points(function(x, y, z) return x0 + w / 2 + (x - x0) / 2, y, z end)
    right:set_fill(nil, 0)
    out:add(left, right)
  end
  return out
end

--- transform_between_riemann_rects: `rects` turns into `new_rects` (twice
--- as many) over 2 s, lagged. Returns the group now on screen.
function V.refine(scene, rects, new_rects, opts)
  opts = opts or {}
  local split = halves(rects)
  scene:remove(rects)
  scene:add(split)
  local anims = { m.Transform(split, new_rects, { run_time = opts.run_time or 2, lag_ratio = 0.5 }) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
  scene:remove(split)
  scene:add(new_rects)
  if opts.foreground then scene:add(unpack(opts.foreground)) end
  return new_rects
end

-- AreaIsDerivative's variable area.

local Area = {}
Area.__index = Area

--- The area state for `axes` and `graph`: `num_rects` (100) rectangles
--- of `area_opacity` (0.8), and the T label `variable_point_label`.
function V.area(scene, axes, graph, opts)
  opts = opts or {}
  return setmetatable({ scene = scene, axes = axes, graph = graph, foreground = {},
    num_rects = opts.num_rects or 100, area_opacity = opts.area_opacity or 0.8,
    variable_point_label = opts.variable_point_label or 'T', fill_colors = opts.colors }, Area)
end

--- get_area: rectangles under the graph from `t_min` to `t_max`.
function Area:get_area(t_min, t_max)
  local dx = math.max(t_max - t_min, 0.01) / self.num_rects
  return self.axes:get_riemann_rectangles(self.graph, { x_min = t_min, x_max = t_min + dx * self.num_rects,
    dx = dx, stroke_width = 0, fill_opacity = self.area_opacity, colors = self.fill_colors })
end

--- add_T_label: the triangle, T and the yellow line at `x_val`.
function Area:add_T_label(x_val, opts)
  opts = opts or {}
  local triangle = m.RegularPolygon({ n = 3, start_angle = math.pi / 2, stroke_width = 0, fill_color = m.WHITE,
    fill_opacity = 1 })
  triangle:set_height(m.MED_SMALL_BUFF)
  triangle:move_to(self.axes:c2p(x_val, 0), m.UP)
  local T_label = m.Tex(self.variable_point_label):next_to(triangle, m.DOWN)
  local v_line = self.axes:get_vertical_line_to_graph(x_val, self.graph, { color = m.YELLOW, stroke_width = 2 })
  self.T_label_group = m.VGroup(T_label, triangle)
  self.right_v_line = v_line
  if opts.run_time == 0 then
    self.scene:add(triangle, v_line, T_label)
  else
    self.scene:play(m.DrawBorderThenFill(triangle), m.Create(v_line), m.Write(T_label, { run_time = 1 }))
  end
  self.t_min, self.t_max = self.t_min or 0, x_val
end

--- change_area_bounds: the area, the line and T follow new bounds.
function Area:change_area_bounds(new_t_min, new_t_max, opts)
  opts = opts or {}
  local t0, t1 = self.t_min, self.t_max
  local n0, n1 = new_t_min or t0, new_t_max or t1
  local group = m.VGroup(self.area, self.right_v_line, self.T_label_group)
  local me = self
  local anims = { m.UpdateFromAlphaFunc(group, function(g, alpha)
    local t_min, t_max = t0 + (n0 - t0) * alpha, t1 + (n1 - t1) * alpha
    g[1]:become(me:get_area(t_min, t_max))
    g[2]:become(me.axes:get_vertical_line_to_graph(t_max, me.graph, { color = m.YELLOW, stroke_width = 2 }))
    g[3]:move_to(g[2]:get_bottom(), m.UP)
    g[3][1]:set_fill(nil, math.min(1, math.max(t_max, 0)))
  end, { run_time = opts.run_time or 1, rate_func = opts.rate_func }) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  self.scene:play(unpack(anims))
  if not (opts.rate_func == m.there_and_back) then self.t_min, self.t_max = n0, n1 end
  if #self.foreground > 0 then self.scene:add(unpack(self.foreground)) end
end

--- Where the 2017 Car.move_to(point) put a car: up and to the left of
--- `point` (its lower right corner on it). Returns the centre for `car`
--- (or for `group`, which carries the car) to move to.
function V.car_spot(car, point, group)
  local spot = point + (car:get_center() - car:get_corner(m.DR))
  if group then spot = spot + (group:get_center() - car:get_center()) end
  return spot
end

return V
