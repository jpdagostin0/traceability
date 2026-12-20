-- PreviewTwoMethods: "Two proofs", two thumbnails, the camera zooming into
-- each. The thumbnails are stills of the two proofs (images): titled cards
-- stand in for them.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Two proofs', { source = 51 })
  scene:clear()
  C.flat_camera(scene)

  local thumbnails = m.VGroup(
    m.ImageMobject('SphereSurfaceProof1', { caption = 'Sphere $\\rightarrow$ cylinder', aspect = 16 / 9 }),
    m.ImageMobject('SphereSurfaceProof2', { caption = 'Sphere $\\rightarrow$ shadow', aspect = 16 / 9 })
  )
  for _, thumbnail in ipairs(thumbnails.submobjects) do
    thumbnail:set_width(m.FRAME_WIDTH / 2 - 1)
    thumbnail.frame:set_stroke(m.WHITE, 5)
  end
  thumbnails:arrange(m.RIGHT, m.LARGE_BUFF)

  local title = m.TexText('Two proofs')
  title:scale(2)
  title:to_edge(m.UP)

  scene:add(title)
  for _, thumbnail in ipairs(thumbnails.submobjects) do
    scene:play(m.FadeInFromDown(thumbnail))
  end
  scene:wait()
  for _, thumbnail in ipairs(thumbnails.submobjects) do
    -- frame.replace(thumbnail): the frame's width becomes the thumbnail's.
    scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, focus = thumbnail:get_center(),
      zoom = m.FRAME_WIDTH / thumbnail:get_width(), run_time = 2 })
    scene:wait()
    scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, focus = m.ORIGIN, zoom = 1, run_time = 2 })
  end
  scene:wait(18)
  scene:play(m.FadeOut(thumbnails), m.FadeOut(title))
end
