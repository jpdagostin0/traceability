-- IntroduceVectorField: dots become a field of arrows, fluid flows along
-- it, then it becomes the pull of gravity around the Earth and Moon, the
-- field around a magnet.
--
-- Changes: the Earth and Moon photos are drawn discs; the class ends with
-- fluid flow over the magnet's field, which the video cuts before.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function show_fluid_flow(scene, field, wait_time)
  local _, flow = D.stream(field.func, { line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth' })
  scene:add(flow)
  scene:play(field:animate():set_opacity(0.5))
  scene:wait(wait_time or 7)
  scene:play(field:animate():set_opacity(1), flow:fade_out())
  scene:remove(flow)
end

return function(scene, ctx)
  scene:section('Vector fields', { source = 7 })
  scene:clear()
  D.add_plane(scene)
  D.add_title(scene)

  -- points_to_vectors
  local field = m.VectorField(D.four_swirls_function, D.vector_field_config)
  local dots = m.VGroup()
  for _, v in ipairs(field.submobjects) do dots:add(m.Dot(v:get_start(), { radius = 0.05 })) end
  scene:play(m.LaggedStartMap(m.GrowFromCenter, dots, { run_time = 2 }))
  scene:wait()
  scene:play(m.FadeOut(dots, { run_time = 2, lag_ratio = 0.01 }),
    m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  scene:remove(dots)
  scene:add(field)
  scene:wait()

  scene:section('Fluid flow', { source = 13 })
  show_fluid_flow(scene, field)

  -- show_gravitational_force
  scene:section('Gravity', { source = 22 })
  local earth_center, moon_center = m.vec(3, 2, 0), m.vec(-3, -1, 0)
  local earth = D.earth(1):move_to(earth_center)
  local moon = D.moon(0.5):move_to(moon_center)
  local gravity_func = D.get_force_field_func({ { earth_center, -6 }, { moon_center, -1 } })
  local gravity_field = m.VectorField(gravity_func, D.vector_field_config)
  scene:add_foreground_mobjects(earth, moon)
  scene:play(m.GrowFromCenter(earth), m.GrowFromCenter(moon), m.Transform(field, gravity_field), { run_time = 2 })
  field.func = gravity_func
  scene:wait()

  -- show_magnetic_force
  scene:section('Magnetic field', { source = 25 })
  local magnetic_func = D.get_force_field_func({ { m.LEFT * 3, -1 }, { m.RIGHT * 3, 1 } })
  local magnetic_field = m.VectorField(magnetic_func, D.vector_field_config)
  local magnet = m.VGroup(
    m.Rectangle({ width = 3.5, height = 1, stroke_width = 0, fill_opacity = 1, fill_color = m.BLUE }),
    m.Rectangle({ width = 3.5, height = 1, stroke_width = 0, fill_opacity = 1, fill_color = m.RED }))
  magnet:arrange(m.RIGHT, 0)
  for _, cv in ipairs({ { 'S', m.LEFT }, { 'N', m.RIGHT } }) do
    local letter = m.TexText(cv[1])
    letter:next_to(magnet:get_critical_point(cv[2]), -cv[2], m.MED_LARGE_BUFF)
    magnet:add(letter)
  end
  scene:add_foreground_mobjects(magnet)
  scene:play(earth:animate():scale(0), moon:animate():scale(0), m.DrawBorderThenFill(magnet),
    m.Transform(field, magnetic_field), { run_time = 2 })
  scene:remove(earth, moon)
  field.func = magnetic_func

end
