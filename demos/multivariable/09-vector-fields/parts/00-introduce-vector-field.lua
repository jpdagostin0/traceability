-- IntroduceVectorField: a field of arrows grows out of a grid of dots,
-- fluid flows along it, then it becomes the field around a magnet.
--
-- Adapted from 3Blue1Brown's _2018/div_curl.py (github.com/3b1b/videos),
-- whose scenes Grant reused around the Khan Academy video. CC BY-NC-SA 4.0,
-- see demos/LICENSE.
--
-- Changes: the stream lines (AnimatedStreamLines) are drawn as a grid of
-- small dots carried by the flow (PhaseFlow), and the gravity step (photos
-- of the Earth and Moon) is left out; the video's opening names fluid flow
-- and electrodynamics only.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Introduce vector fields', { source = 0 })
  scene:clear()
  D.add_plane(scene)
  D.add_title(scene)

  -- points_to_vectors
  local field = m.VectorField(D.four_swirls_function, D.vector_field_config)
  local dots = m.VGroup()
  for _, v in ipairs(field.submobjects) do dots:add(m.Dot(v:get_start(), { radius = 0.05 })) end
  scene:play(m.LaggedStartMap(m.GrowFromCenter, dots, { run_time = 2 }))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeOut, dots, { run_time = 2 }),
    m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  scene:remove(dots)
  scene:add(field)
  scene:wait()

  -- show_fluid_flow
  scene:section('Fluid flow', { source = 8 })
  local stream = m.VGroup()
  for x = -7.25, 7.25, 0.5 do
    for y = -3.75, 3.75, 0.5 do
      stream:add(m.Dot(m.vec(x, y, 0), { radius = 0.035, color = m.WHITE }))
    end
  end
  scene:play(field:animate():set_opacity(0.5), m.FadeIn(stream))
  scene:play(m.PhaseFlow(D.four_swirls_function, stream, { apply_to_centers = true, virtual_time = 2, run_time = 3 }))
  scene:play(field:animate():set_opacity(1), m.FadeOut(stream))

  -- show_magnetic_force
  scene:section('Electrodynamics', { source = 13 })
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
  scene:play(m.DrawBorderThenFill(magnet), m.Transform(field, magnetic_field), { run_time = 2 })
  field.func = magnetic_func
end
