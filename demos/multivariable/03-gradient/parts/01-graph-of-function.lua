-- The graph of f(x, y) = x^2 + y^2: a two-dimensional input plane and the
-- height above it as the output.
--
-- The video's graph scenes were animated outside 3b1b/videos (Grant drew on
-- a live 3D grapher for Khan Academy and wrote on a board beside it), so
-- this part is built from the video and its captions in manim style: the
-- blue checkerboard bowl, the grey input plane, yellow axes, and the
-- formula written in yellow in the top left corner.
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The graph of x^2 + y^2', { source = 0 })
  scene:clear()
  scene:set_camera_orientation(C.camera())
  local axes, labels = C.axes({ radius = 2.6, z_range = { -1, 5, 1 } })
  C.bowl = C.paraboloid()
  C.plane = C.input_plane()
  C.B = C.board()
  scene:play(m.Create(axes), m.FadeIn(labels), { run_time = 2 })
  scene:play(m.FadeIn(C.bowl), { run_time = 2 })
  scene:begin_ambient_camera_rotation(0.04)
  scene:wait(6)
  scene:play(m.Write(C.B.f), { run_time = 1.5 })
  scene:wait(2)

  -- Two-dimensional input: the xy plane; the output is the height above it.
  scene:section('Input plane, output height', { source = 16 })
  scene:play(m.FadeIn(C.plane))
  local p = { 1.2, -1.0 }
  local z = C.ZS * C.f(p[1], p[2])
  local in_dot = m.Dot({ p[1], p[2], 0.03 }, { color = m.YELLOW, radius = 0.09 })
  scene:play(m.GrowFromCenter(in_dot))
  scene:wait(2)
  local height = m.Line({ p[1], p[2], 0.03 }, { p[1], p[2], z }, { color = m.YELLOW, stroke_width = 5 })
  local out_dot = m.Dot({ p[1], p[2], z }, { color = m.YELLOW, radius = 0.09 })
  scene:play(m.Create(height))
  scene:play(m.GrowFromCenter(out_dot))
  scene:wait(2)
  scene:play(m.FadeOut(height), m.FadeOut(in_dot), m.FadeOut(out_dot))
  scene:stop_ambient_camera_rotation()
  scene:move_camera(C.camera({ run_time = 1 }))
end
