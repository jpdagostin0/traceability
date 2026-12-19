-- Nudges (1:15-2:27): the derivative asks about a tiny nudge dt to t (drawn
-- sizable so it can be written into); it nudges the point in the xy plane,
-- and that nudge changes f by some df. The plane's nudge breaks into a
-- shift dx in the x direction and dy in the y direction.
--
-- Adapted from 3Blue1Brown's "Multivariable chain rule intuition" (Khan
-- Academy); no 3b1b/videos scene, built from the captions in manim's style (see
-- parts/board.lua). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, b)
  scene:section('What does the derivative mean?', { source = 75 })
  scene:play(m.FadeOut(b.long_arrow), m.FadeOut(b.long_label))
  scene:play(m.Indicate(b.formula[1], { color = B.F_COLOR }))
  scene:wait(3)

  scene:section('A nudge dt', { source = 86 })
  local up = m.vec(0, 0.3, 0)
  b.dt_arrow = m.Arrow(b.t_line:n2p(B.T0) + up, b.t_line:n2p(B.T0 + B.DT) + up,
    { buff = 0, color = B.T_COLOR, stroke_width = 4, tip_length = 0.18 })
  b.dt_label = m.Tex('dt', { font_size = 32, color = B.T_COLOR }):next_to(b.dt_arrow, m.UP, 0.08)
  scene:play(m.GrowArrow(b.dt_arrow), m.Write(b.dt_label))
  scene:wait(4)
  scene:play(b.dt_arrow:animate():scale(0.3, { about_point = b.dt_arrow:get_start() }), { run_time = 1.5 })
  scene:play(b.dt_arrow:animate():scale(1 / 0.3, { about_point = b.dt_arrow:get_start() }), { run_time = 1.5 })
  scene:wait(1)

  scene:section('It nudges the point in the plane', { source = 101 })
  local p0 = b.plane:c2p(B.X0, B.Y0)
  local p1 = b.plane:c2p(B.X0 + B.DX, B.Y0 + B.DY)
  b.nudge = m.Arrow(p0, p1, { buff = 0, color = m.WHITE, stroke_width = 4, tip_length = 0.18 })
  scene:play(m.TransformFromCopy(b.dt_arrow, b.nudge, { path_arc = -math.pi / 3, run_time = 1.5 }))
  scene:wait(3)
  scene:play(m.Indicate(b.nudge, { color = m.WHITE }))
  scene:wait(3)

  scene:section('and that changes f', { source = 113 })
  local f_up = m.vec(0, 0.3, 0)
  b.df_arrow = m.Arrow(b.f_line:n2p(B.F0) + f_up, b.f_line:n2p(B.F0 + B.DF_X + B.DF_Y) + f_up,
    { buff = 0, color = B.F_COLOR, stroke_width = 4, tip_length = 0.18 })
  b.df_label = m.Tex('df', { font_size = 32, color = B.F_COLOR }):next_to(b.df_arrow, m.UP, 0.08)
  scene:play(m.TransformFromCopy(b.nudge, b.df_arrow, { path_arc = -math.pi / 3, run_time = 1.5 }))
  scene:play(m.Write(b.df_label))
  scene:wait(4)
  scene:play(m.Indicate(b.f_arrow_label, { color = B.F_COLOR }))
  scene:wait(3)

  scene:section('dx and dy', { source = 130 })
  local corner = b.plane:c2p(B.X0 + B.DX, B.Y0)
  b.dx_arrow = m.Arrow(p0, corner, { buff = 0, color = B.X_COLOR, stroke_width = 4, tip_length = 0.15 })
  b.dy_arrow = m.Arrow(corner, p1, { buff = 0, color = B.Y_COLOR, stroke_width = 4, tip_length = 0.15 })
  b.dx_label = m.Tex('dx', { font_size = 28, color = B.X_COLOR }):next_to(b.dx_arrow, m.DOWN, 0.08)
  b.dy_label = m.Tex('dy', { font_size = 28, color = B.Y_COLOR }):next_to(b.dy_arrow, m.RIGHT, 0.08)
  scene:wait(2)
  scene:play(m.GrowArrow(b.dx_arrow), m.Write(b.dx_label))
  scene:wait(1)
  scene:play(m.GrowArrow(b.dy_arrow), m.Write(b.dy_label))
  scene:wait(3)
end
