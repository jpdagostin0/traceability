-- SurfaceMesh: manimgl's grid of u- and v-lines drawn on a surface.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, sqrt, min, max = math.floor, math.sqrt, math.min, math.max

--- The surface leaf's grid point (i, j) (fractional indices interpolate).
local function grid_point(s, i, j)
  local row = s.nu + 1
  local i0, j0 = floor(i), floor(j)
  local i1, j1 = min(i0 + 1, s.nu), min(j0 + 1, s.nv)
  local a, b = i - i0, j - j0
  local p = s.points
  local out = {}
  for k = 1, 3 do
    local p00 = p[3 * (j0 * row + i0) + k]
    local p10 = p[3 * (j0 * row + i1) + k]
    local p01 = p[3 * (j1 * row + i0) + k]
    local p11 = p[3 * (j1 * row + i1) + k]
    out[k] = (p00 * (1 - a) + p10 * a) * (1 - b) + (p01 * (1 - a) + p11 * a) * b
  end
  return out
end

--- Unit normal at grid point (i, j), from the neighbouring grid points, or
--- zero where the grid is degenerate (a pole, a cone tip).
local function grid_normal(s, i, j)
  local function d(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
  local h = 0.5
  local du = d(grid_point(s, min(i + h, s.nu), j), grid_point(s, max(i - h, 0), j))
  local dv = d(grid_point(s, i, min(j + h, s.nv)), grid_point(s, i, max(j - h, 0)))
  local n = { du[2] * dv[3] - du[3] * dv[2], du[3] * dv[1] - du[1] * dv[3], du[1] * dv[2] - du[2] * dv[1] }
  local len = sqrt(n[1] ^ 2 + n[2] ^ 2 + n[3] ^ 2)
  if len < 1e-12 then return { 0, 0, 0 } end
  return { n[1] / len, n[2] / len, n[3] / len }
end

--- The mesh of `surface` (manimgl's `SurfaceMesh`): for every surface in
--- its family, `resolution = { nu, nv }` (21, 11; a number sets both) lines
--- of constant u and of constant v at evenly spread (fractional, so
--- interpolated) grid indices, nudged `normal_nudge` (0.01) along the
--- normal so they don't z-fight with it. A VGroup: per surface, the
--- constant-u lines first. `stroke_color`/`color` (GREY_A), `stroke_width`
--- (1), `stroke_opacity` (1).
function M.SurfaceMesh(surface, opts)
  opts = opts or {}
  local res = opts.resolution or { 21, 11 }
  local part_nu = type(res) == 'number' and res or res[1]
  local part_nv = type(res) == 'number' and res or res[2]
  local nudge = opts.normal_nudge or 1e-2
  local style = {
    color = opts.stroke_color or opts.color or M.GREY_A,
    stroke_width = opts.stroke_width or 1,
    stroke_opacity = opts.stroke_opacity or 1,
  }
  local group = M.VGroup()
  local function line(s, fixed_u, index)
    local pts = {}
    local n = fixed_u and s.nv or s.nu
    for k = 0, n do
      local i, j
      if fixed_u then i, j = index, k else i, j = k, index end
      local p, nn = grid_point(s, i, j), grid_normal(s, i, j)
      pts[#pts + 1] = { p[1] + nudge * nn[1], p[2] + nudge * nn[2], p[3] + nudge * nn[3] }
    end
    return M.VMobject(pts, style)
  end
  for _, s in ipairs(surface:family_leaves()) do
    if s.kind == 'surface' then
      for k = 0, part_nu - 1 do
        group:add(line(s, true, part_nu > 1 and s.nu * k / (part_nu - 1) or 0))
      end
      for k = 0, part_nv - 1 do
        group:add(line(s, false, part_nv > 1 and s.nv * k / (part_nv - 1) or 0))
      end
    end
  end
  group.uv_surface = surface
  return group
end

I.surface_grid_point = grid_point
