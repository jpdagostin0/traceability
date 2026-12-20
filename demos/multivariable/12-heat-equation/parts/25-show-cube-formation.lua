-- ShowCubeFormation (_2019/diffyq/part2/staging.py): a point stretches into
-- a line, a square and a cube while the camera turns.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'From a point to a cube', 468, true)
  local function prism(w, h, d)
    return m.Prism({ dimensions = { math.max(w, 0.01), math.max(h, 0.01), math.max(d, 0.01) }, color = m.GREY,
      opacity = 1 })
  end
  scene:set_camera_orientation({ phi = 70 * C.DEG, theta = -145 * C.DEG, zoom = 0.9, focus = m.ORIGIN })
  scene:begin_ambient_camera_rotation(0.05)
  local cube = prism(0, 0, 0)
  scene:add(cube)
  for _, dims in ipairs({ { 4, 0, 0 }, { 4, 4, 0 }, { 4, 4, 4 } }) do
    scene:play(m.Transform(cube, prism(dims[1], dims[2], dims[3]), { run_time = 1.5 }))
  end
  scene:wait(2)
  scene:stop_ambient_camera_rotation()
end
