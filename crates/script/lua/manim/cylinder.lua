-- Cylinders (manim's Cylinder surface) and setting a mobject's depth.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, TAU = math.sin, math.cos, 2 * math.pi

--- The side of a cylinder of `radius` (1) and `height` (2) about the z axis,
--- centred at the origin (manim's Cylinder, without caps). `color` (BLUE),
--- `opacity` (1), `resolution` ({ 2, 48 }: along the height, around).
function M.Cylinder(opts)
  opts = opts or {}
  local r, h = opts.radius or 1, opts.height or 2
  local res = opts.resolution or { 2, 48 }
  local s = M.Surface(function(u, v)
    return { r * cos(v), r * sin(v), u }
  end, { u_range = { -h / 2, h / 2 }, v_range = { 0, TAU }, resolution = res,
    color = opts.color or M.BLUE, opacity = opts.opacity })
  s.resolution = res
  return s
end

--- Scales the mobject so its extent along z is `depth` (`stretch`: along
--- z only), like `set_width`/`set_height`.
function I.Mobject:set_depth(depth, stretch)
  local d = self:get_depth()
  if d == 0 then return self end
  if stretch then return self:stretch(depth / d, 3) end
  return self:scale(depth / d)
end

function I.Mobject:match_depth(mob, stretch)
  return self:set_depth(mob:get_depth(), stretch)
end
