-- TryToAddInfinitelyManyPoints: lines up to sin x at every fraction of pi
-- pile into a sum that never ends, over infinity; the continuum from 0 to
-- pi; "Use an integral! ... Somehow".
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.sine'

local function gcd(a, b)
  while b ~= 0 do a, b = b, a % b end
  return a
end

return function(scene)
  scene:section('Infinitely many values', { source = 104 })
  scene:clear()
  local s = S.new({ max_denominator = 40 })
  S.add_graph_at_once(scene, s)

  -- try_to_add_infinitely_many_values
  local v_lines = m.VGroup()
  for denominator = 0, s.max_denominator - 1 do
    for numerator = 1, denominator - 1 do
      if gcd(numerator, denominator) == 1 then
        v_lines:add(s.axes:get_vertical_line_to_graph(numerator * math.pi / denominator, s.graph,
          { color = m.YELLOW, stroke_width = 6 / denominator }))
      end
    end
  end
  local ghost_lines = v_lines:copy():set_stroke(m.GREY)
  v_lines:generate_target()
  local plusses = m.VGroup()
  local sum_eq = m.VGroup()
  for i, line in ipairs(v_lines.target.submobjects) do
    sum_eq:add(line)
    if i <= 15 then
      local plus = m.Tex('+')
      plusses:add(plus)
      sum_eq:add(plus)
    end
  end
  local start_lines = m.VGroup(unpack(v_lines.target.submobjects, 1, 15))
  sum_eq:arrange(m.RIGHT)
  sum_eq:next_to(v_lines[1], m.UP, nil, m.LEFT)
  sum_eq:to_edge(m.UP, m.MED_SMALL_BUFF)
  local h_line = m.Line(m.LEFT, m.RIGHT, { color = m.WHITE })
  h_line:set_width(start_lines:get_width())
  h_line:next_to(sum_eq, m.DOWN, nil, m.LEFT)
  local infinity = m.Tex('\\infty'):next_to(h_line, m.DOWN)

  scene:play(m.Create(v_lines, { run_time = 3 }))
  scene:add(ghost_lines, v_lines)
  scene:wait(2)
  scene:play(m.MoveToTarget(v_lines, { run_time = 3, lag_ratio = 0.5 }), m.Write(plusses))
  scene:play(m.Create(h_line))
  scene:play(m.Write(infinity))
  scene:wait()

  -- show_continuum
  scene:section('A continuum', { source = 116 })
  local arrow = m.Arrow(m.ORIGIN, m.UP + m.LEFT, { color = m.RED })
  local input_range = m.Line(s.axes:c2p(s.bounds[1], 0), s.axes:c2p(s.bounds[2], 0), { color = m.RED })
  scene:play(m.FadeIn(arrow))
  scene:play(arrow:animate():next_to(input_range:get_start(), m.DR, m.SMALL_BUFF))
  scene:play(arrow:animate({ run_time = 3 }):next_to(input_range:get_end(), m.DR, m.SMALL_BUFF),
    m.Create(input_range, { run_time = 3 }))
  scene:play(arrow:animate({ run_time = 3 }):next_to(input_range:get_start(), m.DR, m.SMALL_BUFF))
  scene:play(m.FadeOut(arrow))
  scene:wait()

  -- mention_integral
  scene:section('Use an integral, somehow', { source = 128 })
  local randy = m.Randolph():to_edge(m.DOWN):shift(m.LEFT * 3)
  scene:play(m.FadeIn(randy))
  local bubble = randy:get_bubble('Use an integral!', { kind = 'thought' })
  randy:change_mode('hooray')
  scene:play(m.GrowFromCenter(bubble.shape), m.Write(bubble.content))
  scene:play(m.Blink(randy))
  local new_bubble = randy:get_bubble('Somehow...', { kind = 'thought' })
  scene:play(m.Transform(bubble.shape, new_bubble.shape), m.Transform(bubble.content, new_bubble.content),
    randy:animate():change_mode('shruggie'))
  scene:play(m.Blink(randy))
  scene:wait()
end
