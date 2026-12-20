-- Introduce: next up is Taylor series, which leans on second, third and
-- fourth derivatives; a footnote on them first. A TeacherStudentsScene
-- with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next up: Taylor series', { source = 0 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())

  local words = m.TexText('Next up is \\\\', 'Taylor series', { arg_separator = ' ' })
  words:set_color_by_tex('Taylor', m.BLUE)
  local derivs = {}
  for n = 2, 4 do
    local d = m.Tex('{d', '^' .. n, 'f \\over dx', '^' .. n .. '}')
    d:set_color_by_tex(tostring(n), m.YELLOW)
    d:next_to(teacher, m.UP, m.LARGE_BUFF)
    derivs[#derivs + 1] = d
  end
  local second_deriv = derivs[1]
  second_deriv:save_state()
  local card_dot = m.Dot(m.ORIGIN, { radius = m.SMALL_BUFF })
  -- The Taylor series video in the screen: its sin(x) near x = 0 (a still).
  local screen_rect = m.Screen({ height = 4, content = function()
    local axes = m.Axes({ x_range = { -7, 7, 1 }, y_range = { -2, 2, 1 }, width = 6.4, height = 2.6 })
    local graph = axes:plot(math.sin, { color = m.BLUE })
    local near = m.Tex('\\text{Near } x = 0', { font_size = 24 })
    local approx = m.Tex('\\sin(x) \\approx x', { font_size = 24, color = m.BLUE })
    m.VGroup(near, approx):arrange(m.DOWN, 0.15):next_to(axes:c2p(2.5, 2), m.DR, 0)
    return m.VGroup(axes, graph, near, approx)
  end })
  screen_rect:move_to(m.UP * 3, m.UP)

  scene:wait(3)
  local bubble = staging:teacher_says(words, { run_time = 2 })
  local taylor_series = words:get_part_by_tex('Taylor'):copy()
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  -- RemovePiCreatureBubble: the bubble goes, Taylor series stays and
  -- rises above the screen.
  scene:add(taylor_series)
  staging.bubbles[teacher] = nil
  teacher:change_mode('raise_right_hand')
  scene:play(m.FadeOut(bubble), taylor_series:animate():next_to(screen_rect, m.UP), m.Create(screen_rect))
  card_dot:move_to(taylor_series)
  card_dot:generate_target()
  card_dot.target:set_fill(nil, 0)
  card_dot.target:to_edge(m.RIGHT, m.MED_SMALL_BUFF)
  local arrow = m.Arrow(taylor_series:get_right(), card_dot.target:get_center(),
    { buff = m.MED_SMALL_BUFF, color = m.WHITE })

  scene:section('Second, third, fourth derivatives', { source = 9 })
  scene:play(m.FadeIn(second_deriv))
  scene:wait(2)
  scene:play(m.Transform(second_deriv, derivs[2]))
  scene:wait(2)
  scene:add(card_dot)
  scene:play(m.MoveToTarget(card_dot))
  scene:play(m.Create(arrow))
  scene:wait()
  scene:play(m.Transform(second_deriv, derivs[3]))
  staging:play_student_changes({ 'erm', 'erm', 'erm' })
  scene:wait()
  scene:section('Mainly the second derivative', { source = 28 })
  scene:play(m.Restore(second_deriv))
  scene:wait(2)
end
