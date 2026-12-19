-- NextVideo: the next video, on integrals and the fundamental theorem of
-- calculus. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next: integrals', { source = 1038 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  local next_video = series[8]
  local brace = m.Brace(next_video, m.DOWN)

  local integral = m.Tex('\\int', 'f(x)', 'dx')
  local ftc = m.Tex('F(b)', '-', 'F(a)', '=', '\\int_a^b', '{dF', '\\over \\,', 'dx}', '(x)', 'dx')
  for _, tex_mob in ipairs({ integral, ftc }) do
    tex_mob:set_color_by_tex('dx', m.GREEN)
    tex_mob:set_color_by_tex('f', m.YELLOW)
    tex_mob:set_color_by_tex('F', m.YELLOW)
    tex_mob:next_to(brace, m.DOWN)
  end

  scene:add(series, staging:get_pi_creatures())
  scene:play(m.GrowFromCenter(brace), next_video:animate():set_color(m.YELLOW),
    teacher:animate():change('raise_right_hand', next_video))
  scene:play(m.Write(integral))
  scene:wait(2)
  local anims = {}
  for k, pair in ipairs({ { 'int', 'int' }, { 'f', 'F' }, { 'dx', 'dx' } }) do
    local alpha = 0.25 * (k - 1)
    anims[#anims + 1] = m.ReplacementTransform(integral:get_parts_by_tex(pair[1]), ftc:get_parts_by_tex(pair[2]),
      { run_time = 2, path_arc = math.pi / 2, rate_func = m.squish_rate_func(m.smooth, alpha, alpha + 0.5) })
  end
  for _, part in ipairs({ '-', '=', 'over', '(x)' }) do
    anims[#anims + 1] = m.Write(ftc:get_parts_by_tex(part))
  end
  scene:play(unpack(anims))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(3)
end
