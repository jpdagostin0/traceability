-- GraphScene's moving secants: a secant slope group remembers its axes,
-- graph, x, dx and options, so `Scene:animate_secant_slope_group_change`
-- can slide it along the graph or change its dx, as manim's GraphScene
-- method of that name does.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local Axes, Scene = I.Axes, I.Scene

local get_group = Axes.get_secant_slope_group

--- The secant through the graph at `x` and `x + dx`, with its dx and dy
--- legs; it remembers `axes`, `graph`, `x`, `dx` and `config` for
--- `Scene:animate_secant_slope_group_change`.
function Axes:get_secant_slope_group(x, graph, opts)
  opts = opts or {}
  local group = get_group(self, x, graph, opts)
  group.axes, group.graph, group.x, group.dx, group.config = self, graph, x, opts.dx or 1, opts
  return group
end

--- The animation that moves a secant slope group (from
--- `get_secant_slope_group`) to `opts.target_x` and/or `opts.target_dx`,
--- rebuilding it at every frame; `opts.run_time` defaults to 3.
function Axes:secant_slope_group_change(group, opts)
  opts = opts or {}
  local x0, dx0 = group.x, group.dx
  local x1, dx1 = opts.target_x or x0, opts.target_dx or dx0
  local axes, graph, config = group.axes or self, group.graph, group.config or {}
  local function build(alpha)
    local o = {}
    for k, v in pairs(config) do o[k] = v end
    o.dx = dx0 + (dx1 - dx0) * alpha
    return get_group(axes, x0 + (x1 - x0) * alpha, graph, o)
  end
  group.x, group.dx = x1, dx1
  return M.UpdateFromAlphaFunc(group, function(g, alpha) g:become(build(alpha)) end,
    { run_time = opts.run_time or 3, rate_func = opts.rate_func })
end

--- manim's GraphScene method: plays `group` sliding to `opts.target_x`
--- and/or changing to `opts.target_dx` over `opts.run_time` (3), with
--- `opts.added_anims` alongside. A run time of 0 jumps there at once.
function Scene:animate_secant_slope_group_change(group, opts)
  opts = opts or {}
  local anim = (group.axes or Axes):secant_slope_group_change(group, opts)
  if opts.run_time == 0 then
    anim:_begin(self)
    anim:_finish(self)
    self:_checkpoint()
    return self
  end
  local anims = { anim }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  self:play(unpack(anims))
  return self
end
