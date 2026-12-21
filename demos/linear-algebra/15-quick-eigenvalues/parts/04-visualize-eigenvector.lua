-- VisualizeEigenvector: [[3, 1], [0, 2]] stretches the vector (-1, 1) by 2
-- and keeps it on its span (shown inside RecapWrapper's "Quick review").
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'An eigenvector is only scaled', 23)
  local plane = m.NumberPlane({ faded_line_ratio = 0, background_line_style = { stroke_width = 3 } })
  local faint_plane = m.NumberPlane({ faded_line_ratio = 0 })
  faint_plane:set_stroke(m.GREY, 1, 0.5)
  local vector = m.Vector(plane:c2p(-1, 1), { color = m.YELLOW })
  local array = m.IntegerMatrix({ { -1 }, { 1 } }, { v_buff = 0.9 })
  array:scale(0.7)
  array:set_color(m.YELLOW)
  array:add_background_rectangle()
  array:generate_target()
  array:next_to(vector:get_end(), m.LEFT)
  array.target:next_to(vector:get_end() * 2, m.LEFT)
  local two_times = m.Tex('2 \\cdot')
  two_times:add_background_rectangle()
  two_times:next_to(array.target, m.LEFT)
  local span_line = m.Line(vector:get_end() * -4, vector:get_end() * 4, { color = m.YELLOW_E, stroke_width = 1 })

  local matrix = { { 3, 1 }, { 0, 2 } }
  local mat_mob = m.IntegerMatrix(matrix)
  mat_mob:set_x(4):to_edge(m.UP)
  mat_mob:set_column_colors(m.GREEN, m.RED)
  mat_mob:add_background_rectangle()

  local bases = m.VGroup(m.Vector(m.RIGHT, { color = m.GREEN_E }), m.Vector(m.UP, { color = m.RED_E }))
  -- Labels the video added in editing.
  local lt_label = m.Text('Linear transformation'):set_width(4.5)
  lt_label:next_to(mat_mob, m.DOWN, m.SMALL_BUFF)
  local ev_label = m.Text('Eigenvector', { color = m.YELLOW }):set_width(2.4)
  ev_label:next_to(array.target, m.DOWN, m.SMALL_BUFF)
  local eval_label = m.VGroup(m.Text('Eigenvalue'), m.Tex('\\lambda'):scale(1.3)):arrange(m.DOWN, 0.1)
  eval_label[1]:set_width(2.4)
  eval_label:next_to(two_times, m.LEFT, 0.35)
  eval_label:shift(m.DOWN * 0.25)

  scene:add(faint_plane, plane, bases, vector, mat_mob, lt_label)
  C.recap_wrapper(scene)
  scene:play(m.Write(array))
  scene:add(span_line)
  scene:remove(vector, array)
  scene:add(vector, array)
  scene:play(m.ShowCreation(span_line))
  scene:wait()
  scene:play(
    plane:animate():apply_matrix(matrix),
    bases[1]:animate():put_start_and_end_on(m.ORIGIN, plane:c2p(3, 0)),
    bases[2]:animate():put_start_and_end_on(m.ORIGIN, plane:c2p(1, 2)),
    vector:animate():scale(2, { about_point = m.ORIGIN }),
    m.MoveToTarget(array),
    m.GrowFromPoint(two_times, array:get_left() + m.SMALL_BUFF * m.LEFT),
    { run_time = 3 })
  scene:wait(2)
  scene:play(m.FadeIn(ev_label))
  scene:wait(3.5)
  scene:play(m.FadeIn(eval_label))
  scene:wait()
end
