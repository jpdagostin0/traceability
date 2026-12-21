-- LowerBound: the integral from 0 to 0 is 0, which picks the constant:
-- the integral is the antiderivative at T minus its value at 0; from 0 to 8
-- that is 85.33, from 1 to 7 the difference of its values at 7 and 1, and
-- a constant added to the antiderivative cancels.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'
local D = require 'parts.variable-area'

local p

local function get_integral(lower_bound, upper_bound)
  local result = m.Tex('\\int', '^' .. upper_bound, '_' .. lower_bound, 't(8-t)', '\\,dt')
  result:next_to(p.axes.graph_origin, m.RIGHT, m.MED_LARGE_BUFF)
  result:to_edge(m.UP)
  return result
end

local function get_antiderivative_difference(lower_bound, upper_bound, integral)
  local parts = {}
  for k, bound in ipairs({ upper_bound, lower_bound }) do
    local s = tonumber(bound) and ('(' .. bound .. ')') or bound
    -- \left( ... \right) in the source: parentheses as tall as the 1/3.
    local part = m.Tex('\\bigg(', '4', s, '^2', '-', '\\frac{1}{3}', s, '^3', '\\bigg)')
    part:set_color_by_tex(s, m.YELLOW, { substring = false })
    parts[k] = part
  end
  local result = m.VGroup(m.Tex('='), parts[1], m.Tex('-'), parts[2])
  result.left_part, result.right_part = parts[1], parts[2]
  result:arrange(m.RIGHT)
  result:scale(0.9)
  result:next_to(integral or p.integral, m.RIGHT)
  return result
end

return function(scene)
  scene:section('The lower bound', { source = 788 })
  scene:clear()
  p = D.setup(scene, { graph_origin = m.DOWN * 2.5 + m.LEFT * 6 })
  local A = p.A

  -- add_integral_and_area
  A.area = A:get_area(0, 6)
  p.integral = get_integral('0', 'T')
  scene:remove(p.axes.x_axis.numbers)
  scene:add(A.area, p.integral)
  A:add_T_label(6, { run_time = 0 })

  -- mention_lower_bound
  local lower_bound = p.integral[3]
  local circle = m.Circle({ color = m.YELLOW })
  circle:replace(lower_bound)
  circle:scale(3)
  local zero_label = lower_bound:copy()
  scene:play(m.Create(circle))
  scene:play(m.Indicate(lower_bound))
  scene:play(zero_label:animate():scale(1.5):next_to(p.axes.graph_origin, m.DOWN, m.MED_LARGE_BUFF), m.FadeOut(circle))
  scene:wait()

  -- drag_right_endpoint_to_zero
  scene:section('From 0 to 0 is 0', { source = 798 })
  local zero_integral = get_integral('0', '0')
  zero_integral[2]:set_color(m.YELLOW)
  local zero_int_bounds = { zero_integral[2], zero_integral[3] }
  p.integral:save_state()
  local equals_zero = m.Tex('=0'):next_to(zero_integral, m.RIGHT):set_color(m.GREEN)
  A:change_area_bounds(0, 0, { run_time = 3 })
  scene:play(m.ReplacementTransform(zero_label:copy(), equals_zero))
  scene:play(m.Transform(p.integral, zero_integral))
  scene:wait(2)
  for _, bound in ipairs(zero_int_bounds) do
    local c = m.Circle({ color = m.YELLOW }):replace(bound)
    c:scale(3)
    scene:play(m.Create(c))
    scene:play(m.FadeOut(c))
  end
  scene:wait(2)
  A:change_area_bounds(0, 5)
  scene:play(m.Restore(p.integral), m.FadeOut(equals_zero))

  -- write_antiderivative_difference
  scene:section('Antiderivative minus its value at 0', { source = 811 })
  local antideriv_diff = get_antiderivative_difference('0', 'T')
  local equals, at_T, minus, at_zero = antideriv_diff[1], antideriv_diff[2], antideriv_diff[3], antideriv_diff[4]
  local integral_at_eight = get_integral('0', '8')
  local diff_at_eight = get_antiderivative_difference('0', '8', integral_at_eight)
  local at_eight = diff_at_eight.left_part
  local at_T_brace = m.Brace(at_T, m.DOWN)
  local antideriv_text = at_T_brace:get_text('Antiderivative'):set_color(m.MAROON_B)
  local big_brace = m.Brace(m.VGroup(at_T, at_zero), m.DOWN)
  local cancel_text = big_brace:get_text('Cancels when $T=0$'):scale(0.8)
  local at_zero_brace = m.Brace(at_zero, m.DOWN)
  local happens_to_be_zero = at_zero_brace:get_text('Happens to equal 0'):scale(0.8)
  scene:play(m.Write(equals), m.Write(at_T))
  scene:play(m.GrowFromCenter(at_T_brace), m.Write(antideriv_text, { run_time = 2 }))
  A:change_area_bounds(0, 5.5, { rate_func = m.there_and_back })
  scene:wait()
  scene:play(m.ReplacementTransform(at_T:copy(), at_zero), m.Write(minus))
  scene:wait()
  scene:play(m.ReplacementTransform(at_T_brace, big_brace), m.ReplacementTransform(antideriv_text, cancel_text))
  A:change_area_bounds(0, 0, { run_time = 4 })
  scene:wait()
  scene:section('Here it happens to be 0', { source = 837 })
  scene:play(m.ReplacementTransform(big_brace, at_zero_brace), m.ReplacementTransform(cancel_text, happens_to_be_zero))
  scene:wait(2)
  scene:section('The whole trip: 85.33', { source = 847 })
  A:change_area_bounds(0, 8, { run_time = 2 })
  local zero_group = m.VGroup(at_zero_brace, happens_to_be_zero)
  scene:play(m.Transform(p.integral, integral_at_eight), m.Transform(antideriv_diff, diff_at_eight),
    zero_group:animate():shift(diff_at_eight[4]:get_center() - at_zero:get_center()))
  local at_eight_brace = m.Brace(at_eight, m.DOWN)
  local value_at_eight = at_eight_brace:get_text(string.format('%.2f', V.s_func(8)))
  scene:play(m.GrowFromCenter(at_eight_brace), m.Write(value_at_eight))
  scene:wait(2)
  scene:play(m.FadeOut(at_eight_brace), m.FadeOut(value_at_eight), m.FadeOut(zero_group))

  -- show_alternate_antiderivative_difference
  scene:section('From 1 to 7', { source = 863 })
  local new_integral = get_integral('1', '7')
  local new_diff = get_antiderivative_difference('1', '7')
  local numbers = {}
  for k, d in ipairs({ 1, 7 }) do
    numbers[k] = m.Tex(tostring(d)):next_to(p.axes:c2p(d, 0), m.DOWN, m.MED_LARGE_BUFF)
  end
  for _, tex_mob in ipairs({ new_integral, new_diff[2], new_diff[4], numbers[1], numbers[2] }) do
    tex_mob:set_color_by_tex('1', m.RED)
    tex_mob:set_color_by_tex('7', m.GREEN)
    tex_mob:set_color_by_tex('\\frac{1}{3}', m.WHITE)
  end
  A:change_area_bounds(1, 7, { run_time = 2 })
  scene:play(A.T_label_group[1]:animate():set_fill(nil, 0), m.FadeIn(numbers[1]), m.FadeIn(numbers[2]))
  scene:play(m.Transform(p.integral, new_integral), m.Transform(antideriv_diff, new_diff))
  scene:wait(3)
  for _, k in ipairs({ 2, 4 }) do
    scene:play(m.Indicate(antideriv_diff[k], { scale_factor = 1.1 }))
    scene:wait()
  end

  -- add_constant_to_antiderivative
  scene:section('A constant cancels', { source = 885 })
  local plus_fives = m.VGroup(m.Tex('+5'), m.Tex('+5')):set_color(m.YELLOW)
  plus_fives[1]:next_to(antideriv_diff[2], m.DOWN)
  plus_fives[2]:next_to(antideriv_diff[4], m.DOWN)
  local group = m.VGroup(plus_fives[1], antideriv_diff[3]:copy(), plus_fives[2])
  scene:play(m.Write(plus_fives, { run_time = 2 }))
  scene:wait(2)
  scene:play(group:animate():arrange(m.RIGHT):next_to(antideriv_diff, m.DOWN, m.MED_LARGE_BUFF))
  scene:wait()
  scene:play(m.FadeOut(group, { run_time = 2 }))
  scene:wait()
end
