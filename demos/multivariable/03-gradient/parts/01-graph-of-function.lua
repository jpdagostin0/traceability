-- The graph of f(x, y) = x^2 + y^2: a two-dimensional input plane and the
-- height above it as the output.
--
-- The video's graph scenes were animated outside 3b1b/videos (Grant drew on
-- a live 3D grapher for Khan Academy), so this part is built from the
-- captions in the same manim style.
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The graph of x^2 + y^2', { source = 0 })
  scene:clear()
  scene:set_camera_orientation(C.GRAPH_CAMERA)
  local axes, labels = C.axes()
  local surface = C.paraboloid()
  local title = C.hud(m.TexText('Gradient and graphs', { font_size = 40 }))
  scene:play(m.Write(title), m.Create(axes), m.FadeIn(labels), { run_time = 2 })
  scene:play(m.FadeIn(surface), { run_time = 2 })
  scene:begin_ambient_camera_rotation(0.06)
  scene:wait(4)

  local func = m.Tex('f(', 'x', ',', 'y', ')', '=', 'x^', '2', '+', 'y^', '2', { font_size = 44 })
  func[2]:set_color(C.X_COLOR)
  func[7]:set_color(C.X_COLOR)
  func[4]:set_color(C.Y_COLOR)
  func[10]:set_color(C.Y_COLOR)
  C.hud(func)
  scene:wait(2)
  scene:play(m.FadeOut(title), m.Write(func), { run_time = 1.5 })
  scene:wait(2)

  -- Two-dimensional input: the xy plane.
  scene:section('Input plane, output height', { source = 16 })
  local plane = m.Surface(function(u, v) return { u, v, 0 } end, {
    u_range = { -3, 3 }, v_range = { -3, 3 }, resolution = { 2, 2 }, color = m.GREY_D, opacity = 0.35,
  })
  local input_label = C.hud(m.Text('input: a point $(x, y)$', { font_size = 34 }), m.DOWN, 0.5)
  scene:play(m.FadeIn(plane), m.Write(input_label))
  local p = { 1.2, -1.0 }
  local z = C.ZS * C.f(p[1], p[2])
  local in_dot = m.Dot({ p[1], p[2], 0 }, { color = m.YELLOW, radius = 0.09 })
  scene:play(m.GrowFromCenter(in_dot))
  scene:wait(2)

  -- One-dimensional output: the height of the graph above that point.
  local height = m.Line({ p[1], p[2], 0 }, { p[1], p[2], z }, { color = m.YELLOW, stroke_width = 5 })
  local out_dot = m.Dot({ p[1], p[2], z }, { color = m.YELLOW, radius = 0.09 })
  local output_label = C.hud(m.Text('output: the height $f(x, y)$', { font_size = 34 }), m.DOWN, 0.5)
  scene:play(m.Create(height), m.ReplacementTransform(input_label, output_label))
  scene:play(m.GrowFromCenter(out_dot))
  scene:wait(2)
  scene:play(m.FadeOut(plane), m.FadeOut(output_label), m.FadeOut(height), m.FadeOut(in_dot), m.FadeOut(out_dot))
  scene:stop_ambient_camera_rotation()
end
