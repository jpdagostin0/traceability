-- SurfaceMesh: grid lines drawn over a surface (manim's SurfaceMesh).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local vec, norm, cross, floor = I.vec, I.norm, I.cross, math.floor

local function grid_point(p, row, i, j)
  local k = 3 * (j * row + i)
  return vec(p[k + 1], p[k + 2], p[k + 3])
end

-- Unit normal at grid vertex (i, j) from its neighbours, or zero where the
-- grid is degenerate (a pole, a cone tip).
local function grid_normal(p, nu, nv, i, j)
  local row = nu + 1
  local i0, i1 = i > 0 and i - 1 or i, i < nu and i + 1 or i
  local j0, j1 = j > 0 and j - 1 or j, j < nv and j + 1 or j
  local du = grid_point(p, row, i1, j) - grid_point(p, row, i0, j)
  local dv = grid_point(p, row, i, j1) - grid_point(p, row, i, j0)
  local n = cross(du, dv)
  local len = norm(n)
  if len < 1e-12 then return vec(0, 0, 0) end
  return n / len
end

-- `count` grid indices spread evenly over 0..n.
local function spread(n, count)
  local out = {}
  if count <= 1 then return { 0 } end
  for k = 0, count - 1 do out[#out + 1] = floor(k * n / (count - 1) + 0.5) end
  return out
end

--- Lines of constant u and constant v over every surface in `surface`'s
--- family, `resolution = { nu, nv }` lines (default 21 x 11, manim's), lifted
--- `normal_nudge` (0.01) along the surface normal so they show on top.
--- Style: `stroke_color` (WHITE), `stroke_width` (1), `stroke_opacity` (1).
function M.SurfaceMesh(surface, opts)
  opts = opts or {}
  local res = opts.resolution or { 21, 11 }
  local count_u, count_v = type(res) == 'number' and res or res[1], type(res) == 'number' and res or res[2]
  local nudge = opts.normal_nudge or 1e-2
  local style = {
    color = opts.stroke_color or opts.color or M.WHITE,
    stroke_width = opts.stroke_width or 1,
    stroke_opacity = opts.stroke_opacity or 1,
  }
  local mesh = M.VGroup()
  for _, leaf in ipairs(surface:family_leaves()) do
    if leaf.kind == 'surface' then
      local p, nu, nv = leaf.points, leaf.nu, leaf.nv
      local row = nu + 1
      local function at(i, j)
        return grid_point(p, row, i, j) + grid_normal(p, nu, nv, i, j) * nudge
      end
      for _, i in ipairs(spread(nu, count_u)) do
        local pts = {}
        for j = 0, nv do pts[#pts + 1] = at(i, j) end
        mesh:add(M.VMobject(pts, style))
      end
      for _, j in ipairs(spread(nv, count_v)) do
        local pts = {}
        for i = 0, nu do pts[#pts + 1] = at(i, j) end
        mesh:add(M.VMobject(pts, style))
      end
    end
  end
  return mesh
end
