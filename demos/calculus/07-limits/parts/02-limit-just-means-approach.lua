-- LimitJustMeansApproach: the limit of ((2 + dx)^3 - 2^3) / dx as dx
-- approaches 0, evaluated at dx = 0.1, 0.01, ... 0.0000001. A
-- PiCreatureScene with a stand-in Mortimer.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local dx_color = m.GREEN
local max_num_zeros = 7

local function get_expression(dx)
  local result = m.Tex('{(2 + ', dx, ')^3 - 2^3 \\over', dx .. '}')
  result:set_color_by_tex(dx, dx_color)
  return result
end

local function get_limit_expression()
  local lim = m.Tex('\\lim_', '{dx', ' \\to 0}')
  lim:set_color_by_tex('dx', dx_color)
  local ratio = get_expression('dx')
  ratio:next_to(lim, m.RIGHT)
  return m.VGroup(lim, ratio)
end

local function get_evaluated_expressions()
  local result = m.VGroup()
  for num_zeros = 1, max_num_zeros do
    local dx_str = '0.' .. string.rep('0', num_zeros) .. '1'
    local dx = tonumber(dx_str)
    local ratio = ((2 + dx) ^ 3 - 2 ^ 3) / dx
    local group = m.VGroup(get_expression(dx_str), m.Tex('='), m.Tex(string.format('%.6f\\dots', ratio)))
    group:arrange(m.RIGHT)
    result:add(group)
  end
  return result
end

return function(scene)
  scene:section('A limit just means approach', { source = 25 })
  scene:clear()
  local pi_creature = m.Mortimer():to_corner(m.DL)
  local limit_expression = get_limit_expression()
  limit_expression:shift(m.LEFT * 2)
  limit_expression:to_edge(m.UP)

  local evaluated = get_evaluated_expressions()
  evaluated:next_to(limit_expression, m.DOWN, m.LARGE_BUFF)
  local first = evaluated[1]
  local brace = m.Brace(first[first:len()], m.DOWN)
  local question = m.TexText("What does this ``approach''?")
  question:next_to(brace, m.DOWN)

  local point = m.VectorizedPoint(limit_expression:get_right())
  local expression = m.VGroup(limit_expression[2]:copy(), point, point:copy())
  scene:add(pi_creature, limit_expression)
  pi_creature:change_mode('raise_right_hand')
  for k = 1, evaluated:len() do
    local next_expression = evaluated[k]
    next_expression:move_to(first, m.RIGHT)
    scene:play(m.Transform(expression, next_expression, { lag_ratio = 0.5 }),
      pi_creature:animate():look_at(next_expression[next_expression:len()]))
    if k == 1 then
      scene:play(m.GrowFromCenter(brace), m.Write(question))
    end
    scene:wait(0.5)
  end
  scene:wait(2)
end
