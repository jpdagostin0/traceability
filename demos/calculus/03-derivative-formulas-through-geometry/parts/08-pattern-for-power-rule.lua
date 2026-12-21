-- PatternForPowerRule: d(x^n)/dx = n x^(n-1) for n = 1..5, the power rule,
-- and the exponent hopping down in front.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local NUM_EXPONENTS = 5

return function(scene)
  scene:section('A pattern', { source = 414 })
  scene:clear()
  local s = m.PiCreatureScene(scene)
  local pi = s.pi_creature
  scene:add(pi)

  -- introduce_pattern
  local colors = m.color_gradient({ m.BLUE_D, m.YELLOW }, NUM_EXPONENTS)
  local derivatives = m.VGroup()
  for exponent = 1, NUM_EXPONENTS do
    -- Only x^n is coloured (manim's derivative[0][2:4]).
    local hex = string.format('#%06X', colors[exponent])
    local d = m.Tex('\\frac{d({\\textcolor{' .. hex .. '}{x^' .. exponent .. '}})}{dx} = ',
      string.format('%d x^{%d}', exponent, exponent - 1))
    derivatives:add(d)
  end
  derivatives:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  derivatives:set_height(m.FRAME_HEIGHT - 1)
  derivatives:to_edge(m.LEFT)

  scene:play(m.FadeIn(derivatives[1]))
  for k = 1, NUM_EXPONENTS - 1 do
    local moving = derivatives[k]:copy()
    scene:play(m.Transform(moving, derivatives[k + 1]))
    scene:remove(moving)
    scene:add(derivatives[k + 1])
  end
  s:change_mode('thinking')
  scene:wait()
  for k = NUM_EXPONENTS - 1, NUM_EXPONENTS do
    local derivative = derivatives[k]
    derivative:save_state()
    scene:play(derivative:animate():scale(2):next_to(derivative, m.RIGHT, m.SMALL_BUFF, m.DOWN))
    scene:wait(2)
    scene:play(m.Restore(derivative))
  end

  -- generalize_pattern
  scene:section('The power rule', { source = 438 })
  local power_rule = m.Tex('\\frac{d (x^n)}{dx} = ', 'nx^{n-1}')
  local title = m.TexText("``Power rule''")
  title:next_to(power_rule, m.UP, m.MED_LARGE_BUFF)
  local lines = m.VGroup()
  local copies = m.VGroup()
  for k = 1, NUM_EXPONENTS do
    lines:add(m.Line(derivatives[k]:get_right(), power_rule:get_left(), { buff = m.MED_SMALL_BUFF, color = colors[k] }))
    copies:add(derivatives[k][1]:copy())
  end
  local targets = m.VGroup()
  for _ = 1, NUM_EXPONENTS do targets:add(power_rule[1]:copy()) end
  scene:play(m.Transform(copies, targets, { lag_ratio = 0.5 }), m.Create(lines, { lag_ratio = 0.5 }), { run_time = 2 })
  scene:remove(copies)
  scene:add(power_rule[1])
  scene:wait()
  scene:play(m.Write(power_rule[2]))
  scene:wait()
  scene:play(m.Write(title), pi:animate():change_mode('speaking'))
  scene:wait()

  -- show_hopping
  scene:section('The exponent hops down', { source = 449 })
  s:change_mode('tired')
  for exp = 2, NUM_EXPONENTS do
    local color = colors[exp]
    -- manim's parts 'x^', '2' as 'x', '^{2}': a lone 'x^' is not valid TeX here.
    local form = m.Tex('x', '^{' .. exp .. '}', '\\rightarrow', tostring(exp), 'x', '^{' .. (exp - 1) .. '}')
    form:set_color(color)
    form:to_corner(m.UR, m.LARGE_BUFF)
    local lhs = m.VGroup(form[1], form[2])
    local lhs_copy = lhs:copy()
    local arrow = form[3]
    scene:play(m.Write(lhs))
    scene:play(lhs_copy[1]:animate():move_to(form[5]), lhs_copy[2]:animate():move_to(form[5]), m.Write(arrow))
    scene:wait()
    scene:play(m.ReplacementTransform(lhs_copy[2], form[4], { path_arc = math.pi, rate_func = m.running_start }),
      m.FadeIn(form[6], { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))
    scene:remove(lhs_copy[1])
    scene:add(form[5])
    scene:wait()
    scene:play(pi:animate():change('hesitant', form))
    scene:play(m.FadeOut(form))
  end
end
