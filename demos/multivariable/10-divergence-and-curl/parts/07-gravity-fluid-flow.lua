-- GravityFluidFlow and TotallyToScale: the pull of gravity around the
-- Earth and Moon read as a fluid flow ("totally drawn to scale").
--
-- Change: the Earth and Moon photos are drawn discs.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Gravity as a fluid flow', { source = 86 })
  scene:clear()
  -- show_gravitational_force
  local earth_center, moon_center = m.vec(3, 2, 0), m.vec(-3, -1, 0)
  local earth = D.earth(1):move_to(earth_center)
  local moon = D.moon(0.5):move_to(moon_center)
  local gravity_func = D.get_force_field_func({ { earth_center, -6 }, { moon_center, -1 } })
  local gravity_field = m.VectorField(gravity_func, D.vector_field_config)
  scene:add_foreground_mobjects(earth, moon)
  -- The original transforms a field of zero vectors into it: the arrows grow.
  local field = gravity_field
  scene:play(m.GrowFromCenter(earth), m.GrowFromCenter(moon),
    m.LaggedStartMap(m.GrowArrow, field, { lag_ratio = 0 }), { run_time = 2 })
  scene:wait()

  -- TotallyToScale, an overlay
  local words = m.TexText("Totally drawn to scale. \\\\ Don't even worry about it.")
  words:set_width(m.FRAME_WIDTH - 1)
  words:add_background_rectangle()
  words:set_z_index(200)
  scene:play(m.FadeIn(words))
  scene:wait()
  scene:play(m.FadeOut(words))

  -- show_fluid_flow
  scene:section('What would the flow look like?', { source = 96 })
  local _, flow = D.stream(gravity_func, { line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth' })
  scene:add(flow)
  scene:play(field:animate():set_opacity(0.5))
  scene:wait(7)
  scene:play(field:animate():set_opacity(1), flow:fade_out())
  scene:remove(flow)
end
