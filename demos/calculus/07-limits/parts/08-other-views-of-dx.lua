-- OtherViewsOfDx: why the new variable h? Because dx is contentious: some
-- say it is infinitely small, others that it is nothing more than a symbol.
-- A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Other views of dx', { source = 218 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  local definition = m.Tex('{df', '\\over \\,', 'dx}', '(', '2', ')', '=',
    '\\lim', '_{h', '\\to', '0}',
    '{f', '(', '2', '+', 'h', ')', '-', 'f', '(', '2', ')',
    '\\over \\,', 'h}')
  for tex, color in pairs({ df = m.YELLOW, f = m.YELLOW, dx = m.GREEN, h = m.GREEN, ['2'] = m.RED }) do
    definition:set_color_by_tex(tex, color)
  end
  definition:scale(0.8)
  definition:to_corner(m.UL)
  local dx_group = definition:get_parts_by_tex('dx')
  local h_group = definition:get_parts_by_tex('h')
  scene:add(staging:get_pi_creatures(), definition)

  local statements = {}
  for i, args in ipairs({
    { 'Why the new \\\\ variable', '$h$', '?' },
    { '$dx$', 'is more $\\dots$ contentious.' },
    { '$dx$', 'is infinitely small' },
    { '$dx$', 'is nothing more \\\\ than a symbol' },
  }) do
    args[#args + 1] = { arg_separator = ' ' }
    local statement = m.TexText(unpack(args))
    statement.h = statement:get_parts_by_tex('$h$', { substring = false }):set_color(m.GREEN)
    statement.dx = statement:get_parts_by_tex('$dx$', { substring = false }):set_color(m.GREEN)
    statements[i] = statement
  end

  -- Question
  staging:student_says(statements[1], { index = 2, target_mode = 'confused' })
  scene:play(m.ReplacementTransform(statements[1].h:copy(), h_group, { run_time = 2, lag_ratio = 0.5 }))
  scene:wait()

  -- Teacher answer
  staging:teacher_says(statements[2], { target_mode = 'hesitant' })
  scene:play(m.ReplacementTransform(statements[2].dx:copy(), dx_group, { run_time = 2 }))
  scene:wait()

  -- First alternate view
  scene:section('dx is infinitely small?', { source = 234 })
  local moving_dx = dx_group:copy()
  local function bubble_intro(student, statement, mode, extra)
    student:change_mode(mode)
    local bubble = student:get_bubble(statement)
    local anims = { m.FadeIn(bubble.shape), m.Write(bubble.content),
      m.Transform(moving_dx, statement.dx, { run_time = 2 }) }
    for _, a in ipairs(extra) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
    staging.bubbles[student] = bubble
  end
  local teacher_bubble = staging.bubbles[teacher]
  staging.bubbles[teacher] = nil
  bubble_intro(students[3], statements[3], 'hooray', { m.FadeOut(teacher_bubble) })
  scene:play(teacher:animate():change_mode('erm'))
  scene:wait()

  -- Next alternate view
  scene:section('dx is just a symbol?', { source = 240 })
  local last_bubble = staging.bubbles[students[3]]
  staging.bubbles[students[3]] = nil
  local extra = { m.FadeOut(last_bubble) }
  local target = students[1]:get_bubble(statements[4])
  for k = 2, 3 do extra[#extra + 1] = students[k]:animate():change('pondering', target) end
  bubble_intro(students[1], statements[4], 'maybe', extra)
  scene:wait(3)
end
