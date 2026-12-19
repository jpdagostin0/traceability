-- Introduction: the goals (learn derivatives, avoid paradoxes), "what is a
-- derivative?", and "instantaneous rate of change" taken apart: change
-- needs several points in time, an instant is one, while a clock runs. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Goals', { source = 15 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())

  local goals = m.TexText('Goals: ', '1) Learn derivatives', ', 2) Avoid paradoxes.', { arg_separator = '' })
  goals[2]:set_color(m.MAROON_B)
  goals[3]:set_color(m.RED)
  goals:to_edge(m.UP)
  scene:add(goals[1], goals[2])

  staging:student_says('What is a derivative?', { run_time = 2 })
  teacher:change_mode('happy')
  scene:wait()
  staging:teacher_says("It's actually a \\\\ very subtle idea", { target_mode = 'well' })
  staging:play_student_changes({ nil, 'pondering', 'thinking' })
  scene:play(m.Write(goals[3], { run_time = 2 }))
  staging:play_student_changes({ 'erm' })

  scene:section('Instantaneous rate of change', { source = 31 })
  local phrase = m.TexText('Instantaneous', ' rate of', ' change', { arg_separator = '' })
  -- A new bubble takes the others away (introduce_bubble).
  staging:remove_bubbles()
  local bubble = staging:student_says(phrase, { index = 1 })
  scene:wait()
  staging.bubbles[students[1]] = nil
  local anims = { m.FadeOut(bubble.shape), m.FadeOut(goals) }
  local target = phrase:copy():center():scale(1.5):to_edge(m.UP)
  anims[#anims + 1] = m.Transform(phrase, target)
  for _, c in ipairs({ students[1], students[2], students[3], teacher }) do
    anims[#anims + 1] = c:animate():look_at(m.UP * 4)
  end
  scene:play(unpack(anims))
  scene:wait()

  local change, instantaneous = phrase[3], phrase[1]
  local change_brace = m.Brace(change, m.DOWN)
  -- TeX text: Brace:get_text's plain text has no line breaks.
  local change_description = m.TexText('Requires multiple \\\\ points in time'):next_to(change_brace, m.DOWN)
  local instantaneous_brace = m.Brace(instantaneous, m.DOWN)
  local instantaneous_description = m.TexText('One point \\\\ in time'):next_to(instantaneous_brace, m.DOWN)
  local clock = m.Clock()
  clock:next_to(change_description, m.DOWN)
  local function clock_anim(c, run_time)
    return m.ClockPassesTime(c or clock, { hours_passed = 0.4 * run_time, run_time = run_time })
  end
  scene:section('Change needs two moments', { source = 40 })
  scene:play(m.FadeIn(clock))
  scene:play(change:animate():set_color_by_gradient(m.BLUE, m.YELLOW), m.GrowFromCenter(change_brace),
    m.Write(change_description), clock_anim(nil, 3))
  scene:play(clock_anim(nil, 1))
  local stopped_clock = clock:copy()
  scene:play(instantaneous:animate():set_color(m.BLUE), m.GrowFromCenter(instantaneous_brace),
    m.Transform(change_description:copy(), instantaneous_description),
    stopped_clock:animate():next_to(instantaneous_description, m.DOWN), clock_anim(nil, 3))
  scene:play(clock_anim(nil, 12))
end
