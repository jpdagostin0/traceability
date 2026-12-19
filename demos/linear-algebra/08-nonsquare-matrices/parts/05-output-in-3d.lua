-- OutputIn3dWords and OutputIn3d: the plane's grid lands on a plane through
-- the origin of space, its lines still parallel and evenly spaced. OutputIn3d
-- is not in footnote2.py (a 3D render made outside it); this part redraws it
-- from the narration with the video's 3x2 example matrix.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Output in 3d', { source = 50 })
  scene:clear()
  C.flat(scene)
  local words = m.TexText('Output in 3d')
  words:scale(1.5)
  scene:play(m.Write(words))
  scene:wait()

  scene:section('Grid lines stay parallel and evenly spaced', { source = 53 })
  scene:clear()
  C.space(scene)
  local axes = C.axes(5)
  local grid = C.grid(2)
  local basis = C.basis(false)
  local origin = m.Dot(m.ORIGIN, { color = m.YELLOW, radius = 0.1 })
  scene:add(axes)
  scene:play(m.FadeIn(grid), m.FadeIn(basis))
  scene:begin_ambient_camera_rotation(0.08)
  scene:play(m.ApplyMatrix(C.M32_3D, grid), m.ApplyMatrix(C.M32_3D, basis), { run_time = 3 })
  scene:play(m.FadeIn(origin))
  scene:play(m.Indicate(origin, { color = m.YELLOW }))
  scene:wait(0.5)
  scene:stop_ambient_camera_rotation()
end
