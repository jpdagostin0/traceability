-- Box solids made of flat faces (manim's Cube and Prism), for 2D scenes
-- that turn them a little in 3D (a wall seen nearly face on).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local vec, rgb = I.vec, I.rgb

-- The faces of a unit box: outward normal and two edge directions, back
-- face first and front face last, so a front view draws them in order.
local FACES = {
  { n = { 0, 0, -1 }, u = { 1, 0, 0 }, v = { 0, 1, 0 }, shade = 0.45 },
  { n = { 0, -1, 0 }, u = { 1, 0, 0 }, v = { 0, 0, 1 }, shade = 0.5 },
  { n = { -1, 0, 0 }, u = { 0, 1, 0 }, v = { 0, 0, 1 }, shade = 0.65 },
  { n = { 1, 0, 0 }, u = { 0, 1, 0 }, v = { 0, 0, 1 }, shade = 0.65 },
  { n = { 0, 1, 0 }, u = { 1, 0, 0 }, v = { 0, 0, 1 }, shade = 0.85 },
  { n = { 0, 0, 1 }, u = { 1, 0, 0 }, v = { 0, 1, 0 }, shade = 1 },
}

--- A box `dimensions = { width, height, depth }` ({ 3, 2, 1 }) centred at
--- the origin: a group of six square faces (`faces`), back to front, each
--- shaded by the way it faces (front brightest, as a light from the viewer
--- and above would show it). `fill_color` (BLUE), `fill_opacity` (0.75),
--- `stroke_color`/`stroke_width` (BLACK, 0.5).
function M.Prism(opts)
  opts = opts or {}
  local d = opts.dimensions or { 3, 2, 1 }
  local half = vec(d[1] / 2, d[2] / 2, d[3] / 2)
  local color = rgb(opts.fill_color or opts.color or M.BLUE)
  local faces = M.VGroup()
  for _, f in ipairs(FACES) do
    local n, u, v = vec(unpack(f.n)), vec(unpack(f.u)), vec(unpack(f.v))
    local center = vec(n[1] * half[1], n[2] * half[2], n[3] * half[3])
    local du = vec(u[1] * half[1], u[2] * half[2], u[3] * half[3])
    local dv = vec(v[1] * half[1], v[2] * half[2], v[3] * half[3])
    local shade = { color[1] * f.shade, color[2] * f.shade, color[3] * f.shade }
    faces:add(M.Polygon(center + du + dv, center - du + dv, center - du - dv, center + du - dv, {
      fill_color = shade, fill_opacity = opts.fill_opacity or 0.75,
      stroke_color = opts.stroke_color or M.BLACK, stroke_width = opts.stroke_width or 0.5,
    }))
  end
  faces.faces = faces
  return faces
end

--- Reorders the submobjects (a solid's faces) by the depth of their centres,
--- farthest from a front view first, so drawing them in order paints the
--- near faces over the far ones. Call it after turning the solid.
function I.Mobject:sort_faces_back_to_front()
  local z = {}
  for _, sub in ipairs(self.submobjects) do z[sub] = sub:get_center()[3] end
  table.sort(self.submobjects, function(a, b) return z[a] < z[b] end)
  I.touch(self)
  return self
end

--- A cube of side `side_length` (2), as `m.Prism`.
function M.Cube(opts)
  opts = opts or {}
  local s = opts.side_length or 2
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  o.dimensions = { s, s, s }
  return M.Prism(o)
end
