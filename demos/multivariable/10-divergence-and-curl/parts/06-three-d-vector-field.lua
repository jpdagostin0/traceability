-- ThreeDVectorField and ThreeDVectorFieldEquation: a vector field in three
-- dimensions, (x, y, z) -> (yz, xz, xy).
--
-- Change: the 3D field is an externally animated clip in the original;
-- here it is drawn as arrows on a 3D grid seen in a turning oblique
-- projection, beside the equation the original shows full height.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function field_func(x, y, z) return y * z, x * z, x * y end

return function(scene)
  scene:section('Three-dimensional fields', { source = 73 })
  scene:clear()
  local angle = m.ValueTracker(-0.6)
  local phi = 1.1
  local center = m.vec(-2, 0, 0)
  local function project(x, y, z, a)
    local c, s = math.cos(a), math.sin(a)
    local rx, ry = c * x - s * y, s * x + c * y
    return center + m.vec(rx, ry * math.cos(phi) + z * math.sin(phi), 0)
  end
  local field = m.always_redraw(function()
    local a = angle:get_value()
    local g = m.VGroup()
    local items = {}
    -- The video's (externally rendered) field fills the left two thirds of
    -- the frame with a dense lattice: 7^3 arrows here.
    for x = -3, 3 do
      for y = -3, 3 do
        for z = -3, 3 do
          local u, v, w = field_func(x / 2, y / 2, z / 2)
          local n = math.sqrt(u * u + v * v + w * w)
          if n > 1e-6 then
            local k = 0.55 * m.sigmoid(n) / n
            local p0 = project(0.95 * x, 0.95 * y, 0.95 * z, a)
            local p1 = project(0.95 * x + k * u, 0.95 * y + k * v, 0.95 * z + k * w, a)
            -- Depth for sorting: towards the viewer is -y after the turn.
            local c, s = math.cos(a), math.sin(a)
            items[#items + 1] = { depth = s * x + c * y, arrow = m.Arrow(p0, p1, { buff = 0, stroke_width = 3,
              tip_length = 0.15, max_tip_length_to_length_ratio = 0.35,
              color = m.color_by_magnitude(n, 0, 3, m.DEFAULT_SCALAR_FIELD_COLORS) }) }
          end
        end
      end
    end
    table.sort(items, function(p, q) return p.depth > q.depth end)
    for _, it in ipairs(items) do g:add(it.arrow) end
    return g
  end)
  local vector = m.Matrix({ { 'yz' }, { 'xz' }, { 'xy' } })
  vector:set_height(4)
  vector:move_to(m.vec(4.6, 0, 0))
  scene:add(field)
  scene:play(m.FadeIn(vector), m.ChangeValue(angle, -0.3, { run_time = 1, rate_func = m.linear }))
  scene:play(m.ChangeValue(angle, 1.1, { run_time = 11, rate_func = m.linear }))
end
