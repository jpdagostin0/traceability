-- Partial derivatives (4:16-5:51): a nudge dx changes f by about
-- (partial f / partial x) dx, which is what the partial derivative means;
-- that is the change in f due to dx. It is not the only change: dy moves f
-- by (partial f / partial y) dy too.
--
-- Adapted from 3Blue1Brown's "Multivariable chain rule intuition" (Khan
-- Academy); no 3b1b/videos scene, built from the captions in manim's style (see
-- parts/board.lua). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, b)
  scene:section('What dx and dy are', { source = 256 })
  scene:play(m.Indicate(b.dx_row, { color = B.X_COLOR, scale_factor = 1.1 }),
    m.Indicate(b.dy_row, { color = B.Y_COLOR, scale_factor = 1.1 }))
  scene:wait(2)

  scene:section('How much does dx change f?', { source = 261 })
  scene:play(m.Indicate(b.dx_arrow, { color = B.X_COLOR }), m.Indicate(b.dx_label, { color = B.X_COLOR }))
  scene:wait(1)
  scene:play(m.Indicate(b.f_label, { color = B.F_COLOR }))
  scene:wait(3)

  scene:section('The partial derivative', { source = 272 })
  b.fx_row = B.row({ { B.FX_TEX, B.P_COLOR }, { 'dx', B.X_COLOR } })
  b.fx_row:move_to({ -2.8, 0.15, 0 })
  scene:play(m.TransformFromCopy(b.dx_label, b.fx_row[2]))
  scene:wait(1)
  scene:play(m.Write(b.fx_row[1], { run_time = 1.5 }))
  scene:wait(3)
  local down = m.vec(0, -0.3, 0)
  b.dfx_arrow = m.Arrow(b.f_line:n2p(B.F0) + down, b.f_line:n2p(B.F0 + B.DF_X) + down,
    { buff = 0, color = B.X_COLOR, stroke_width = 4, tip_length = 0.15 })
  scene:play(m.TransformFromCopy(b.dx_arrow, b.dfx_arrow, { path_arc = -math.pi / 3, run_time = 1.5 }))
  scene:wait(3)

  scene:section('The ratio of the nudges', { source = 285 })
  local box = m.SurroundingRectangle(b.fx_row[1], { color = m.TEAL, buff = 0.08 })
  scene:play(m.Create(box))
  scene:wait(3)
  local slashes = m.VGroup(B.slash(b.fx_row[1], 'lower'), B.slash(b.fx_row[2]))
  scene:play(m.Create(slashes, { lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.FadeOut(slashes))
  scene:wait(3)
  scene:play(m.FadeOut(box))
  scene:wait(3)

  scene:section('The change in f due to dx', { source = 304 })
  b.fx_brace = m.Brace(b.fx_row, m.DOWN, { color = m.GREY_A })
  b.fx_brace_label = m.TexText('change in $f$ due to $dx$', { font_size = 30, color = B.X_COLOR }):next_to(b.fx_brace, m.DOWN, 0.08)
  scene:play(m.GrowFromCenter(b.fx_brace), m.Write(b.fx_brace_label))
  scene:play(m.Indicate(b.dfx_arrow, { color = B.X_COLOR }))
  scene:wait(4)

  scene:section('Not the only change', { source = 316 })
  scene:play(m.Indicate(b.dy_arrow, { color = B.Y_COLOR }), m.Indicate(b.dy_label, { color = B.Y_COLOR }))
  scene:wait(3)
  scene:section('The change in f due to dy', { source = 321 })
  b.fy_row = B.row({ { B.FY_TEX, B.P_COLOR }, { 'dy', B.Y_COLOR } })
  b.fy_row:move_to({ -2.8, -1.95, 0 })
  b.fy_brace = m.Brace(b.fy_row, m.DOWN, { color = m.GREY_A })
  b.fy_brace_label = m.TexText('change in $f$ due to $dy$', { font_size = 30, color = B.Y_COLOR }):next_to(b.fy_brace, m.DOWN, 0.08)
  scene:play(m.GrowFromCenter(b.fy_brace), m.Write(b.fy_brace_label))
  scene:wait(2)
  scene:play(m.TransformFromCopy(b.dy_label, b.fy_row[2]))
  scene:wait(3)

  scene:section('Proportional to dy', { source = 333 })
  b.dfy_arrow = m.Arrow(b.f_line:n2p(B.F0 + B.DF_X) + down, b.f_line:n2p(B.F0 + B.DF_X + B.DF_Y) + down,
    { buff = 0, color = B.Y_COLOR, stroke_width = 4, tip_length = 0.15 })
  scene:play(m.TransformFromCopy(b.dy_arrow, b.dfy_arrow, { path_arc = -math.pi / 3, run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.Write(b.fy_row[1], { run_time = 1.5 }))
  scene:wait(4)
  scene:play(m.Indicate(b.fy_row[1]))
  scene:wait(3)
end
