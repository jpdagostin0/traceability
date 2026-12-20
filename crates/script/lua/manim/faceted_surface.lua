-- Surfaces made of quad faces, as 2018 manim drew them (ParametricSurface,
-- Sphere): every face is a filled polygon submobject, so a scene can move,
-- recolour, project, rotate or space out the pieces one by one. Faces are
-- shaded in 3D by the way they face a light (manim's `shade_in_3d`).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, PI, TAU = math.sin, math.cos, math.pi, 2 * math.pi
local vec, rgb = I.vec, I.rgb

--- A surface `func(u, v) -> { x, y, z }` cut into `resolution = { nu, nv }`
--- (12, 24) quads over `u_range` and `v_range` (0..1 each). Face corners run
--- (u1, v1), (u2, v1), (u2, v2), (u1, v2), as manim's `get_anchors`. Faces
--- carry `u_index`, `v_index`, `u1`, `u2`, `v1`, `v2`; options
--- `checkerboard_colors` ({ BLUE_D, BLUE_E }; `false` for one colour),
--- `fill_color`, `fill_opacity` (1), `stroke_color` (LIGHT_GREY),
--- `stroke_width` (0.5), `shade_in_3d` (true).
function M.FacetedSurface(func, opts)
  opts = opts or {}
  local ur, vr = opts.u_range or { 0, 1 }, opts.v_range or { 0, 1 }
  local res = opts.resolution or { 12, 24 }
  local nu, nv = type(res) == 'number' and res or res[1], type(res) == 'number' and res or res[2]
  local colors = opts.checkerboard_colors
  if colors == nil then colors = { M.BLUE_D, M.BLUE_E } end
  local fill = opts.fill_color or opts.color
  local group = M.VGroup()
  local grid = {}
  for i = 0, nu do
    grid[i] = {}
    for j = 0, nv do
      local p = func(ur[1] + (ur[2] - ur[1]) * i / nu, vr[1] + (vr[2] - vr[1]) * j / nv)
      grid[i][j] = vec(p[1], p[2], p[3] or 0)
    end
  end
  for i = 0, nu - 1 do
    for j = 0, nv - 1 do
      local color = fill
      if colors and not fill then color = colors[(i + j) % #colors + 1] end
      local face = M.Polygon(grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1], {
        fill_color = color or M.BLUE_D, fill_opacity = opts.fill_opacity or opts.opacity or 1,
        stroke_color = opts.stroke_color or M.LIGHT_GREY, stroke_width = opts.stroke_width or 0.5,
      })
      face.shade_in_3d = opts.shade_in_3d ~= false
      face.u_index, face.v_index = i, j
      face.u1, face.u2 = ur[1] + (ur[2] - ur[1]) * i / nu, ur[1] + (ur[2] - ur[1]) * (i + 1) / nu
      face.v1, face.v2 = vr[1] + (vr[2] - vr[1]) * j / nv, vr[1] + (vr[2] - vr[1]) * (j + 1) / nv
      group:add(face)
    end
  end
  group.func, group.resolution = func, { nu, nv }
  group.u_range, group.v_range = { ur[1], ur[2] }, { vr[1], vr[2] }
  return group
end

--- The u and v values of the grid lines (manim's `get_u_values_and_v_values`).
function I.Mobject:get_u_values_and_v_values()
  local nu, nv = self.resolution[1], self.resolution[2]
  local us, vs = {}, {}
  for i = 0, nu do us[#us + 1] = self.u_range[1] + (self.u_range[2] - self.u_range[1]) * i / nu end
  for j = 0, nv do vs[#vs + 1] = self.v_range[1] + (self.v_range[2] - self.v_range[1]) * j / nv end
  return us, vs
end

--- Recolours the faces in a checkerboard of `colors` (manim's
--- `set_fill_by_checkerboard`).
function I.Mobject:set_fill_by_checkerboard(...)
  local colors = { ... }
  for _, face in ipairs(self.submobjects) do
    if face.u_index then face:set_fill(colors[(face.u_index + face.v_index) % #colors + 1]) end
  end
  return self
end

--- A sphere of quad faces (manim 2018's Sphere): `radius` (1), u the polar
--- angle from the north pole (+z), v the azimuth; `resolution` (12, 24).
--- Other options as `m.FacetedSurface`; `center` shifts it.
function M.FacetedSphere(opts)
  opts = opts or {}
  local r = opts.radius or 1
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  o.u_range = opts.u_range or { 0.001, PI - 0.001 }
  o.v_range = opts.v_range or { 0, TAU }
  local s = M.FacetedSurface(function(u, v)
    return { r * cos(v) * sin(u), r * sin(v) * sin(u), r * cos(u) }
  end, o)
  s.radius = r
  if opts.center then s:shift(opts.center) end
  return s
end

--- Marks every leaf to be shaded by the way it faces the light in 3D scenes
--- (manim's `set_shade_in_3d`).
function I.Mobject:set_shade_in_3d(on)
  for _, leaf in ipairs(self:family_leaves()) do leaf.shade_in_3d = on ~= false end
  I.touch(self)
  return self
end

--- The leaf's corner points as vectors (manim's `get_anchors`; polylines
--- have no handles). A group gives its leaves' anchors in order.
function I.Mobject:get_anchors()
  local out = {}
  for _, leaf in ipairs(self:family_leaves()) do
    local p = I.drawing and I.drawing.state_of(leaf) or leaf
    p = p and p.points or leaf.points
    for i = 1, #p, 3 do out[#out + 1] = vec(p[i], p[i + 1], p[i + 2]) end
  end
  return out
end
