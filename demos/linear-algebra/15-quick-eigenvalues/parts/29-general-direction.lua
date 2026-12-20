-- GeneralDirection: a spin observation along a general direction (a, b, c),
-- a unit vector.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'A general direction (a, b, c)', 583)
  scene:set_camera_orientation({ phi = 70 * m.DEGREES, theta = (-30 - 90) * m.DEGREES, zoom = 1.4,
    focus = { 0, 0, 0.5 } })
  scene:begin_ambient_camera_rotation(0.01)
  local axes = m.ThreeDAxes({ x_range = { -2, 2, 1 }, y_range = { -2, 2, 1 }, z_range = { -4, 4, 1 },
    x_length = 4, y_length = 4, z_length = 6 })
  axes:set_stroke(nil, 1)
  scene:add(axes)
  local vect = axes:c2p(2, 2, 2)
  local vector = m.Arrow3D(m.ORIGIN, vect, { color = m.YELLOW })
  local label = m.Matrix({ { 'a' }, { 'b' }, { 'c' } }, { v_buff = 0.6 })
  label:get_entries():set_color(m.YELLOW)
  label:rotate(89 * m.DEGREES, { axis = m.RIGHT })
  label:next_to(vect, m.RIGHT)
  local sphere = m.Sphere({ radius = 0.5, color = m.BLUE_E, opacity = 1, resolution = { 24, 12 } })
  local mesh = C.sphere_mesh(0.51, vect, m.BLUE, 16, 8)
  scene:play(m.GrowArrow(vector), m.FadeIn(sphere), m.Write(mesh))
  scene:play(m.Write(label), m.Rotate(mesh, 0.75, { axis = vect, about_point = m.ORIGIN, rate_func = m.linear }))
  scene:play(m.Rotate(mesh, 0.75 * 4, { axis = vect, about_point = m.ORIGIN, run_time = 4, rate_func = m.linear }))
  scene:play(vector:animate():scale(0.5, { about_point = m.ORIGIN }), label:animate():shift(vect * -0.5),
    m.Rotate(mesh, 0.75, { axis = vect, about_point = m.ORIGIN, rate_func = m.linear }))
  scene:play(m.Rotate(mesh, 0.75 * 4, { axis = vect, about_point = m.ORIGIN, run_time = 4, rate_func = m.linear }))
  scene:stop_ambient_camera_rotation()
end
