-- AverageOfFiniteSet: lengths 1, 4, 2, 5 laid end to end sum to 12, and cut
-- into four equal pieces each is 12/4, their average.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The average of a finite set', { source = 93 })
  scene:clear()
  local lengths = { 1, 4, 2, 5 }
  local total = 0
  for _, l in ipairs(lengths) do total = total + l end
  local lines = m.VGroup()
  for _, l in ipairs(lengths) do lines:add(m.Line(m.ORIGIN, m.RIGHT * l)) end
  -- Color(BLUE).range_to(RED, 4): HSL steps, blue, green, yellow, red.
  for i, color in ipairs({ '#58C4DD', '#56E86C', '#E1F355', '#FC6255' }) do lines[i]:set_color(color) end
  lines:arrange(m.RIGHT)
  lines:generate_target()
  lines.target:arrange(m.RIGHT, 0)
  lines:shift(m.UP)
  lines.target:shift(m.UP)
  local brace = m.Brace(lines.target, m.UP)

  local labels = m.VGroup()
  for i, l in ipairs(lengths) do
    labels:add(m.Tex(tostring(l)):next_to(lines[i], m.UP):set_color(lines[i]:get_color()))
  end
  local symbols = m.VGroup(m.Tex('+'), m.Tex('+'), m.Tex('+'), m.Tex('='))
  symbols:set_fill(nil, 0)
  labels:generate_target()
  symbols:generate_target()
  symbols.target:set_fill(nil, 1)
  local sum_eq = m.VGroup()
  for i = 1, #lengths do sum_eq:add(labels.target[i], symbols.target[i]) end
  sum_eq:arrange(m.RIGHT)
  sum_eq:next_to(brace, m.UP)
  local sum_mob = m.Tex(tostring(total)):next_to(sum_eq, m.RIGHT)

  local left, right = lines.target:get_left(), lines.target:get_right()
  local dividing_lines = m.VGroup()
  for k = 0, #lengths do
    local p = left + (right - left) * (k / #lengths)
    dividing_lines:add(m.DashedLine(p + m.UP * m.MED_SMALL_BUFF, p + m.DOWN * m.MED_LARGE_BUFF))
  end
  local lower_braces, averages = m.VGroup(), m.VGroup()
  for i = 1, #lengths do
    local b = m.Brace(m.VGroup(dividing_lines[i], dividing_lines[i + 1]), m.DOWN)
    lower_braces:add(b)
    averages:add(b:get_text(string.format('$%d/%d$', total, #lengths)))
  end
  local circle = m.Circle({ color = m.YELLOW })
  circle:replace(averages[2], nil, true)
  circle:scale(1.5)

  scene:add(lines)
  scene:play(m.FadeIn(labels, { lag_ratio = 0.5, run_time = 3 }))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.MoveToTarget(lines), m.MoveToTarget(labels), m.MoveToTarget(symbols),
    { run_time = 2 })
  scene:play(m.Write(sum_mob))
  scene:wait()
  scene:play(m.Create(dividing_lines, { run_time = 2 }))
  local anims = {}
  for i = 1, #lengths do
    anims[#anims + 1] = m.Write(averages[i])
    anims[#anims + 1] = m.GrowFromCenter(lower_braces[i])
  end
  scene:play(unpack(anims))
  scene:play(m.Create(circle))
  scene:wait(2)
end
