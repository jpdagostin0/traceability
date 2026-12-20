-- ContrastPDEToODE (_2019/diffyq/part2/pi_scenes.py): a student holds up
-- "Partial Differential Equation < Ordinary Differential Equation"; the
-- teacher swaps the two.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Partial is not tamer', 444)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher, students = staging:get_teacher(), staging:get_students()
  local student = students[3]
  local function words(first, color)
    local w = m.VGroup(m.TexText(first, { color = color }), m.TexText('Differential'), m.TexText('Equation'))
    w:arrange(m.DOWN, m.SMALL_BUFF, { aligned_edge = m.LEFT })
    return w
  end
  local pde, ode = words('Partial', m.YELLOW), words('Ordinary', m.BLUE)
  local group = m.VGroup(pde, ode)
  group:arrange(m.RIGHT, m.LARGE_BUFF)
  group:next_to(student:get_corner(m.UR), m.UP, m.MED_LARGE_BUFF)
  group:shift(m.UR)
  group:shift_onto_screen()
  local lt = m.Tex('<', { font_size = 72 })
  lt:move_to((pde:get_right() + ode:get_left()) / 2)

  scene:play(m.FadeInFromDown(m.VGroup(group, lt)), student:animate():change('raise_right_hand', pde))
  staging:play_student_changes({ 'pondering', 'pondering', 'hooray' }, { look_at = pde })
  scene:play(teacher:animate():change('happy', pde))
  scene:wait(2)
  local pde_target, ode_target = pde:copy():move_to(ode, m.LEFT), ode:copy():move_to(pde, m.LEFT)
  scene:play(m.Transform(pde, pde_target, { path_arc = math.pi / 2 }),
    m.Transform(ode, ode_target, { path_arc = math.pi / 2 }), teacher:animate():change('raise_right_hand', group))
  staging:play_student_changes({ 'erm', 'sassy', 'confused' }, { look_at = group })
  staging:play_student_changes({ 'thinking', 'thinking', 'tease' }, { look_at = group })
  scene:wait(2)
end
