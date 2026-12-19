-- ScalingNumerically: 2 times (3, 1) is (6, 2): scaling multiplies every
-- coordinate.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Scaling, numerically', { source = 472 })
  scene:clear()
  local two_dot, equals = m.Tex('2\\cdot'), m.Tex('=')
  scene:add_axes()
  local v = scene:add_vector({ 3, 1 })
  local v_coords = scene:vector_to_coords(v, { clean_up = false })
  scene:play(v_coords:animate():to_edge(m.UP))
  two_dot:next_to(v_coords, m.LEFT)
  equals:next_to(v_coords, m.RIGHT)
  local two_v = scene:add_vector({ 6, 2 }, { animate = false })
  scene:remove(two_v)
  scene:play(m.Transform(v:copy(), two_v), m.Write(two_dot, { run_time = 1 }))
  local two_v_coords = scene:vector_to_coords(two_v, { clean_up = false })
  scene:play(two_v_coords:animate():next_to(equals, m.RIGHT), m.Write(equals, { run_time = 1 }))
  scene:wait(2)

  local e, e2 = v_coords:get_mob_matrix(), two_v_coords:get_mob_matrix()
  local x, y = e[1][1], e[2][1]
  local two_v_elems = m.VGroup(e2[1][1], e2[2][1])
  local x_sym, y_sym = m.Tex('x', { color = m.X_COLOR }), m.Tex('y', { color = m.Y_COLOR })
  local two_x_sym, two_y_sym = m.Tex('2x', { color = m.X_COLOR }), m.Tex('2y', { color = m.Y_COLOR })
  local syms = { x_sym, y_sym, two_x_sym, two_y_sym }
  for i, sym in ipairs(syms) do
    sym:scale(m.VECTOR_LABEL_SCALE_FACTOR)
    sym:move_to(({ x, y, e2[1][1], e2[2][1] })[i])
  end
  scene:play(m.Transform(x, x_sym), m.Transform(y, y_sym), m.FadeOut(two_v_elems))
  scene:wait()
  scene:play(m.Transform(m.VGroup(two_dot:copy(), x:copy()), two_x_sym),
    m.Transform(m.VGroup(two_dot:copy(), y:copy()), two_y_sym))
  scene:wait(2)
end
