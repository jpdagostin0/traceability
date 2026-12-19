-- TheoryHeavy: "Too much theory!" The derivative defined as a limit, the
-- limit defined by epsilon and delta; then "How do you compute limits?". A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Theory heavy', { source = 594 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())
  local lhs = m.Tex('{df', '\\over \\,', 'dx}', '(', 'x', ')')
  local equals = m.Tex('=')
  local rhs = m.Tex('\\lim', '_{h', '\\to 0}', '{f', '(', 'x', '+', 'h', ')', '-', 'f', '(', 'x', ')',
    '\\over \\,', 'h}')
  local derivative = m.VGroup(lhs, equals, rhs)
  derivative:arrange(m.RIGHT)
  for _, tex_mob in ipairs(derivative.submobjects) do
    tex_mob:set_color_by_tex('x', m.RED)
    tex_mob:set_color_by_tex('h', m.GREEN)
    tex_mob:set_color_by_tex('dx', m.GREEN)
    tex_mob:set_color_by_tex('f', m.YELLOW)
  end
  derivative:next_to(staging:get_pi_creatures(), m.UP, m.MED_LARGE_BUFF)

  local lim = rhs:get_part_by_tex('lim')
  local epsilon_delta = m.Tex('(\\epsilon, \\delta)')
  epsilon_delta:next_to(lim, m.UP, 1.5 * m.LARGE_BUFF)
  local arrow = m.Arrow(epsilon_delta:get_bottom(), lim:get_top(), { color = m.WHITE })

  staging:student_says('Too much theory!', { target_mode = 'angry', run_time = 2 })
  scene:wait()
  local creatures = { teacher, students[1], students[2], students[3] }
  local anims = { m.Write(lhs) }
  for _, pi in ipairs(creatures) do anims[#anims + 1] = pi:animate():change('pondering', epsilon_delta) end
  scene:play(unpack(anims))
  staging:remove_bubbles()

  local part_tex_pairs = {
    { 'df', 'f' }, { 'over', '+' }, { 'over', '-' }, { 'over', 'to' }, { 'over', 'over' },
    { 'dx', 'h' }, { '(', '(' }, { 'x', 'x' }, { ')', ')' },
  }
  anims = { m.Write(equals), m.Write(lim) }
  for k, pair in ipairs(part_tex_pairs) do
    local alpha = 0.5 * (k - 1) / (#part_tex_pairs - 1)
    local targets = m.VGroup()
    for _, part in ipairs(rhs:get_parts_by_tex(pair[2]).submobjects) do
      if part ~= lim then targets:add(part) end
    end
    anims[#anims + 1] = m.ReplacementTransform(lhs:get_parts_by_tex(pair[1]):copy(), targets,
      { run_time = 2, rate_func = m.squish_rate_func(m.smooth, alpha, alpha + 0.5) })
  end
  scene:play(unpack(anims))
  scene:wait(2)
  scene:play(m.Write(epsilon_delta), m.Create(arrow))
  scene:wait(3)
  derivative:add(epsilon_delta, arrow)
  staging:student_says('How do you \\\\ compute limits?', { index = 3 })
  scene:play(derivative:animate():scale(0.8):to_corner(m.UL))
  scene:play(teacher:animate():change_mode('happy'))
  scene:wait(2)
end
