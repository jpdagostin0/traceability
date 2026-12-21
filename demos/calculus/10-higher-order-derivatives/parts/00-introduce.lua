-- Introduce: next up is Taylor series, which leans on second, third and
-- fourth derivatives; a footnote on them first. A TeacherStudentsScene
-- with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local A = require 'parts.acceleration'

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
  -- The Taylor series video in the screen, as the video shows it (a still):
  -- cos(x) and its cubic approximation about pi/2, the point marked.
  local PI = math.pi
  local screen_rect = m.Screen({ height = 4, content = function()
    local axes = m.Axes({ x_range = { -4.5, 7, 1 }, y_range = { -2.2, 2.2, 1 }, width = 6.4, height = 2.6,
      axis_config = { include_ticks = false, include_tip = false } })
    local graph = axes:plot(math.cos, { color = m.BLUE, stroke_width = 2 })
    local function approx(x) local u = x - PI / 2; return -u + u ^ 3 / 6 end
    local poly = axes:plot(approx, { x_range = { -1.6, 6.3 }, color = m.GREY_A, stroke_width = 2 })
    local labels = m.VGroup()
    for _, entry in ipairs({ { '-\\pi', -PI }, { '\\pi', PI }, { '2\\pi', 2 * PI }, { 'x', 2 * PI } }) do
      local tex = m.Tex(entry[1], { font_size = 20 })
      tex:next_to(axes:c2p(entry[2], 0), entry[1] == 'x' and m.UP or m.DOWN, 0.1)
      labels:add(tex)
    end
    local dot = m.Dot(axes:c2p(PI / 2, 0), { radius = 0.05, color = m.YELLOW })
    local content = m.VGroup(axes, graph, poly, labels, dot)
    return content
  end })
  screen_rect:move_to(m.UP * 3, m.UP)

  scene:wait(1)
  local bubble = staging:teacher_says(words, { run_time = 2 })
  local taylor_series = words:get_part_by_tex('Taylor'):copy()
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  -- The video keeps the bubble up until just before the next section.
  scene:wait(3.5)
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
  -- The video cuts to the end of SecondDerivativeAsAcceleration (part 05):
  -- displacement, velocity, acceleration and jerk.
  local still = A.final_still()
  local all = {}
  for i, mob in ipairs(scene.mobjects) do all[i] = mob end
  scene:play(m.FadeOut(m.VGroup(unpack(all))), m.FadeIn(still), { run_time = 0.5 })
  scene:wait(6)
end
