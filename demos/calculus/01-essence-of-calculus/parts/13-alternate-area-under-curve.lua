-- AlternateAreaUnderCurve: nothing is special about x squared: for any
-- graph f, dA / dx is about f(x), better as dx goes to 0, and that ratio's
-- limit is the derivative of A.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.parabola'

return function(scene)
  scene:section('Any graph', { source = 826 })
  scene:clear()
  local p = P.new({
    func = function(x) return (x - 2) ^ 3 - 3 * (x - 2) + 6 end,
    graph_label_tex = 'f(x)', deriv_dx = 0.1, x_max = 5, x_axis_width = 11, graph_label_x_val = 4.5,
    graph_origin = m.DOWN * 2.5 + m.LEFT * 6,
  })
  scene:force_skipping()
  P.setup_axes(scene, p)
  P.show_graph(scene, p)
  P.show_area(scene, p)
  P.ask_about_area(scene, p)
  P.show_confusion(scene, p)
  scene:revert_to_original_skipping_status()
  P.show_variable_endpoint(scene, p)
  P.name_integral(scene, p)
  P.nudge_x(scene, p)
  P.describe_sliver(scene, p)
  P.write_dA_dx(scene, p, { no_shrink = true })

  -- approximation_improves_for_smaller_dx
  scene:section('Better as dx approaches 0', { source = 846 })
  local color = m.YELLOW
  local approx = p.deriv_equation:get_part_by_tex('approx')
  local words = m.TexText('Gets better \\\\ as', '$dx \\to 0$')
  words:set_color_by_tex('dx', color)
  words:next_to(approx, m.DOWN, 1.5 * m.LARGE_BUFF)
  local arrow = m.Arrow(words:get_top(), approx:get_bottom(), { color = color })
  scene:play(approx:animate():set_color(color), m.Create(arrow), m.FadeIn(words))
  scene:wait()
  P.transition(scene, p, p.deriv_dx / 4)

  -- name_derivative
  scene:section('The derivative', { source = 851 })
  local deriv_words = m.TexText("``Derivative'' of $A$"):scale(0.9):to_corner(m.UR)
  local moving = m.VGroup(p.deriv_equation, words, arrow)
  moving:generate_target()
  moving.target:next_to(deriv_words, m.DOWN, m.LARGE_BUFF)
  moving.target:to_edge(m.RIGHT)
  scene:play(m.FadeIn(deriv_words), m.MoveToTarget(moving))
  local dA_dx = m.VGroup(p.deriv_equation[1], p.deriv_equation[2], p.deriv_equation[3])
  local box = m.Rectangle({ color = m.GREEN }):replace(dA_dx, nil, true):scale(1.3)
  local brace = m.Brace(box, m.UP)
  scene:play(m.FadeIn(box), m.FadeIn(brace))
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(words[1], arrow)), words[2]:animate():next_to(box, m.DOWN))
  scene:wait()
end
