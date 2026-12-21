-- The picture (0:00-1:15): the chain rule from the last video; f takes the
-- xy plane to a number line of outputs, x(t) and y(t) take one number line t
-- into the plane, so t -> f is a single variable function with
-- multidimensional stuff in between.
--
-- Adapted from 3Blue1Brown's "Multivariable chain rule intuition" (Khan
-- Academy); no 3b1b/videos scene, built from the captions in manim's style (see
-- parts/board.lua). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, b)
  scene:section('The chain rule', { source = 0 })
  B.build(b)
  scene:play(m.Write(b.formula, { run_time = 3 }))
  scene:play(m.Create(b.formula_box), { run_time = 1 })
  scene:wait(1)
  scene:play(m.Indicate(b.formula[1], { color = B.F_COLOR }))
  scene:wait(2)

  scene:section('f takes the plane to a line', { source = 12 })
  scene:play(m.Indicate(b.formula[1], { color = B.F_COLOR }))
  scene:wait(3)
  scene:play(m.Create(b.plane, { run_time = 2, lag_ratio = 0.05 }), m.FadeIn(b.plane_label))
  scene:wait(1)
  scene:play(m.Create(b.f_line), m.Write(b.f_label))
  scene:play(m.Create(b.f_arrow), m.Write(b.f_arrow_label))
  scene:wait(4)
  scene:play(m.Indicate(b.f_label, { color = B.F_COLOR }))
  scene:wait(2)

  scene:section('t on its own line', { source = 34 })
  scene:play(m.Create(b.t_line), m.Write(b.t_label))
  scene:wait(3)
  scene:section('x(t) and y(t)', { source = 41 })
  scene:play(m.Create(b.xy_arrow), m.Write(b.xy_labels, { run_time = 2 }))
  scene:wait(2)
  scene:play(m.Create(b.path, { run_time = 2 }))
  scene:wait(1)

  scene:section('The same input t', { source = 49 })
  scene:play(m.GrowFromCenter(b.t_dot))
  scene:play(m.Indicate(b.xy_labels[1], { color = B.X_COLOR }), m.Indicate(b.xy_labels[2], { color = B.Y_COLOR }))
  scene:wait(2)
  scene:play(m.Indicate(b.t_dot))
  scene:wait(2)

  scene:section('Into the plane, then onto f', { source = 60 })
  scene:play(m.TransformFromCopy(b.t_dot, b.xy_dot, { path_arc = -math.pi / 3, run_time = 1.5 }))
  scene:wait(1)
  scene:play(m.TransformFromCopy(b.xy_dot, b.f_dot, { path_arc = -math.pi / 3, run_time = 1.5 }))
  scene:wait(1)

  scene:section('A single variable function', { source = 66 })
  b.long_arrow = m.CurvedArrow(b.t_line:get_left() + m.vec(-0.2, 0, 0), b.f_line:get_left() + m.vec(-0.2, 0, 0),
    { angle = math.pi / 2, color = B.LINE_COLOR, stroke_width = 3, tip_length = 0.2 })
  b.long_label = m.Tex('f(x(t), y(t))', { font_size = 36, color = B.F_COLOR }):next_to(b.long_arrow, m.LEFT, 0.1)
  scene:play(m.Create(b.long_arrow, { run_time = 1.5 }), m.Write(b.long_label))
  scene:wait(2)
  scene:play(m.Indicate(b.plane, { color = m.WHITE, scale_factor = 1.05 }))
  scene:wait(2)
end
