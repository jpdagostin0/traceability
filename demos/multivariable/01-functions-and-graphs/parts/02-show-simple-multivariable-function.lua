-- ShowSimpleMultivariableFunction: a function of many inputs with one
-- output, narrowed to two inputs, f(x, y). Ported from 3b1b's scene of that
-- name, with its C renamed f (the video's function) and its waits shortened
-- to the video's 11 s. ContinualChangingDecimal is a DecimalNumber redrawn
-- from a tracker that rises steadily through every play and wait.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy;
-- scene from _2017/gradient.py of github.com/3b1b/videos). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud

return function(scene, ctx)
  scene:section('Multiple inputs, single output', { source = 6 })
  scene:play(m.FadeOut(ctx.graph), m.FadeOut(ctx.axes), m.FadeOut(ctx.labels), { run_time = 0.75 })

  local scale_val = 1.5
  local func_tex = hud(m.Tex('f(', 'x_1,', 'x_2,', '\\dots,', 'x_n', ')', '='))
  func_tex:scale(scale_val)
  func_tex:shift(m.LEFT * 2)
  local alt_func_tex = hud(m.Tex('f(', 'x,', 'y', ')', '='))
  alt_func_tex:scale(scale_val)
  for _, tex in ipairs({ func_tex, alt_func_tex }) do
    tex:set_color_by_tex('f(', m.RED)
    tex:set_color_by_tex(')', m.RED)
  end
  alt_func_tex:move_to(func_tex, m.RIGHT)
  local inputs = m.VGroup(func_tex[2], func_tex[3], func_tex[4], func_tex[5])
  scene:add(func_tex)

  local many = {}
  for d = 1, 24 do many[d] = string.format('x_{%d}, ', d) end
  local many_inputs = hud(m.Tex(unpack(many)))
  many_inputs:set_width(m.FRAME_WIDTH - 1)
  many_inputs:to_edge(m.UP)

  -- Tex parts measure as the whole expression, so the brace spans the
  -- inputs' centres instead of their boxes.
  local first, last = func_tex[2]:get_center(), func_tex[5]:get_center()
  local span = m.Line(first + m.LEFT * 0.35, last + m.RIGHT * 0.35)
  span:align_to(func_tex, m.DOWN)
  local inputs_brace = hud(m.Brace(span, m.UP))
  inputs_brace:next_to(func_tex, m.UP, m.SMALL_BUFF)
  local inputs_brace_text = hud(inputs_brace:get_text('Multiple inputs'))

  -- The output: 1 + sin(t / 2), always changing.
  local value_tracker = m.ValueTracker(0)
  local function decimal_at(v)
    local d = m.DecimalNumber(1 + math.sin(v))
    d:scale(scale_val)
    d:next_to(alt_func_tex, m.RIGHT)
    return hud(d)
  end
  local decimal = m.always_redraw(function() return decimal_at(value_tracker:get_value()) end)
  scene:add(decimal)
  local output_brace = hud(m.Brace(decimal_at(0), m.DOWN))
  local output_brace_text = hud(output_brace:get_text('Single output'))

  -- always_shift(value_tracker, rate = 0.5): every play and wait moves it on.
  local function play(...)
    local anims = { ... }
    local run_time = 1
    for _, a in ipairs(anims) do
      if type(a) == 'table' and a.run_time and a.run_time > run_time then run_time = a.run_time end
    end
    anims[#anims + 1] = m.ChangeValue(value_tracker, value_tracker:get_value() + 0.5 * run_time,
      { run_time = run_time, rate_func = m.linear })
    scene:play(unpack(anims))
  end
  local function wait(t) play(m.Wait(t, { run_time = t })) end

  wait(0.25)
  play(m.GrowFromCenter(inputs_brace))
  play(m.Write(inputs_brace_text))
  play(m.GrowFromCenter(output_brace))
  play(m.Write(output_brace_text))
  wait(0.5)
  local firsts = {}
  for k = 1, 4 do firsts[k] = many_inputs[k] end
  local rest = {}
  for k = 5, 24 do rest[#rest + 1] = many_inputs[k] end
  play(
    m.ReplacementTransform(inputs, m.VGroup(unpack(firsts))),
    m.LaggedStartMap(m.FadeIn, m.VGroup(unpack(rest))),
    m.FadeOut(inputs_brace),
    m.FadeOut(inputs_brace_text)
  )
  local shifted = {}
  for k = 1, 24 do shifted[k] = many_inputs[k] end
  play(
    m.ReplacementTransform(func_tex[1], alt_func_tex[1]),
    m.Write(m.VGroup(alt_func_tex[2], alt_func_tex[3])),
    m.LaggedStartMap(function(mob, o) return m.FadeOutAndShift(mob, m.DOWN, o) end, m.VGroup(unpack(shifted)))
  )
  wait(0.25)

  ctx.function_screen = {
    func = m.VGroup(alt_func_tex[1], alt_func_tex[2], alt_func_tex[3], func_tex[6], func_tex[7]),
    decimal = decimal, output_brace = output_brace, output_brace_text = output_brace_text,
  }
end
