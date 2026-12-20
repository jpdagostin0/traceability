-- MapSphereOntoCylinder: the sphere becomes the cylinder around it, the
-- caps come off, the label unwraps into a 2 pi R by 2R rectangle.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local PI = math.pi

return function(scene)
  scene:section('Sphere onto cylinder', { source = 85 })
  scene:clear()
  scene:set_camera_orientation({ phi = 0, theta = -90 * DEG, zoom = 1, focus = m.ORIGIN })

  local sphere = C.get_sphere()
  local sphere_ghost = C.get_ghost_surface(sphere)
  sphere_ghost:set_stroke(nil, 0)
  local axes = C.get_axes()
  local cylinder = C.get_cylinder()
  cylinder:set_fill(nil, 0.75)
  local radius = C.R

  scene:add(axes, sphere_ghost, sphere)
  scene:wait()
  scene:begin_ambient_camera_rotation()
  scene:move_camera({ phi = C.DEFAULT_CAMERA.phi, theta = C.DEFAULT_CAMERA.theta, run_time = 2 })
  scene:wait(2)
  scene:play(m.ReplacementTransform(sphere, cylinder, { run_time = 3 }))
  scene:wait(3)

  -- Get rid of caps
  scene:section('The label of the cylinder', { source = 97 })
  local caps = m.VGroup()
  for _, z in ipairs({ -1, 1 }) do
    local cap = m.Circle({ radius = radius, stroke_width = 1, stroke_color = m.WHITE, fill_color = m.BLUE_D, fill_opacity = 1 })
    cap:shift(radius * z * m.OUT)
    caps:add(cap)
  end
  caps[1]:set_shade_in_3d(true)
  local label = m.TexText('Label')
  label:scale(1.5)
  label:move_to((radius + m.SMALL_BUFF) * m.RIGHT + m.OUT)

  scene:play(m.FadeIn(caps))
  scene:wait()
  scene:play(caps:animate():space_out_submobjects(2):fade(1))
  scene:remove(caps)
  scene:play(m.Write(label))
  scene:wait(2)
  scene:play(m.FadeOut(label))

  -- Unwrap
  scene:section('Unwrap the label', { source = 103 })
  local unwrapped_cylinder = C.get_unwrapped_cylinder()
  unwrapped_cylinder:set_fill(nil, 0.75)
  scene:play(m.ReplacementTransform(cylinder, unwrapped_cylinder, { run_time = 3 }))
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ phi = 90 * DEG, theta = -90 * DEG })

  -- Show dimensions
  scene:section('2 pi R by 2R', { source = 108 })
  local stroke_width = 5
  local top_line = m.Line(PI * radius * m.LEFT + radius * m.OUT, PI * radius * m.RIGHT + radius * m.OUT,
    { color = m.YELLOW, stroke_width = stroke_width })
  local side_line = m.Line(PI * radius * m.LEFT + radius * m.OUT, PI * radius * m.LEFT + radius * m.IN,
    { color = m.RED, stroke_width = stroke_width })
  local lines = m.VGroup(top_line, side_line)
  lines:shift(radius * m.DOWN + 0.02 * m.DOWN)
  local two_pi_R = m.Tex('2\\pi R'):scale(1.5)
  local two_R = m.Tex('2R'):scale(1.5)
  two_pi_R:move_to(top_line:get_center() + 0.6 * m.OUT)
  two_R:move_to(side_line:get_center() + 0.6 * m.LEFT)

  scene:play(m.Create(top_line), m.FadeIn(two_pi_R, { shift = 0.5 * m.OUT }))
  scene:wait()
  scene:play(m.Create(side_line), m.FadeIn(two_R, { shift = 0.5 * m.RIGHT }))
  scene:wait(8)
end
