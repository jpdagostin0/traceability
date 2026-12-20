-- ManyExponentialForms: 2^t is e^(0.69315... t), pi^(0.60551... t),
-- 42^(0.18545... t): many ways to write one exponential. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Many ways to write 2^t', { source = 692 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local lhs = m.Tex('2', '^t')
  local rhs_list = {}
  for _, pair in ipairs({ { 'e', 'e', math.log(2) }, { '\\pi', '\\pi', math.log(2) / math.log(math.pi) },
    { '42', '42', math.log(2) / math.log(42) } }) do
    rhs_list[#rhs_list + 1] = m.Tex('=', pair[1] .. '^', string.format('{(%.5f\\dots)', pair[3]), 't}')
    rhs_list[#rhs_list].base_tex = pair[2]
  end
  local group = m.VGroup(lhs, unpack(rhs_list))
  group:arrange(m.RIGHT)
  group:set_width(m.FRAME_WIDTH - m.LARGE_BUFF)
  group:next_to(staging:get_pi_creatures(), m.UP, 2 * m.LARGE_BUFF)
  -- Centred like manim's (its creature row is centred; this one leans
  -- right, which pushed the 42 term out of the frame).
  group:set_x(0)
  lhs[2]:set_color(m.YELLOW)
  for _, part in ipairs(rhs_list) do
    part[4]:set_color(m.YELLOW)
    local const = part[3]
    const:set_color(m.BLUE)
    local brace = m.Brace(const, m.UP)
    local log = brace:get_tex('\\log_{' .. part.base_tex .. '}(2)')
    log:set_color(m.BLUE)
    part:add(brace, log)
  end
  local exp = m.VGroup(rhs_list[1][2], rhs_list[1][3], rhs_list[1][4])
  local rect = m.BackgroundRectangle(group)

  scene:add(lhs, rhs_list[1])
  scene:wait()
  for k = 2, #rhs_list do
    scene:play(m.FadeIn(rhs_list[k], { run_time = 2, lag_ratio = 0.5 }))
    scene:wait(2)
  end
  scene:wait()
  local exp_target = exp:copy():next_to(teacher, m.UL)
  scene:play(m.FadeIn(rect), m.Transform(exp, exp_target), teacher:animate():change_mode('raise_right_hand'))
  scene:add(exp)
  local waves = {}
  local leaves = exp[2]:family_leaves()
  for i, glyph in ipairs(leaves) do
    local a = 0.7 * (i - 1) / math.max(1, #leaves - 1)
    waves[#waves + 1] = glyph:animate({ run_time = 2,
      rate_func = m.squish_rate_func(m.there_and_back, a, math.min(1, a + 0.3)) })
      :shift(m.UP * m.SMALL_BUFF):set_color(m.RED)
  end
  scene:play(unpack(waves))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = exp })
  scene:wait(3)
end
