-- ThinkingCritically, then RectangulatedSphere and SmoothSphere with
-- WriteNotEquals between them: a pondering pi creature grows sceptical;
-- a sphere of rectangles is not the sphere.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Thinking critically', { source = 556 })
  scene:clear()
  C.flat_camera(scene)
  local staging = m.PiCreatureScene(scene, { use_morty = false })
  scene:add(staging.pi_creature)
  staging:change_mode('pondering')
  scene:wait()
  staging:change_mode('hesitant', { look_at = 2 * m.UP })
  scene:wait()
  staging:change_mode('sassy')
  scene:wait()
  staging:change_mode('angry')
  scene:wait(1)

  scene:section('Rectangles only approximate', { source = 563 })
  scene:clear()
  scene:set_camera_orientation({ phi = C.DEFAULT_CAMERA.phi, theta = -90 * m.DEGREES, zoom = 0.9, focus = m.ORIGIN })
  local rectangulated = C.get_sphere({ resolution = { 10, 20 } })
  rectangulated:shift(3 * m.LEFT)
  local smooth = m.Sphere({ radius = C.R, color = m.BLUE_E, resolution = { 48, 24 } })
  smooth:shift(3 * m.RIGHT)
  local symbol = m.Tex('\\ne'):scale(2)
  symbol:fix_in_frame()
  scene:add(rectangulated, smooth)
  scene:play(m.FadeIn(rectangulated), m.FadeIn(smooth))
  scene:play(m.Write(symbol))
  scene:wait(2)
end
