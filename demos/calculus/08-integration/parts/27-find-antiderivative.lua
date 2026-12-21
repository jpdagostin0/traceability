-- FindAntiderivative: t(8 - t) = 8t - t^2; 4t^2 has derivative 8t,
-- -1/3 t^3 has derivative -t^2, so 4t^2 - 1/3 t^3 is an antiderivative,
-- and so is that plus any constant.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'
local A = require 'parts.antiderivative'

--- get_functions with the left and right sides given as Tex parts.
local function functions(left_parts, right_parts)
  local left = m.Tex(unpack(left_parts)):shift(m.LEFT * 2):set_color(V.DISTANCE_COLOR)
  local right = m.Tex(unpack(right_parts)):shift(m.RIGHT * 2):set_color(V.VELOCITY_COLOR)
  local result = m.VGroup(left, right)
  result:shift(m.UP)
  return result
end

return function(scene)
  scene:section('What has derivative t(8 - t)?', { source = 678 })
  scene:clear()
  local pi_creature = A.pi_creature()
  scene:add(pi_creature)

  -- introduce
  local fs = functions({ '???' }, { 't', '(8-t)' })
  local q_marks, rhs = fs[1], fs[2]
  local expanded_rhs = m.Tex('8t', '- t^2'):set_color(V.VELOCITY_COLOR)
  expanded_rhs:move_to(rhs, m.LEFT)
  local v_part1, v_part2 = expanded_rhs[1], expanded_rhs[2]
  v_part1:save_state()
  v_part2:save_state()
  local v_part2_home = v_part2:get_center()
  local arcs = A.get_arcs(fs)
  local words = A.get_arc_labels(arcs)
  scene:add(fs)
  scene:play(m.Create(arcs[1]), m.Create(arcs[2]))
  for i = 1, 2 do scene:play(m.FadeIn(words[i], { lag_ratio = 0.5 })) end
  scene:wait()
  pi_creature:change_mode('confused')
  scene:wait(2)
  scene:section('Expand it: 8t - t squared', { source = 690 })
  scene:play(m.ReplacementTransform(rhs, expanded_rhs, { run_time = 2, path_arc = math.pi }),
    pi_creature:animate():change_mode('hesitant'))
  scene:wait()

  -- first_part
  scene:section('What has derivative 8t?', { source = 697 })
  local s1 = functions({ '4', 't^2' }, { '2', 't' })
  local four_t_squared, two_t = s1[1], s1[2]
  local four, t_squared = four_t_squared[1], four_t_squared[2]
  four:shift(m.UP)
  four:set_fill(nil, 0)
  two_t:move_to(v_part1, m.LEFT)
  scene:play(v_part2:animate():to_corner(m.UR))
  scene:play(pi_creature:animate():change('plain', v_part1))
  scene:play(m.ApplyWave(q_marks, { direction = m.UP, amplitude = m.SMALL_BUFF }))
  scene:wait(2)
  scene:play(m.FadeOut(q_marks), m.FadeIn(t_squared), v_part1:animate():shift(m.DOWN + m.RIGHT))
  scene:play(m.ReplacementTransform(t_squared:copy(), two_t, { run_time = 2, path_arc = -math.pi / 6 }))
  pi_creature:change_mode('thinking')
  scene:wait()
  scene:play(four:animate():set_fill(m.YELLOW, 1))
  scene:play(four:animate():shift(m.DOWN))
  scene:play(m.FadeOut(two_t))
  scene:play(m.Restore(v_part1))
  scene:play(four:animate():set_color(V.DISTANCE_COLOR))
  scene:wait(2)

  -- second_part
  scene:section('What has derivative -t squared?', { source = 713 })
  local arcs_copy, words_copy = arcs:copy(), words:copy()
  scene:remove(arcs, words)
  scene:add(arcs_copy, words_copy)
  local part1_group = m.VGroup(four_t_squared, v_part1, arcs_copy, words_copy)
  local s2 = functions({ '-', '\\frac{1}{3}', 't^3' }, { '3', 't^2' })
  local neg_third_t_cubed, three_t_squared = s2[1], s2[2]
  three_t_squared:move_to(v_part1, m.LEFT)
  local neg, third, t_cubed = neg_third_t_cubed[1], neg_third_t_cubed[2], neg_third_t_cubed[3]
  local three, t_sq = three_t_squared[1], three_t_squared[2]
  scene:play(part1_group:animate():scale(0.5):to_corner(m.UL), pi_creature:animate():change_mode('plain'))
  scene:add(arcs, words)
  -- v_part2.restore, then a step left (its saved place, after 8t).
  scene:play(v_part2:animate():move_to(v_part2_home):shift(m.LEFT))
  scene:play(m.FadeIn(q_marks))
  scene:wait()
  scene:play(m.FadeOut(q_marks), m.FadeIn(t_cubed), v_part2:animate():shift(m.DOWN + m.RIGHT))
  scene:play(m.ReplacementTransform(t_cubed:copy(), three_t_squared, { path_arc = -math.pi / 6, run_time = 2 }))
  scene:wait()
  scene:play(m.FadeIn(third))
  scene:play(m.FadeOut(three))
  scene:wait(2)
  scene:play(m.Write(neg))
  scene:play(m.FadeOut(t_sq), v_part2:animate():shift(m.UP + m.LEFT))
  scene:wait(2)

  -- combine
  scene:section('Together', { source = 742 })
  scene:play(m.Restore(v_part1), m.Restore(v_part2),
    four_t_squared:animate():scale(2):next_to(neg_third_t_cubed, m.LEFT),
    m.FadeOut(arcs_copy), m.FadeOut(words_copy), { run_time = 2 })
  pi_creature:change_mode('happy')
  scene:wait(2)

  -- add_plus_C
  scene:section('Plus a constant', { source = 752 })
  local s_group = m.VGroup(four_t_squared, neg_third_t_cubed)
  local plus_Cs = {}
  for k = 1, 7 do
    plus_Cs[k] = m.Tex('+' .. k):set_color(m.YELLOW)
    plus_Cs[k]:move_to(s_group, m.RIGHT)
  end
  local plus_C = plus_Cs[1]
  pi_creature:change_mode('sassy')
  scene:wait()
  scene:play(s_group:animate():next_to(plus_C:copy(), m.LEFT), m.GrowFromCenter(plus_C))
  scene:wait()
  for k = 2, 7 do
    scene:play(m.Transform(plus_C, plus_Cs[k]))
    scene:wait()
  end
end
