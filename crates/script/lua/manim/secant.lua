-- GraphScene's secant slope groups (the dx and df legs between two points
-- of a graph, their labels and the secant line through them) and their
-- animated change as dx shrinks, plus vertical lines up to a graph, as the
-- Essence of Calculus scenes use them (manimlib/scene/graph_scene.py, 2017).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local abs, unpack = math.abs, unpack or table.unpack
local Axes = I.Axes

local function sign(v) return v < 0 and -1 or 1 end

local function as_label(label)
  if label == nil then return nil end
  if type(label) == 'table' then return label:copy() end
  return M.Tex(label)
end

--- The secant slope group at `x` (GraphScene's `get_secant_slope_group`):
--- `dx_line` from the graph's point at `x` to `x + dx` at the same height,
--- `df_line` up (or down) to the graph, `secant_line` through both points
--- (`secant_line_length`, 10; left out with `include_secant_line = false`),
--- and with `dx_label`/`df_label` (TeX strings or mobjects) labels beside the
--- legs in their colours, no wider than 0.8 of dx_line and no taller than 0.8
--- of df_line. Options: `dx` (1), `dx_line_color` (GREEN), `df_line_color`
--- (RED), `secant_line_color` (GREEN). The group keeps `x`, `dx`, `graph`
--- and its options for `get_secant_slope_group_change`.
function Axes:get_secant_slope_group(x, graph, opts)
  opts = opts or {}
  local dx = opts.dx or 1
  local f = graph.underlying_function
  local p1, p2 = self:c2p(x, f(x)), self:c2p(x + dx, f(x + dx))
  local corner = self:c2p(x + dx, f(x))
  local group = M.VGroup()
  group.dx_line = M.Line(p1, corner, { color = opts.dx_line_color or M.GREEN })
  group.df_line = M.Line(corner, p2, { color = opts.df_line_color or M.RED })
  group:add(group.dx_line, group.df_line)

  local labels = M.VGroup()
  group.dx_label, group.df_label = as_label(opts.dx_label), as_label(opts.df_label)
  if group.dx_label then labels:add(group.dx_label) end
  if group.df_label then labels:add(group.df_label) end
  if labels:len() > 0 then
    local max_width = 0.8 * group.dx_line:get_width()
    local max_height = 0.8 * group.df_line:get_height()
    if labels:get_width() > max_width and max_width > 0 then labels:set_width(max_width) end
    if labels:get_height() > max_height and max_height > 0 then labels:set_height(max_height) end
  end
  if group.dx_label then
    group.dx_label:next_to(group.dx_line, M.DOWN * sign(dx), group.dx_label:get_height() / 2)
    group.dx_label:set_color(group.dx_line:get_color())
    group:add(group.dx_label)
  end
  if group.df_label then
    group.df_label:next_to(group.df_line, M.RIGHT * sign(dx), group.df_label:get_height() / 2)
    group.df_label:set_color(group.df_line:get_color())
    group:add(group.df_label)
  end

  if opts.include_secant_line ~= false then
    local d = p2 - p1
    local len = I.norm(d)
    local direction = len > 0 and d / len or M.RIGHT
    local length = opts.secant_line_length or 10
    local mid = len > 0 and (p1 + p2) / 2 or p1
    group.secant_line = M.Line(mid - direction * (length / 2), mid + direction * (length / 2),
      { color = opts.secant_line_color or M.GREEN })
    group:add(group.secant_line)
  end

  group.secant_x, group.secant_dx, group.secant_graph = x, dx, graph
  group.secant_opts = opts
  return group
end

--- An animation of `group` (from `get_secant_slope_group`) changing to
--- `opts.target_dx` and/or `opts.target_x` (GraphScene's
--- `animate_secant_slope_group_change`, as an animation to `play` with
--- others; `run_time` 3 and `rate_func` as for any animation). When it ends
--- the group's `secant_x` and `secant_dx` are the targets.
function Axes:get_secant_slope_group_change(group, opts)
  opts = opts or {}
  local axes = self
  local start_x, start_dx = group.secant_x, group.secant_dx
  local target_x = opts.target_x or start_x
  local target_dx = opts.target_dx or start_dx
  local graph, base = group.secant_graph, group.secant_opts
  local function build(alpha)
    local o = {}
    for k, v in pairs(base) do o[k] = v end
    o.dx = start_dx + (target_dx - start_dx) * alpha
    return axes:get_secant_slope_group(start_x + (target_x - start_x) * alpha, graph, o)
  end
  local a = M.UpdateFromAlphaFunc(group, function(g, alpha) g:become(build(alpha)) end,
    { run_time = opts.run_time or 3, rate_func = opts.rate_func })
  group.secant_x, group.secant_dx = target_x, target_dx
  return a
end

--- Plays `get_secant_slope_group_change` in `scene` with `opts.added_anims`
--- (GraphScene's `animate_secant_slope_group_change`).
function Axes:animate_secant_slope_group_change(scene, group, opts)
  opts = opts or {}
  local anims = { self:get_secant_slope_group_change(group, opts) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
  return self
end

--- A line from the x axis up to the graph above `x` (GraphScene's
--- `get_vertical_line_to_graph`): `opts.line_class` (`M.Line`, or
--- `M.DashedLine`), `color` (YELLOW), `stroke_width` (2).
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local make = opts.line_class or M.Line
  local f = graph.underlying_function
  local y = f(x)
  if abs(y) ~= abs(y) then y = 0 end
  return make(self:c2p(x, 0), self:c2p(x, y), { color = opts.color or M.YELLOW,
    stroke_width = opts.stroke_width or 2 })
end
