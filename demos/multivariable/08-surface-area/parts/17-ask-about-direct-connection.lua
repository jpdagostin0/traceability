-- AskAboutDirectConnection: sphere, cylinder, 4 pi R^2 and the circle in a
-- row; a student asks for a direct arrow from the sphere to the circle.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES

return function(scene)
  scene:section('A direct connection?', { source = 682 })
  scene:clear()
  C.flat_camera(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())

  local sphere = C.get_sphere({ radius = 1 })
  local cylinder = C.get_cylinder({ radius = 1 })
  for _, mob in ipairs({ sphere, cylinder }) do mob:rotate(70 * DEG, { axis = m.LEFT }) end
  local formula = m.Tex('4\\pi R^2')
  formula:set_color(m.BLUE)
  local circle = m.Circle({ stroke_width = 0, fill_color = m.GREY_BROWN, fill_opacity = 1 })
  local area_label = m.Tex('\\pi R^2'):scale(1.5)
  circle:add(area_label)
  local group = m.VGroup(sphere, cylinder, formula, circle)
  for _, mob in ipairs(group.submobjects) do mob:set_height(1.5) end
  formula:scale(0.5)
  group:arrange(m.RIGHT, 1.5)
  group:to_edge(m.UP, 2)
  m.VGroup(cylinder, formula):to_edge(m.UP)

  local arrows = m.VGroup()
  for i = 1, 3 do
    arrows:add(m.Arrow(group[i]:get_center(), group[i + 1]:get_center(), { buff = 1, color = m.WHITE }))
  end
  local direct_arrow = m.Arrow(sphere:get_right(), circle:get_left(), { color = m.WHITE })
  local q_marks = m.Tex('?', '?', '?')
  q_marks:space_out_submobjects(1.5)
  q_marks:scale(1.5)
  q_marks:next_to(direct_arrow, m.DOWN)

  scene:play(
    staging:get_teacher():animate():change_mode('raise_right_hand'),
    m.LaggedStartMap(m.FadeInFromDown, group, { lag_ratio = 0.3, run_time = 2 }),
    m.LaggedStartMap(m.GrowArrow, arrows, { lag_ratio = 0.3, run_time = 2 })
  )
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait()
  scene:play(
    staging:get_teacher():animate():change_mode('pondering'),
    staging:get_students()[3]:animate():change_mode('raise_right_hand'),
    m.GrowArrow(direct_arrow),
    m.LaggedStartMap(function(q, o)
      o.shift = 0.5 * m.UP
      return m.FadeIn(q, o)
    end, q_marks, { lag_ratio = 0.8, run_time = 1.5 })
  )
  staging:play_student_changes({ 'erm', 'sassy', 'raise_right_hand' })
  scene:wait(2)
  staging:look_at(group)
  scene:wait(2)
end
