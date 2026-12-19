-- DeduceResultWithGeneralCoordinates: (x, y) lands on x (1, -2) + y (3, 0)
-- = (1x + 3y, -2x + 0y).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('General coordinates', { source = 338 })
  scene:clear()
  local i_hat_to = m.Tex('\\hat{\\imath} \\rightarrow')
  local j_hat_to = m.Tex('\\hat{\\jmath} \\rightarrow')
  local i_coords = m.Matrix({ 1, -2 })
  local j_coords = m.Matrix({ 3, 0 })
  i_coords:next_to(i_hat_to, m.RIGHT, 0.1)
  j_coords:next_to(j_hat_to, m.RIGHT, 0.1)
  local i_group = m.VGroup(i_hat_to, i_coords)
  local j_group = m.VGroup(j_hat_to, j_coords)
  i_group:set_color(m.X_COLOR)
  j_group:set_color(m.Y_COLOR)
  i_group:next_to(m.ORIGIN, m.LEFT, 1):to_edge(m.UP)
  j_group:next_to(m.ORIGIN, m.RIGHT, 1):to_edge(m.UP)

  local vect = m.Matrix({ 'x', 'y' })
  local entries = vect:get_mob_matrix()
  local x, y = entries[1][1], entries[2][1]
  m.VGroup(x, y):set_color(m.YELLOW)
  local rto, equals, plus = m.Tex('\\rightarrow'), m.Tex('='), m.Tex('+')
  local row1 = m.Tex('1', 'x', '+', '3', 'y')
  local row2 = m.Tex('-2', 'x', '+', '0', 'y')
  for _, row in ipairs({ row1, row2 }) do
    row[1]:set_color(m.X_COLOR)
    row[2]:set_color(m.YELLOW)
    row[4]:set_color(m.Y_COLOR)
    row[5]:set_color(m.YELLOW)
  end
  local result = m.MobjectMatrix({ { row1 }, { row2 } })
  local vect_group = m.VGroup(vect, rto, x:copy(), i_coords:copy(), plus, y:copy(), j_coords:copy(), equals, result)
  vect_group:arrange(m.RIGHT, 0.1)

  scene:add(i_group, j_group)
  for k, mob in ipairs(vect_group.submobjects) do
    if k == 3 then scene:section('x times where i-hat lands', { source = 342 }) end
    if k == 6 then scene:section('y times where j-hat lands', { source = 347 }) end
    if k == 8 then scene:section('(1x + 3y, -2x + 0y)', { source = 351 }) end
    scene:play(m.Write(mob))
  end
  scene:wait()
end
