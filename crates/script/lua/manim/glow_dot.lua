-- A dot with a soft glow around it (manimgl's GlowDot): a small bright core
-- inside rings of translucent dots that fade outwards.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I

--- A glowing dot at `point`: `opts.color` (YELLOW), `opts.radius` (0.25,
--- the glow's), `opts.glow_factor` (1, scales the glow's opacity) and
--- `opts.core_radius` (0.05). A group: `dot.core` is the bright centre.
function M.GlowDot(point, opts)
  -- `GlowDot({ color = ... })`: options without a point.
  if type(point) == 'table' and point[1] == nil and opts == nil then opts, point = point, nil end
  opts = opts or {}
  local p = I.tovec(point or M.ORIGIN)
  local color = opts.color or M.YELLOW
  local radius = opts.radius or 0.25
  local glow = opts.glow_factor or 1
  local g = M.VGroup()
  local layers = 6
  for k = layers, 1, -1 do
    local r = radius * k / layers
    g:add(M.Dot(p, { radius = r, color = color, fill_opacity = 0.12 * glow }))
  end
  local core = M.Dot(p, { radius = opts.core_radius or 0.05, color = color })
  g:add(core)
  g.core = core
  return g
end
