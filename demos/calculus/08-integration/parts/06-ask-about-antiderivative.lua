-- AskAboutAntiderivative: ds/dt is the velocity, so which function has
-- t(8 - t) as its derivative?
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Which function has this derivative?', { source = 126 })
  scene:clear()
  local axes = V.axes()
  scene:add(axes)
  -- add_v_graph
  local graph, label = V.get_v_graph_and_label(axes)
  scene:play(m.Create(graph))
  scene:play(m.Write(label))
  -- write_s_formula
  local ds_dt = m.Tex('ds', '\\over\\,', 'dt')
  ds_dt:set_color_by_tex('ds', V.DISTANCE_COLOR)
  ds_dt:set_color_by_tex('dt', V.TIME_COLOR)
  ds_dt:next_to(label, m.UP, m.LARGE_BUFF)
  local v_t = label:get_part_by_tex('v(t)')
  local arrow = m.Arrow(ds_dt:get_bottom(), v_t:get_top(), { color = m.WHITE })
  scene:play(m.Write(ds_dt, { run_time = 2 }), m.Create(arrow))
  scene:wait()
  -- write_antiderivative
  local randy = m.Randolph({ height = 2.8 })
  randy:to_corner(m.DL)
  randy:shift(m.RIGHT * 2)
  local words = m.Tex('{d(', '???', ') \\over \\,', 'dt}', '=', 't(8-t)')
  words:set_color_by_tex('t(8-t)', V.VELOCITY_COLOR)
  words:set_color_by_tex('???', V.DISTANCE_COLOR)
  words:set_color_by_tex('dt', V.TIME_COLOR)
  words:scale(0.7)
  scene:play(m.FadeIn(randy))
  m.TeacherStudents(scene):says(randy, words, { target_mode = 'confused' })
  scene:play(m.Blink(randy))
  scene:wait()
end
