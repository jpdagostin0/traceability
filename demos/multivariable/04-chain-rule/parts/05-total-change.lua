-- The total change (5:51-7:16): two things change f, and their changes
-- add: df = (partial f / partial x)(dx/dt) dt + (partial f / partial y)(dy/dt) dt,
-- each dx and dy written as the change dt caused. Dividing by dt gives the
-- multivariable chain rule, the same formula as at the start.
--
-- Adapted from 3Blue1Brown's "Multivariable chain rule intuition" (Khan
-- Academy); no 3b1b/videos scene, built from the captions in manim's style (see
-- parts/board.lua). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, b)
  scene:section('Two things change f', { source = 351 })
  scene:play(m.Indicate(b.dfx_arrow, { color = B.X_COLOR }), m.Indicate(b.dfy_arrow, { color = B.Y_COLOR }))
  scene:wait(3)
  scene:play(m.Indicate(b.df_arrow, { color = B.F_COLOR }), m.Indicate(b.df_label, { color = B.F_COLOR }))
  scene:wait(3)

  scene:section('The total change in f', { source = 361 })
  local row = B.row({
    { 'df', B.T_COLOR }, '=', { B.FX_TEX, B.P_COLOR }, { B.DXDT_TEX, B.D_COLOR }, { 'dt', B.T_COLOR },
    '+', { B.FY_TEX, B.P_COLOR }, { B.DYDT_TEX, B.D_COLOR }, { 'dt', B.T_COLOR },
  })
  row:move_to({ 0, -3.9, 0 })
  b.total_row = row
  scene:play(m.TransformFromCopy(b.df_label, row[1]), m.Write(row[2]))
  scene:wait(4)

  scene:section('Caused by dx, caused by dt', { source = 367 })
  scene:play(m.TransformFromCopy(b.fx_row[1], row[3]))
  local dx = m.Tex('dx', { font_size = 48, color = B.X_COLOR }):move_to(row[4])
  scene:play(m.TransformFromCopy(b.fx_row[2], dx))
  scene:wait(3)
  scene:play(m.Indicate(b.dx_row, { color = B.X_COLOR, scale_factor = 1.1 }))
  scene:play(m.ReplacementTransform(dx, row[4]), m.TransformFromCopy(b.dx_row[4], row[5]), { run_time = 1.5 })
  scene:wait(3)
  scene:play(m.Indicate(row[5], { color = B.T_COLOR }))
  scene:wait(2)

  scene:section('The other way: y', { source = 387 })
  scene:play(m.Write(row[6]))
  scene:play(m.TransformFromCopy(b.fy_row[1], row[7]))
  local dy = m.Tex('dy', { font_size = 48, color = B.Y_COLOR }):move_to(row[8])
  scene:play(m.TransformFromCopy(b.fy_row[2], dy))
  scene:wait(3)
  scene:section('A shift in y due to t', { source = 397 })
  scene:play(m.Indicate(b.dy_row, { color = B.Y_COLOR, scale_factor = 1.1 }))
  scene:play(m.ReplacementTransform(dy, row[8]), m.TransformFromCopy(b.dy_row[4], row[9]), { run_time = 1.5 })
  scene:wait(2)

  scene:section('dt, then dy, then df', { source = 407 })
  scene:play(m.Indicate(b.dt_arrow, { color = B.T_COLOR }))
  scene:play(m.Indicate(b.dy_arrow, { color = B.Y_COLOR }))
  scene:play(m.Indicate(b.dfy_arrow, { color = B.Y_COLOR }))
  scene:play(m.Indicate(b.df_arrow, { color = B.F_COLOR }), m.Indicate(row, { color = m.WHITE, scale_factor = 1.05 }))
  scene:wait(2)

  scene:section('Divide by dt', { source = 419 })
  local rule = B.row({
    { B.frac('df', 'dt'), B.T_COLOR }, '=', { B.FX_TEX, B.P_COLOR }, { B.DXDT_TEX, B.D_COLOR },
    '+', { B.FY_TEX, B.P_COLOR }, { B.DYDT_TEX, B.D_COLOR },
  })
  rule:move_to(row)
  scene:play(row[5]:animate():move_to(row[9]):set_opacity(0), { run_time = 1.5 })
  scene:remove(row[5])
  scene:play(row[9]:animate():move_to(rule[1]):shift(m.DOWN * 0.3), { run_time = 1.5 })
  scene:play(
    m.ReplacementTransform(m.VGroup(row[1], row[9]), rule[1]),
    m.ReplacementTransform(row[2], rule[2]), m.ReplacementTransform(row[3], rule[3]),
    m.ReplacementTransform(row[4], rule[4]), m.ReplacementTransform(row[6], rule[5]),
    m.ReplacementTransform(row[7], rule[6]), m.ReplacementTransform(row[8], rule[7]),
    { run_time = 1.5 }
  )
  b.rule = rule
  scene:wait(2)

  scene:section('The multivariable chain rule', { source = 429 })
  b.rule_box = m.SurroundingRectangle(rule, { color = m.YELLOW, buff = 0.15 })
  scene:play(m.Create(b.rule_box))
  scene:wait(1)
  scene:play(m.Indicate(b.formula, { color = m.YELLOW, scale_factor = 1.05 }))
  scene:wait(2)
end
