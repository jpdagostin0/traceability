-- CompareLadderAndCircle: the ladder and the circle side by side, both
-- with x^2 + y^2 = 5^2 and its derivative; for the ladder the derivative is
-- a rate, for the circle dx and dy have no dt.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.ladder'
local C = require 'parts.circle'
local PI = math.pi

local function color_equations(equation, derivative)
  equation[1]:set_color(m.GREEN)
  derivative[2]:set_color(m.GREEN)
  equation[4]:set_color(m.RED)
  derivative[6]:set_color(m.RED)
end

return function(scene)
  scene:section('Compare the ladder and the circle', { source = 434.4 })
  scene:clear()
  local pi_creature = m.Mortimer():to_edge(m.DOWN)

  -- introduce_both_scenes: LightweightLadderScene and
  -- LightweightCircleExample, built without taking time.
  scene:force_skipping()
  local st = L.new()
  L.introduce_ladder(scene, st)
  st.ladder:become(st.target)
  L.measure_ladder(scene, st)
  local ladder_mobs = m.VGroup(st.ladder, st.wall, st.ladder_brace, st.x_and_y_lines, st.numerical_x_and_y_labels)
  local s = C.new({ x_radius = 5, y_radius = 5 })
  C.setup_plane(scene, s)
  C.introduce_circle(scene, s)
  C.talk_through_pythagorean_theorem(scene, s)
  C.draw_example_slope(scene, s)
  local coords = s.example_point_coords_mob
  coords:scale(1.5, { about_point = coords:get_corner(m.UR) })
  s.plane.axis_labels[1]:shift(m.LEFT * 3)
  local circle_mobs = m.VGroup(s.plane, s.circle, s.example_point_dot, s.tangent_line, coords)
  scene:revert_to_original_skipping_status()
  scene:clear()
  scene:add(pi_creature)

  for _, pair in ipairs({ { ladder_mobs, m.LEFT }, { circle_mobs, m.RIGHT } }) do
    local mobs, vect = pair[1], pair[2]
    mobs:set_height(m.FRAME_HEIGHT / 2 - m.MED_LARGE_BUFF)
    mobs:next_to(pi_creature:get_corner(m.UP + vect), m.UP, m.SMALL_BUFF, -vect)
  end
  ladder_mobs:save_state()
  ladder_mobs:fade(1)
  ladder_mobs:rotate(PI / 3, { axis = m.UP })
  scene:play(pi_creature:animate():change('raise_right_hand', ladder_mobs), m.Restore(ladder_mobs, { run_time = 2 }))
  scene:play(pi_creature:animate():change('raise_left_hand', circle_mobs), m.Write(circle_mobs, { run_time = 2 }))
  scene:wait(2)
  scene:play(circle_mobs:animate():to_edge(m.RIGHT), ladder_mobs:animate():to_edge(m.LEFT))

  -- show_derivatives
  scene:section('The same equation, the same derivative', { source = 442.4 })
  local equation = m.Tex('x', '^2', '+', 'y', '^2', '= 5^2')
  local derivative = m.Tex('2', 'x', 'dx', '+', '2', 'y', 'dy', '=0')
  color_equations(equation, derivative)
  equation:to_edge(m.UP)
  equation:shift(m.LEFT * m.MED_LARGE_BUFF)
  derivative:next_to(equation, m.DOWN, m.MED_LARGE_BUFF)

  scene:play(m.Write(equation), pi_creature:animate():change('plain', equation))
  scene:wait()
  local anims = {}
  for i, j in ipairs({ 1, 0, 3, 5, 4, 7 }) do
    anims[#anims + 1] = m.ReplacementTransform(equation[i]:copy(), derivative[j + 1], { path_arc = PI / 2 })
  end
  anims[#anims + 1] = m.Write(derivative[3])
  anims[#anims + 1] = m.Write(derivative[7])
  scene:play(unpack(anims))
  scene:play(pi_creature:animate():change('pondering', derivative))
  scene:wait()

  -- comment_on_ladder_derivative
  scene:section('For the ladder, a rate', { source = 452.2 })
  local time_equation = m.Tex('x(t)', '^2', '+', 'y(t)', '^2', '= 5^2')
  local time_derivative = m.Tex('2', 'x(t)', '\\frac{dx}{dt}', '+', '2', 'y(t)', '\\frac{dy}{dt}', '=0')
  color_equations(time_equation, time_derivative)
  time_equation:move_to(equation)
  time_derivative:move_to(derivative, m.UP)
  local brace = m.Brace(time_derivative)
  local brace_text = brace:get_text('A rate')
  equation:save_state()
  derivative:save_state()

  scene:play(m.Transform(equation, time_equation))
  scene:wait()
  scene:play(m.Transform(derivative, time_derivative))
  scene:wait()
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(brace_text))
  pi_creature:change_mode('hooray')
  scene:wait(2)
  scene:play(m.Restore(equation), m.Restore(derivative), m.FadeOut(brace), m.FadeOut(brace_text),
    pi_creature:animate():change_mode('confused'))
  scene:wait()

  -- comment_on_circle_derivative
  scene:section('For the circle, no dt', { source = 463.3 })
  for _, mob in ipairs({ derivative[3], derivative[7] }) do
    local b = m.Brace(mob)
    b:next_to(mob, m.DOWN, m.SMALL_BUFF, m.LEFT)
    local text = b:get_text('No $dt$', { color = m.YELLOW })
    scene:play(m.GrowFromCenter(b), m.Write(text))
    scene:wait()
  end
  scene:play(pi_creature:animate():change_mode('pondering'):look(m.DL))
  scene:wait(2)
end
