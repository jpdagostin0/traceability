-- PureCylinderFlow with the DivergenceZeroCondition overlay: water flowing
-- past a disc, an incompressible flow, whose divergence is zero everywhere.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene, ctx)
  scene:section('Incompressible flow', { source = 251 })
  scene:clear()
  -- add_vector_field
  local field = m.VectorField(D.cylinder_flow_vector_field)
  for i = #field.submobjects, 1, -1 do
    local s = field.submobjects[i]:get_start()
    if s[1] * s[1] + s[2] * s[2] < 1 then table.remove(field.submobjects, i) end
  end
  field:set_opacity(0.75)
  scene:add_foreground_mobjects(field)
  -- begin_flow
  local lines = m.StreamLines(D.cylinder_flow_vector_field, {
    colors = { m.BLUE_E, m.BLUE_D, m.BLUE_C },
    start_points_generator_config = { delta_x = 0.45, delta_y = 0.45 }, virtual_time = 5,
  })
  for i = #lines.submobjects, 1, -1 do
    local p = lines.submobjects[i].points
    if p[1] * p[1] + p[2] * p[2] < 1 then table.remove(lines.submobjects, i) end
  end
  local flow = m.AnimatedStreamLines(lines, { warm_up = 3 })
  scene:add(flow)
  -- add_circle
  local circle = m.Circle({ radius = 1, stroke_color = m.YELLOW, fill_color = m.BLACK, fill_opacity = 1 })
  scene:add_foreground_mobjects(circle)

  -- DivergenceZeroCondition
  local title = m.TexText('For actual (incompressible) fluid flow:')
  title:to_edge(m.UP)
  local equation = m.Tex('\\text{div} \\, \\textbf{F} = 0 \\quad \\text{everywhere}')
  equation:next_to(title, m.DOWN)
  for _, mob in ipairs({ title, equation }) do
    mob:add_background_rectangle({ buff = m.MED_SMALL_BUFF / 2 })
    mob:set_z_index(200)
  end
  scene:wait(2)
  scene:play(m.FadeIn(title), m.FadeIn(equation))
  scene:wait(5)
  -- The video keeps the condition on screen over the airfoil (part 15).
  scene:wait(1)
  ctx.cylinder = { field = field, lines = lines, flow = flow, circle = circle }
  ctx.div_zero = { title, equation }
end
