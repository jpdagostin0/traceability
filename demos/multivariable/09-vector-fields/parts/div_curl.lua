-- Helpers shared by the parts ported from "Divergence and curl"
-- (_2018/div_curl.py): its field functions and the IntroduceVectorField
-- staging (plane, title).
--
-- Adapted from 3Blue1Brown's _2018/div_curl.py (github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local D = {}

--- four_swirls_function: 0.05 (y^3 - 4y, x^3 - 16x).
function D.four_swirls_function(p)
  local x, y = p[1], p[2]
  return m.vec(0.05 * (y ^ 3 - 4 * y), 0.05 * (x ^ 3 - 16 * x), 0)
end

--- get_force_field_func: inverse-square pulls (strength < 0) or pushes
--- toward each { center, strength }, softened inside `radius` (0.5).
function D.get_force_field_func(pairs_, radius)
  radius = radius or 0.5
  return function(p)
    local rx, ry = 0, 0
    for _, cs in ipairs(pairs_) do
      local c, strength = cs[1], cs[2]
      local tx, ty = c[1] - p[1], c[2] - p[2]
      local n = math.sqrt(tx * tx + ty * ty)
      if n > 0 then
        local k = n < radius and 1 / radius ^ 3 or 1 / n ^ 3
        rx, ry = rx - strength * tx * k, ry - strength * ty * k
      end
    end
    return m.vec(rx, ry, 0)
  end
end

--- IntroduceVectorField.add_plane: a NumberPlane with coordinates.
function D.add_plane(scene)
  local plane = m.NumberPlane()
  plane:add_coordinates()
  scene:add(plane)
  return plane
end

--- IntroduceVectorField.add_title: "Vector field" on an opaque backing.
function D.add_title(scene)
  local title = m.TexText('Vector field')
  title:scale(1.5)
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  title:add_background_rectangle({ opacity = 1, buff = m.SMALL_BUFF })
  scene:add_foreground_mobjects(title)
  return title
end

-- IntroduceVectorField.CONFIG.vector_field_config.
D.vector_field_config = { delta_x = 0.5, delta_y = 0.5 }

return D
