-- GraphScene's secant slope groups in full: the dx and df legs with their
-- labels (shrunk to fit as the legs shrink), and the animation that slides
-- and narrows a group along its graph (manim's
-- `animate_secant_slope_group_change`).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local Axes = I.Axes

local base = Axes.get_secant_slope_group

--- A label for a leg: TeX text (or a mobject) no larger than 80% of the
--- leg's `size`, beside it towards `direction`.
local function leg_label(label, line, direction, size, color)
  local mob = type(label) == 'table' and label or M.Tex(label)
  if color then mob:set_color(color) end
  local max_size = 0.8 * size
  if direction == M.DOWN then
    if mob:get_width() > max_size and max_size > 0 then mob:set_width(max_size) end
  elseif mob:get_height() > max_size and max_size > 0 then
    mob:set_height(max_size)
  end
  mob:next_to(line, direction, M.SMALL_BUFF)
  return mob
end

--- The secant through the graph at `x` and `x + dx` with its legs
--- (`dx_line`, `df_line`, `secant_line`), as GraphScene builds it: options
--- `dx` (1), `dx_line_color`, `df_line_color`, `secant_line_color`,
--- `secant_line_length` (10), `include_secant_line` (true), and `dx_label`
--- / `df_label` (TeX) for labels under the dx leg and right of the df leg
--- (`group.dx_label`, `group.df_label`), never larger than the legs.
function Axes:get_secant_slope_group(x, graph, opts)
  opts = opts or {}
  local group = base(self, x, graph, opts)
  if opts.include_secant_line == false then
    group:remove(group.secant_line)
  end
  local dx = opts.dx or 1
  local f = graph.underlying_function
  local p1, p2 = self:c2p(x, f(x)), self:c2p(x + dx, f(x + dx))
  if opts.dx_label then
    group.dx_label = leg_label(opts.dx_label, group.dx_line, M.DOWN, math.abs(p2[1] - p1[1]),
      group.dx_line:get_color())
    group:add(group.dx_label)
  end
  if opts.df_label then
    group.df_label = leg_label(opts.df_label, group.df_line, M.RIGHT, math.abs(p2[2] - p1[2]),
      group.df_line:get_color())
    group:add(group.df_label)
  end
  group.secant_axes, group.secant_graph, group.secant_x, group.secant_dx = self, graph, x, dx
  group.secant_opts = opts
  return group
end

--- The group sliding to `target_x` and/or narrowing to `target_dx` along
--- its graph, rebuilt every frame (manim's `animate_secant_slope_group_change`,
--- 3 seconds by default; other options go to the animation). The group's
--- parts are whatever `get_secant_slope_group` gave it; afterwards it
--- remembers its new x and dx.
function M.SecantSlopeGroupChange(group, opts)
  opts = opts or {}
  local axes, graph = group.secant_axes, group.secant_graph
  if not axes then error('not a secant slope group (use axes:get_secant_slope_group)', 2) end
  local x0, dx0 = group.secant_x, group.secant_dx
  local x1, dx1 = opts.target_x or x0, opts.target_dx or dx0
  local build_opts = {}
  for k, v in pairs(group.secant_opts) do build_opts[k] = v end
  local anim_opts = { run_time = opts.run_time or 3, rate_func = opts.rate_func }
  local a = M.UpdateFromAlphaFunc(group, function(mob, alpha)
    local o = {}
    for k, v in pairs(build_opts) do o[k] = v end
    o.dx = dx0 + (dx1 - dx0) * alpha
    mob:become(axes:get_secant_slope_group(x0 + (x1 - x0) * alpha, graph, o))
  end, anim_opts)
  group.secant_x, group.secant_dx = x1, dx1
  return a
end

--- `M.SecantSlopeGroupChange` as an axes method (GraphScene's name).
function Axes:animate_secant_slope_group_change(group, opts)
  return M.SecantSlopeGroupChange(group, opts)
end

