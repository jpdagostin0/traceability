-- PlayingTowardsDADX: nudging x by dx adds a sliver dA of about x squared
-- times dx, so dA / dx is about x squared; at x = 3 and 3.001 that reads
-- (A(3.001) - A(3)) / 0.001, about 3 squared, and so at every x.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.parabola'

--- The example inputs `x = <d>` and `x = <d>.001` with arrows to the lines.
local function example_inputs(d, left, right)
  local three = m.Tex('x =', tostring(d))
  local plus = m.Tex('x = ', d .. '.001')
  for k, entry in ipairs({ { three, left, m.LEFT }, { plus, right, m.RIGHT } }) do
    local label, line, vect = entry[1], entry[2], entry[3]
    local point = line:get_bottom()
    label:next_to(point, m.DOWN + vect, m.MED_SMALL_BUFF)
    label:shift(vect * m.LARGE_BUFF)
    -- manim's Arrow(label, point) starts on the label's box corner facing
    -- the point (from the centre it crossed the "=").
    local d = point - label:get_center()
    local sign = function(v) return v > 0 and 1 or (v < 0 and -1 or 0) end
    local start = label:get_corner(m.vec(sign(d[1]), sign(d[2]), 0))
    label.arrow = m.Arrow(start, point, { buff = m.SMALL_BUFF, color = m.WHITE, tip_length = 0.15 })
    label.k = k
  end
  return three, plus
end

local function expression_for(p, d)
  local e = m.Tex('{A(', d .. '.001', ') ', '-A(', tostring(d), ')', '\\over \\,', '0.001}', '\\approx', tostring(d), '^2')
  e:scale(0.9)
  e:next_to(p.deriv_equation, m.DOWN, m.MED_LARGE_BUFF)
  e:to_edge(m.RIGHT)
  return e
end

return function(scene)
  scene:section('A nudge dx', { source = 704 })
  scene:clear()
  local p = P.new({ graph_origin = m.DOWN * 2.5 + m.LEFT * 6 })
  -- fast_forward_to_end_of_previous_scene
  scene:force_skipping()
  P.setup_axes(scene, p)
  P.show_graph(scene, p)
  P.show_area(scene, p)
  P.ask_about_area(scene, p)
  P.show_confusion(scene, p)
  P.show_variable_endpoint(scene, p)
  P.name_integral(scene, p)
  scene:revert_to_original_skipping_status()

  P.nudge_x(scene, p)
  scene:section('The sliver dA', { source = 714 })
  P.describe_sliver(scene, p)
  scene:section('A smaller dx', { source = 732 })
  P.shrink_dx(scene, p)
  scene:section('dA is about x squared dx', { source = 736 })
  P.write_dA_dx(scene, p)

  -- dA_remains_a_mystery
  scene:section('A remains a mystery', { source = 772 })
  local randy = m.Randolph({ color = m.BLUE_C }):to_corner(m.DL)
  randy:look_at(p.A_func)
  local A_circle = m.Circle({ color = m.RED }):replace(p.A_func, nil, true):scale(1.5)
  local dA_circle = m.Circle({ color = m.GREEN }):replace(p.deriv_equation, nil, true):scale(1.5)
  local q_marks = m.Tex('???'):next_to(A_circle, m.UP)
  scene:play(m.FadeOut(p.integral_words_group), m.FadeIn(randy))
  scene:play(m.Create(A_circle), randy:animate():change_mode('confused'))
  scene:play(m.Write(q_marks, { run_time = 2 }))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(randy:animate():change('surprised', dA_circle), m.ReplacementTransform(A_circle, dA_circle))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.FadeOut(randy), m.FadeOut(q_marks), m.FadeOut(dA_circle))

  -- write_example_inputs
  scene:section('Two nearby inputs', { source = 780 })
  local d = p.default_right_x
  local three, plus = example_inputs(d, p.right_v_lines[1], p.right_v_lines[2])
  for _, label in ipairs({ three, plus }) do
    local line_copy = p.right_v_lines[label.k]:copy():set_color(m.YELLOW)
    scene:play(m.FadeIn(label), m.FadeIn(label.arrow), m.Create(line_copy))
    scene:play(m.FadeOut(line_copy))
  end
  scene:wait()

  -- show_dA_dx_in_detail
  scene:section('The change in A over 0.001', { source = 784 })
  local expression = expression_for(p, d)
  scene:play(m.ReplacementTransform(plus:get_part_by_tex(d .. '.001'):copy(), expression:get_part_by_tex(d .. '.001')),
    m.Write(m.VGroup(expression:get_part_by_tex('A('), expression:get_part_by_tex(')'))))
  scene:wait()
  scene:play(m.ReplacementTransform(three:get_part_by_tex(tostring(d)):copy(),
      expression:get_part_by_tex(tostring(d), { substring = false })),
    m.Write(m.VGroup(expression:get_part_by_tex('-A('), expression:get_parts_by_tex(')')[2])))
  scene:wait(2)
  scene:play(m.Write(expression:get_part_by_tex('over')),
    m.ReplacementTransform(expression:get_part_by_tex(d .. '.001'):copy(), expression:get_part_by_tex('0.001')))
  scene:wait()
  scene:play(m.Write(expression:get_part_by_tex('approx')),
    m.ReplacementTransform(p.graph_label_copy:copy(), m.VGroup(expression[10], expression[11]), { run_time = 2 }))
  scene:wait()

  -- show_smaller_x: the same at x = 2 with a nudge of 0.04.
  scene:section('True at every input', { source = 810 })
  local layout = P.sliver(p, 0.04, 2)
  local three2, plus2 = example_inputs(2, layout.v_left, layout.v_right)
  local expression2 = expression_for(p, 2)
  P.transition(scene, p, 0.04, 2, { added_anims = {
    m.Transform(three, three2), m.Transform(three.arrow, three2.arrow),
    m.Transform(plus, plus2), m.Transform(plus.arrow, plus2.arrow), m.Transform(expression, expression2),
  } })
  scene:wait()
end
