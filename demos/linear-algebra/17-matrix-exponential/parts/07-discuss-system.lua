-- DiscussSystem: a system of differential equations; the puzzle is
-- explicit x(t) and y(t); a guess (cos, sin) is not enough without the
-- initial condition.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A system of differential equations', { source = 484 })
  scene:clear()
  -- Setup equations
  local equations = m.VGroup(m.Tex('{dx \\over dt}', '=', '-', 'y(t)'),
    m.Tex('{dy \\over dt}', '=', 'x(t)'))
  equations:arrange(m.RIGHT, m.LARGE_BUFF)
  equations:to_edge(m.UP, 1.5)
  local eq_rect = m.SurroundingRectangle(equations, { stroke_width = 2, buff = 0.25 })
  local sys_label = m.TexText('System of ', 'differential', ' equations')
  sys_label:next_to(eq_rect, m.UP)
  scene:add(equations)
  scene:play(m.FadeIn(sys_label, { shift = m.UP * 0.5 }), m.ShowCreation(eq_rect))
  local style = { color = m.BLUE, time_width = 3, run_time = 2 }
  scene:play(m.LaggedStart(m.FlashAround(sys_label[2], style), m.FlashAround(equations[1][1], style),
    m.FlashAround(equations[2][1], style)))
  scene:wait()

  -- Ask for explicit solutions
  scene:section('Explicit solutions', { source = 489 })
  local solutions = m.VGroup(m.Tex('x(t)', '=', '(\\text{expression with } t)'),
    m.Tex('y(t)', '=', '(\\text{expression with } t)'))
  for _, solution in ipairs(solutions.submobjects) do solution[3]:set_color(m.GREY_B) end
  solutions:arrange(m.DOWN, 0.5)
  solutions:move_to(equations)
  solutions:set_x(3)
  local left_group = m.VGroup(equations, eq_rect)
  left_group:generate_target()
  left_group.target:to_edge(m.LEFT)
  sys_label:generate_target()
  sys_label.target:match_width(eq_rect):next_to(left_group.target, m.UP)
  scene:play(m.MoveToTarget(sys_label), m.MoveToTarget(left_group),
    m.LaggedStartMap(m.FadeIn, solutions, { shift = m.UP * 0.5, lag_ratio = 0.3 }))
  scene:wait()

  -- Show a guess
  scene:section('A guess', { source = 495 })
  local guesses = m.VGroup(m.Tex('\\cos(t)', { color = m.GREY_B }), m.Tex('\\sin(t)', { color = m.GREY_B }))
  for i, g in ipairs(guesses.submobjects) do g:move_to(solutions[i][3], m.LEFT) end
  -- A cloud around the guesses, its puffs off to the lower right (the
  -- source's flipped ThoughtBubble with the cloud's left 0.7 left of them).
  -- Sized as measured on the video: a cloud 5.1 wide and 3.1 tall.
  local holder = m.Rectangle({ width = (5.1 - 0.6) / 1.3, height = (3.1 - 0.6) / 1.6 })
  holder:move_to(solutions)
  local tb = m.ThoughtBubble(holder, { fill_opacity = 0, direction = m.RIGHT })
  tb:shift(solutions:get_center() - holder:get_center())
  local bubble = tb.shape
  local saved = m.VGroup(solutions[1][3], solutions[2][3]):copy()
  scene:play(m.ShowCreation(bubble), m.FadeOut(solutions[1][3]), m.FadeOut(solutions[2][3]),
    m.FadeIn(guesses))
  scene:wait()

  -- Not enough!
  local not_enough = m.Text('Not enough!', { font_size = 40, color = m.RED })
  not_enough:next_to(bubble[1]:get_corner(m.UR), m.DR)
  scene:play(m.FadeIn(not_enough, { run_time = 1 }))
  scene:wait()
  scene:play(m.FadeOut(bubble), m.FadeOut(not_enough), m.FadeOut(guesses), m.FadeIn(saved))

  -- Initial condition
  scene:section('Initial conditions', { source = 513 })
  local initial_conditions = m.VGroup(m.Tex('x(0) = x_0'), m.Tex('y(0) = y_0'))
  solutions:generate_target()
  local full_requirement = m.VGroup(solutions.target[1], solutions.target[2], initial_conditions[1], initial_conditions[2])
  full_requirement:arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT })
  full_requirement:scale(0.8)
  full_requirement:move_to(solutions)
  full_requirement:to_edge(m.UP)
  local moved = saved:copy()
  moved[1]:move_to(solutions.target[1][3])
  moved[2]:move_to(solutions.target[2][3])
  scene:play(m.MoveToTarget(solutions), m.Transform(saved, moved),
    m.LaggedStartMap(m.FadeIn, initial_conditions, { shift = m.UP * 0.1, lag_ratio = 0.3 }))
  scene:wait()
  local ic_label = m.Text('Initial condition', { font_size = 30, color = m.BLUE })
  ic_label:next_to(initial_conditions, m.RIGHT, 1.0)
  local ic_arrows = m.VGroup()
  for _, eq in ipairs(initial_conditions.submobjects) do
    ic_arrows:add(m.Arrow(ic_label:get_left(), eq:get_right(), { buff = 0.1, color = m.BLUE }))
  end
  scene:play(m.FadeIn(ic_label), m.LaggedStartMap(m.GrowArrow, ic_arrows, { run_time = 1 }))
  scene:wait()
end
