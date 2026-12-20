-- ReasonForSolution (wordy_scenes.py): a solution is wanted for
-- understanding and computation: x' = kx solved by x0 e^(kt), and for
-- the pendulum, arrows straight from the equation to both.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why find a solution', { source = 604 })
  C.reset(scene)
  local eq_word = m.TexText('Differential \\\\ Equation')
  local s_word = m.TexText('Solution')
  local u_word = m.TexText('Understanding')
  local c_word = m.TexText('Computation')
  local cu = m.VGroup(u_word, c_word):arrange(m.DOWN, 2)
  local group = m.VGroup(eq_word, s_word, cu):arrange(m.RIGHT, 2)
  local arrows = m.VGroup(m.Arrow(eq_word:get_right(), s_word:get_left()), m.Arrow(s_word:get_right(), u_word:get_left()),
    m.Arrow(s_word:get_right(), c_word:get_left()))
  arrows:set_color(m.GREY_B)
  local new_arrows = m.VGroup(
    m.CurvedArrow(eq_word:get_corner(m.UR), u_word:get_left(), { angle = -60 * math.pi / 180, color = m.BLUE }),
    m.CurvedArrow(eq_word:get_corner(m.DR), c_word:get_left(), { angle = 60 * math.pi / 180, color = m.BLUE }))
  local x, xd = C.col(m.BLUE, 'x'), C.col(m.RED, '\\dot x')
  local equation = m.Tex(xd .. '(t) = k ' .. x .. '(t)'):next_to(eq_word, m.DOWN)
  local solution = m.Tex(x .. '(t) = x_0 e^{kt}'):next_to(s_word, m.DOWN, m.MED_LARGE_BUFF)
  equation:align_to(solution, m.DOWN)
  local axes = m.Axes({ x_range = { -1, 5.5, 1 }, y_range = { -1, 4.5, 1 }, x_length = 6.5, y_length = 2.75,
    axis_config = { stroke_width = 2 } })
  local graph_line = axes:plot(function(t) return math.exp(0.4 * t) end, { x_range = { -1, 3.7 }, stroke_width = 2 })
  local graph = m.VGroup(axes, graph_line):scale(0.5):next_to(u_word, m.UP)
  local computation = m.Tex('e^x = \\sum_{n=0}^\\infty \\frac{x^n}{n!}'):next_to(c_word, m.DOWN)
  local first = m.VGroup(equation, solution, graph, computation)
  local ode = C.get_ode():scale(0.75)
  ode:move_to(equation, m.DOWN):shift(2 * m.SMALL_BUFF * m.DOWN)
  ode:add_background_rectangle()
  local q = m.Tex('???'):set_color(m.GREY_B):move_to(solution, m.DOWN)
  local screen = m.ScreenRectangle({ height = 2, stroke_width = 1 }):move_to(graph, m.DOWN)

  scene:add(eq_word, equation)
  scene:play(m.FadeIn(s_word, { shift = m.LEFT }), m.GrowArrow(arrows[1]), m.TransformFromCopy(equation, solution))
  scene:wait()
  scene:play(m.FadeIn(c_word, { shift = m.UL }), m.GrowArrow(arrows[3]), m.FadeIn(computation, { shift = m.UP }))
  scene:wait()
  scene:play(m.FadeIn(u_word, { shift = m.DL }), m.GrowArrow(arrows[2]), m.FadeInFromDown(graph))
  scene:wait()

  scene:section('Pendulum: no solution to use', { source = 623 })
  scene:play(m.FadeOut(first), m.FadeIn(m.VGroup(ode, q)))
  scene:wait(4)
  scene:section('Straight to understanding', { source = 631 })
  scene:play(arrows:animate():fade(0.75), s_word:animate():fade(0.75), q:animate():fade(0.75),
    m.Create(new_arrows[1]), m.FadeIn(screen))
  scene:play(m.Create(new_arrows[2]))
  scene:wait(10)
end
