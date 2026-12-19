-- dx and dy come from dt (2:27-4:16): dx is the change caused by dt, and
-- the derivative dx/dt is the ratio of their sizes, so dx = (dx/dt) dt; the
-- same for dy. Treating Leibniz's notation as fractions (the dt's cancel)
-- is a helpful mnemonic and the scaffolding of the formal argument, not
-- something mathematicians shake their heads at.
--
-- Adapted from 3Blue1Brown's "Multivariable chain rule intuition" (Khan
-- Academy); no 3b1b/videos scene, built from the captions in manim's style (see
-- parts/board.lua). The sceptical mathematician is a pi creature stand-in.
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, b)
  scene:section('Caused by dt', { source = 147 })
  scene:play(m.Indicate(b.dx_label, { color = B.X_COLOR }), m.Indicate(b.dy_label, { color = B.Y_COLOR }))
  scene:wait(2)
  scene:play(m.Indicate(b.dt_label, { color = B.T_COLOR }))
  scene:wait(2)

  scene:section('dx = (dx/dt) dt', { source = 155 })
  b.dx_row = B.row({ { 'dx', B.X_COLOR }, '=', { B.DXDT_TEX, B.X_COLOR }, { 'dt', B.T_COLOR } })
  b.dx_row:move_to({ -3, -0.6, 0 })
  scene:play(m.TransformFromCopy(b.dx_label, b.dx_row[1]), m.Write(b.dx_row[2]))
  scene:wait(1)
  scene:play(m.TransformFromCopy(b.dt_label, b.dx_row[4]))
  scene:wait(2)
  scene:play(m.Write(b.dx_row[3], { run_time = 1.5 }))
  scene:wait(3)
  local box = m.SurroundingRectangle(b.dx_row[3], { color = B.X_COLOR, buff = 0.08 })
  scene:play(m.Create(box))
  scene:play(m.Indicate(b.dt_arrow, { color = B.T_COLOR }), m.Indicate(b.dx_arrow, { color = B.X_COLOR }))
  scene:wait(2)
  scene:play(m.FadeOut(box))

  scene:section('Cancel the dts', { source = 177 })
  local slashes = m.VGroup(B.slash(b.dx_row[3], 'lower'), B.slash(b.dx_row[4]))
  scene:play(m.Create(slashes, { lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.FadeOut(slashes))
  scene:play(m.Indicate(b.dx_row[3], { color = B.X_COLOR }))
  scene:wait(3)

  scene:section('dy = (dy/dt) dt', { source = 190 })
  b.dy_row = B.row({ { 'dy', B.Y_COLOR }, '=', { B.DYDT_TEX, B.Y_COLOR }, { 'dt', B.T_COLOR } })
  b.dy_row:move_to({ 3, -0.6, 0 })
  scene:play(m.TransformFromCopy(b.dy_label, b.dy_row[1]), m.Write(b.dy_row[2]))
  scene:wait(3)
  scene:play(m.TransformFromCopy(b.dt_label, b.dy_row[4]))
  scene:wait(2)
  scene:play(m.Write(b.dy_row[3], { run_time = 1.5 }))
  scene:wait(3)
  scene:play(m.Indicate(b.dt_arrow, { color = B.T_COLOR }), m.Indicate(b.dy_arrow, { color = B.Y_COLOR }))
  scene:wait(2)

  scene:section('Like fractions', { source = 210 })
  local y_slashes = m.VGroup(B.slash(b.dy_row[3], 'lower'), B.slash(b.dy_row[4]))
  scene:play(m.Create(y_slashes, { lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.FadeOut(y_slashes))
  scene:wait(3)

  scene:section('Mathematicians shaking their heads?', { source = 219 })
  local mathematician = m.Mortimer({ height = 1.8 }):move_to({ 4.2, -3.6, 0 })
  local student = m.Randolph({ height = 1.8 }):move_to({ -4.2, -3.6, 0 })
  student:look_at(b.dx_row)
  scene:play(m.FadeIn(mathematician), m.FadeIn(student))
  scene:play(mathematician:animate():change('sassy', b.dy_row))
  scene:play(mathematician:animate():shift(m.RIGHT * 0.15), { rate_func = m.wiggle, run_time = 1.5 })
  scene:play(m.Blink(student))
  scene:wait(1)

  scene:section('A helpful mnemonic', { source = 226 })
  local mnemonic = m.TexText('A useful mnemonic', { font_size = 30 }):move_to({ 0, -2.6, 0 })
  scene:play(m.Write(mnemonic))
  scene:wait(2)
  scene:play(student:animate():change('pondering', mnemonic))
  scene:wait(2)

  scene:section('The formal argument comes later', { source = 233 })
  local screen = m.ScreenRectangle({ height = 1.4 }):move_to({ 0, -4.1, 0 })
  local screen_label = m.TexText('Formal argument: a later video', { font_size = 24 }):next_to(screen, m.UP, 0.1)
  scene:play(m.FadeOut(mnemonic), m.Create(screen), m.Write(screen_label))
  scene:wait(5)
  scene:play(student:animate():look_at(screen), mathematician:animate():look_at(screen))
  scene:wait(5)
  scene:play(m.Indicate(b.dx_row[3], { color = B.X_COLOR }), m.Indicate(b.dy_row[3], { color = B.Y_COLOR }))
  scene:wait(3)

  scene:section('A fine thing to do', { source = 249 })
  scene:play(mathematician:animate():change('happy', b.dx_row), student:animate():change('happy', b.dx_row))
  scene:play(m.Blink(mathematician))
  scene:wait(2)
  scene:play(m.FadeOut(m.VGroup(mathematician, student, screen, screen_label)))
end
