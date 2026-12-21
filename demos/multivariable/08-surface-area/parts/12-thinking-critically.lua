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
  -- The video keeps the sceptical creature in the lower left corner, over
  -- RectangulatedSphere and SmoothSphere placed upper right.
  local randy = staging.pi_creature
  scene:clear()
  randy:fix_in_frame()
  randy:set_height(2.6)
  randy:to_corner(m.DL, 0.3)
  scene:set_camera_orientation({ phi = C.DEFAULT_CAMERA.phi, theta = -90 * m.DEGREES, zoom = 0.9, focus = m.ORIGIN })
  local rectangulated = C.get_sphere({ resolution = { 10, 20 } })
  rectangulated:shift(2.4 * m.LEFT + 1.2 * m.OUT)
  local smooth = m.Sphere({ radius = C.R, color = m.BLUE_E, resolution = { 48, 24 } })
  smooth:shift(3.6 * m.RIGHT + 1.2 * m.OUT)
  local symbol = m.Tex('\\ne'):scale(2)
  symbol:move_to({ 0.5, 1.1, 0 })
  symbol:fix_in_frame()
  scene:add(rectangulated, smooth, randy)
  scene:play(m.FadeIn(rectangulated), m.FadeIn(smooth))
  scene:play(m.Write(symbol))
  scene:wait(2)
end
