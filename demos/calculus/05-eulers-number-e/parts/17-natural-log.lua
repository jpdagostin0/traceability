-- NaturalLog: for every base the mystery constant is the natural log of
-- the base: 0.6931... = ln(2) because e^0.6931... = 2, and so on.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function get_expression(base)
  local e = m.Tex('{d(', string.format('%d^', base), 't', ')', '\\over \\,', 'dt}', '=',
    string.format('%d^', base), 't', string.format('(%.4f\\dots)', math.log(base)))
  e:set_color_by_tex('t', m.YELLOW)
  e:set_color_by_tex('dt', m.GREEN)
  e:set_color_by_tex('\\dots', m.BLUE)
  local brace = m.Brace(e[10], m.UP)
  local brace_text = brace:get_tex(string.format('\\ln(%d)', base))
  brace_text:set_color(m.BLUE)
  for _, mob in ipairs({ brace, brace_text }) do mob:set_opacity(0) end
  e:add(brace, brace_text)
  return e
end

local function show_natural_loggedness(scene, expression)
  local base, constant = expression[2], expression[10]
  local log_constant, exp_constant = constant:copy(), constant:copy()
  local log_base, exp_base = base:copy(), base:copy()
  local log_equals, exp_equals = m.Tex('='), m.Tex('=')
  local ln = m.Tex('\\ln(', '2', ')')
  log_base:move_to(ln[2])
  ln = m.VGroup(ln[1], ln[3])
  log_equals:next_to(ln, m.LEFT)
  log_constant:next_to(log_equals, m.LEFT)
  local log_expression = m.VGroup(ln, log_constant, log_equals, log_base)

  local e = m.Tex('e')
  exp_constant:scale(0.7)
  exp_constant:next_to(e, m.UR, 0)
  exp_base:next_to(exp_equals, m.RIGHT)
  m.VGroup(exp_base, exp_equals):next_to(m.VGroup(e, exp_constant), m.RIGHT, nil, m.DOWN)
  local exp_expression = m.VGroup(e, exp_constant, exp_equals, exp_base)
  log_expression:to_edge(m.RIGHT):shift(m.UP)
  exp_expression:to_edge(m.RIGHT):shift(m.DOWN)

  scene:play(m.ReplacementTransform(base:copy(), log_base), m.ReplacementTransform(constant:copy(), log_constant),
    { run_time = 2 })
  scene:play(m.Write(ln), m.Write(log_equals))
  scene:wait()
  scene:play(m.ReplacementTransform(log_expression:copy(), exp_expression, { run_time = 2 }))
  scene:wait(2)
  local ln_a = expression[12]
  local brace = expression[11]
  scene:play(m.FadeOut(brace), m.FadeOut(constant),
    ln_a:animate():set_opacity(1):move_to(constant, m.LEFT):set_color(m.BLUE))
  scene:wait()
  scene:play(m.FadeOut(log_expression), m.FadeOut(exp_expression))
  scene:wait()
end

return function(scene)
  scene:section('The natural log of the base', { source = 643 })
  scene:clear()
  local expressions = m.VGroup(get_expression(2), get_expression(3), get_expression(7))
  expressions:arrange(m.DOWN, m.MED_SMALL_BUFF)
  expressions:to_edge(m.LEFT)
  scene:play(m.FadeIn(m.VGroup(expressions[1], expressions[2], expressions[3]), { run_time = 3, lag_ratio = 0.5 }))
  scene:wait()
  local shows = {}
  for i = 1, 3 do
    shows[#shows + 1] = expressions[i][11]:animate():set_opacity(1)
    shows[#shows + 1] = expressions[i][12]:animate():set_opacity(1)
  end
  shows[#shows + 1] = { run_time = 2 }
  scene:play(unpack(shows))
  scene:wait()
  -- The video works through ln(2) and then names the other constants at
  -- once (the original goes through 2, 7 and 3 alike).
  show_natural_loggedness(scene, expressions[1])
  local rest = {}
  for _, i in ipairs({ 3, 2 }) do
    local e = expressions[i]
    rest[#rest + 1] = m.FadeOut(e[11])
    rest[#rest + 1] = m.FadeOut(e[10])
    rest[#rest + 1] = e[12]:animate():move_to(e[10], m.LEFT):set_color(m.BLUE)
  end
  scene:play(unpack(rest))
  scene:wait()
end
