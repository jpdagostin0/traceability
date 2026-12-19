-- GraphScene's secant-slope tools (manimlib/scene/graph_scene.py, 2017):
-- a secant group with `dx`/`df` labels, `animate_secant_slope_group_change`
-- sliding it along the graph or shrinking its `dx`, and
-- `get_vertical_line_to_graph`.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local max, unpack = math.max, unpack or table.unpack
local Axes = I.Axes

local base_group = Axes.get_secant_slope_group

local function label_mob(label)
  if type(label) == 'table' then return label end
  return M.Tex(label)
end

--- The secant through the graph at `x` and `x + dx` with its legs
--- (`dx_line`, `df_line`, `secant_line`) and, with `opts.dx_label` and
--- `opts.df_label` (TeX), the labels `dx_label` under the dx leg and
--- `df_label` beside the df leg, scaled to fit the legs as GraphScene
--- does. The group remembers `x`, `dx`, `graph` and its options for
--- `animate_secant_slope_group_change`.
function Axes:get_secant_slope_group(x, graph, opts)
  opts = opts or {}
  local group = base_group(self, x, graph, opts)
  local dx = opts.dx or 1
  local labels = M.VGroup()
  if opts.dx_label then
    group.dx_label = label_mob(opts.dx_label)
    labels:add(group.dx_label)
    group:add(group.dx_label)
  end
  if opts.df_label then
    group.df_label = label_mob(opts.df_label)
    labels:add(group.df_label)
    group:add(group.df_label)
  end
  if #labels.submobjects > 0 then
    local max_width = max(0.8 * group.dx_line:get_width(), 1e-3)
    local max_height = max(0.8 * group.df_line:get_height(), 1e-3)
    if labels:get_width() > max_width then labels:set_width(max_width) end
    if labels:get_height() > max_height then labels:set_height(max_height) end
  end
  local sign = dx < 0 and -1 or 1
  if group.dx_label then
    group.dx_label:next_to(group.dx_line, M.DOWN * sign, group.dx_label:get_height() / 2)
    group.dx_label:set_color(group.dx_line:get_color())
  end
  if group.df_label then
    group.df_label:next_to(group.df_line, M.RIGHT * sign, group.df_label:get_height() / 2)
    group.df_label:set_color(group.df_line:get_color())
  end
  group.x, group.dx, group.graph, group.secant_config = x, dx, graph, opts
  return group
end

--- Plays the secant `group` (from `get_secant_slope_group`) moving to
--- `opts.target_x` and/or `opts.target_dx`, rebuilt every frame, over
--- `opts.run_time` (3; 0 jumps there without playing), with
--- `opts.added_anims` alongside and `opts.rate_func`.
function Axes:animate_secant_slope_group_change(scene, group, opts)
  opts = opts or {}
  local x0, dx0 = group.x, group.dx
  local x1, dx1 = opts.target_x or x0, opts.target_dx or dx0
  local axes, graph, config = self, group.graph, group.secant_config or {}
  local function at(alpha)
    local o = {}
    for k, v in pairs(config) do o[k] = v end
    o.dx = dx0 + (dx1 - dx0) * alpha
    return axes:get_secant_slope_group(x0 + (x1 - x0) * alpha, graph, o)
  end
  local run_time = opts.run_time or 3
  if run_time <= 0 then
    group:become(at(1))
  else
    local anims = { M.UpdateFromAlphaFunc(group, function(g, alpha) g:become(at(alpha)) end,
      { run_time = run_time, rate_func = opts.rate_func }) }
    for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
  end
  group.x, group.dx = x1, dx1
  return group
end

--- A line from the x axis up to the graph above `x` (`opts.color`,
--- `opts.stroke_width`, `opts.line_class` such as `m.DashedLine`).
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local cls = opts.line_class or M.Line
  return cls(self:c2p(x, 0), self:i2gp(x, graph), { color = opts.color or M.YELLOW,
    stroke_width = opts.stroke_width })
end
