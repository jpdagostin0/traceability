-- PureAirfoilFlow: the same flow carried through the Joukowsky map
-- z + 1/z, so the disc becomes a wing and the flow streams around it.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local SHIFT = { -0.1, 0.2 }
local SCALE = math.sqrt((1 + 0.1) ^ 2 + 0.2 ^ 2)

-- modify_flow: scale, shift, then the Joukowsky map.
local function modify(x, y, z)
  local w = D.joukowsky_map({ SCALE * x + SHIFT[1], SCALE * y + SHIFT[2] })
  return w[1], w[2], z
end

return function(scene, ctx)
  scene:section('Flow around a wing', { source = 262 })
  scene:clear()
  local field = m.VectorField(D.airfoil_flow_vector_field, { delta_y = 0.33 })
  for i = #field.submobjects, 1, -1 do
    local s = field.submobjects[i]:get_start()
    local z = D.inverse_joukowsky_map({ s[1], s[2] })
    local dx, dy = z[1] - SHIFT[1], z[2] - SHIFT[2]
    if dx * dx + dy * dy < SCALE * SCALE then table.remove(field.submobjects, i) end
  end
  field:set_opacity(0.75)
  scene:add_foreground_mobjects(field)
  local lines = m.StreamLines(D.cylinder_flow_vector_field, {
    colors = { m.BLUE_E, m.BLUE_D, m.BLUE_C },
    start_points_generator_config = { delta_x = 0.45, delta_y = 0.45 }, virtual_time = 5,
  })
  for i = #lines.submobjects, 1, -1 do
    local p = lines.submobjects[i].points
    if p[1] * p[1] + p[2] * p[2] < 1 then table.remove(lines.submobjects, i) end
  end
  lines:apply_points(modify)
  scene:add(m.AnimatedStreamLines(lines, { warm_up = 3 }))
  local wing = m.Circle({ radius = 1, stroke_color = m.YELLOW, fill_color = m.BLACK, fill_opacity = 1 })
  wing:apply_points(modify)
  scene:add_foreground_mobjects(wing)
  if ctx.div_zero then scene:add_foreground_mobjects(ctx.div_zero[1], ctx.div_zero[2]) end
  scene:wait(5)
end
