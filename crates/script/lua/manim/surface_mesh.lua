-- Mesh lines drawn over a surface (manim's SurfaceMesh).

local shared = require 'manim.shared'
local M = shared.M
local floor = math.floor

--- Grid lines over a `m.Surface`: `resolution` ({ 21, 21 }) lines of
--- constant u and of constant v, following the surface's own samples.
--- `stroke_color` (WHITE), `stroke_width` (1), `stroke_opacity` (1).
function M.SurfaceMesh(surface, opts)
  opts = opts or {}
  local res = opts.resolution or { 21, 21 }
  local style = {
    color = opts.stroke_color or opts.color or M.WHITE,
    stroke_width = opts.stroke_width or 1,
    stroke_opacity = opts.stroke_opacity or 1,
    fill_opacity = 0,
  }
  local mesh = M.VGroup()
  for _, leaf in ipairs(surface:family_leaves()) do
    if leaf.kind == 'surface' then
      local p, nu, nv = leaf.points, leaf.nu, leaf.nv
      local function at(i, j)
        local k = 3 * (j * (nu + 1) + i)
        return { p[k + 1], p[k + 2], p[k + 3] }
      end
      for a = 0, res[1] - 1 do
        local i = floor(a * nu / math.max(1, res[1] - 1) + 0.5)
        local pts = {}
        for j = 0, nv do pts[#pts + 1] = at(i, j) end
        mesh:add(M.VMobject(pts, style))
      end
      for b = 0, res[2] - 1 do
        local j = floor(b * nv / math.max(1, res[2] - 1) + 0.5)
        local pts = {}
        for i = 0, nu do pts[#pts + 1] = at(i, j) end
        mesh:add(M.VMobject(pts, style))
      end
    end
  end
  return mesh
end
