-- 3D mobjects: surfaces, spheres, 3D arrows and axes.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, PI, TAU = math.sin, math.cos, math.pi, 2 * math.pi
local rgb, new_mobject, range_of = I.rgb, I.new_mobject, I.range_of

--- A surface `(u, v) -> { x, y, z }` over `u_range` and `v_range`.
function M.Surface(f, opts)
  opts = opts or {}
  local u0, u1 = (opts.u_range or { 0, 1 })[1], (opts.u_range or { 0, 1 })[2]
  local v0, v1 = (opts.v_range or { 0, 1 })[1], (opts.v_range or { 0, 1 })[2]
  local res = opts.resolution or { 32, 32 }
  local nu, nv = type(res) == 'number' and res or res[1], type(res) == 'number' and res or res[2]
  local pts = {}
  for j = 0, nv do
    for i = 0, nu do
      local p = f(u0 + (u1 - u0) * i / nu, v0 + (v1 - v0) * j / nv)
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3] or 0
    end
  end
  local color = rgb(opts.color or opts.fill_color or M.BLUE_D)
  return new_mobject('surface', {
    points = pts, nu = nu, nv = nv,
    fill_color = color, stroke_color = color,
    fill_opacity = opts.opacity or opts.fill_opacity or 1,
    stroke_opacity = 1, stroke_width = 0,
  })
end
M.ParametricSurface = M.Surface


--- Colours every vertex `f(point)` (a colour), blended across the faces.
function I.Mobject:set_color_by_function(f)
  for _, leaf in ipairs(self:family_leaves()) do
    if leaf.kind == 'surface' then
      local colors, p = {}, leaf.points
      for i = 1, #p, 3 do colors[#colors + 1] = rgb(f(M.vec(p[i], p[i + 1], p[i + 2]))) end
      leaf.vertex_colors = colors
    end
  end
  I.touch(self)
  return self
end

--- Colours vertices by their coordinate along `axis` (3, z, by default) on
--- `axes`: `colorscale` is a list of colours spread over that axis's range,
--- or of `{ color, value }` pairs (manim's set_fill_by_value).
function I.Mobject:set_fill_by_value(axes, colorscale, axis)
  axis = axis or 3
  local stops = {}
  local range = ({ axes.x_range, axes.y_range, axes.z_range })[axis] or { 0, 1 }
  for i, entry in ipairs(colorscale) do
    if type(entry) == 'table' and getmetatable(entry) == nil and entry[2] and type(entry[2]) == 'number' and entry[3] == nil then
      stops[i] = { rgb(entry[1]), entry[2] }
    else
      local t = #colorscale > 1 and (i - 1) / (#colorscale - 1) or 0
      stops[i] = { rgb(entry), range[1] + (range[2] - range[1]) * t }
    end
  end
  return self:set_color_by_function(function(p)
    local value = select(axis, axes:p2c(p))
    if value <= stops[1][2] then return stops[1][1] end
    for i = 2, #stops do
      local a, b = stops[i - 1], stops[i]
      if value <= b[2] then return I.lerp_rgb(a[1], b[1], (value - a[2]) / (b[2] - a[2])) end
    end
    return stops[#stops][1]
  end)
end

function M.Sphere(opts)
  opts = opts or {}
  local r = opts.radius or 1
  local s = M.Surface(function(u, v)
    return { r * cos(u) * sin(v), r * sin(u) * sin(v), -r * cos(v) }
  end, { u_range = { 0, TAU }, v_range = { 0, PI }, resolution = opts.resolution or { 48, 24 },
    color = opts.color or M.BLUE, opacity = opts.opacity })
  if opts.center then s:shift(opts.center) end
  return s
end

--- An arrow in 3D, drawn as a tube with a cone tip.
function M.Arrow3D(start, end_, opts)
  opts = opts or {}
  opts.buff = opts.buff or 0
  local a = M.Arrow(start, end_, opts)
  a.tube = true
  return a
end

function M.Line3D(start, end_, opts)
  local l = M.Line(start, end_, opts)
  return l
end

--- x, y and z axes; z points up in 3D scenes.
function M.ThreeDAxes(opts)
  opts = opts or {}
  local axes = M.Axes(opts)
  local z0, z1, zs = range_of(opts.z_range, { -4, 4, 1 })
  local zl = opts.z_length or (z1 - z0)
  local z_axis = M.NumberLine({ x_range = { z0, z1, zs }, length = zl, include_tip = true,
    color = (opts.axis_config or {}).color })
  z_axis:rotate(-PI / 2, { axis = M.UP, about_point = M.ORIGIN })
  local o = axes:c2p(0, 0)
  z_axis:shift(o - z_axis:n2p(0))
  axes.z_axis = z_axis
  axes.z_range = { z0, z1, zs }
  axes:add(z_axis)
  return axes
end
