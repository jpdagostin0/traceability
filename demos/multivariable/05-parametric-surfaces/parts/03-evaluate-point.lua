-- Evaluating the function at one input, (t, s) = (0, pi): cos 0 = 1,
-- sin 0 = 0, cos pi = -1, sin pi = 0, so the output is (2, 0, 0), the point
-- two units along the x-axis.
--
-- Built from the captions (the video has no 3b1b/videos Scene class: it is
-- Grant Sanderson's Khan Academy blackboard lesson).
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

local t, s, v = S.t, S.s, S.v

return function(scene)
  scene:section('Evaluate at one input', { source = 42 })
  scene:clear()
  scene:set_camera_orientation(S.FLAT_VIEW)
  local formula = S.formula({ at = { 0, 3.0, 0 }, scale = 0.83 })
  scene:add(formula)
  scene:wait(2)

  local AT = { 0, -1.5, 0 }
  local lhs = '\\vec F(' .. t('0') .. ', ' .. s('\\pi') .. ')'
  local function step(top, middle, bottom)
    return S.column(lhs, { top, middle, bottom }, { at = AT, scale = 0.93 })
  end

  scene:section('t = 0 and s = pi', { source = 51 })
  local t_value = S.note(t('t') .. ' = ' .. t('0'))
  local s_value = S.note(s('s') .. ' = ' .. s('\\pi'))
  m.VGroup(t_value, s_value):arrange(m.RIGHT, 1.2):move_to({ 0, 0.9, 0 })
  scene:play(m.Write(t_value))
  scene:wait(8)
  scene:play(m.Write(s_value))
  scene:wait(3)

  scene:section('Plug them in', { source = 68 })
  local e = S.entries(t('0'), s('\\pi'))
  local shown = step(e[1], e[2], e[3])
  scene:play(m.TransformFromCopy(formula, shown, { run_time = 1.5 }))

  scene:section('cos 0 = 1', { source = 71 })
  local top1 = '3\\cdot' .. v('1') .. ' + ' .. v('1') .. '\\cdot\\cos ' .. s('\\pi')
  scene:play(m.Transform(shown, step(top1, e[2], e[3]), { run_time = 1.5 }))
  scene:wait(2)

  scene:section('sin 0 = 0', { source = 79 })
  local mid1 = '3\\cdot' .. v('0') .. ' + ' .. v('0') .. '\\cdot\\cos ' .. s('\\pi')
  scene:play(m.Transform(shown, step(top1, mid1, e[3]), { run_time = 1.5 }))
  scene:wait(2)

  scene:section('cos pi = -1', { source = 88 })
  local top2 = '3\\cdot' .. v('1') .. ' + ' .. v('1') .. '\\cdot(' .. v('-1') .. ')'
  local mid2 = '3\\cdot' .. v('0') .. ' + ' .. v('0') .. '\\cdot(' .. v('-1') .. ')'
  scene:play(m.Transform(shown, step(top2, mid1, e[3]), { run_time = 1.5 }))
  scene:wait(2.5)
  scene:play(m.Transform(shown, step(top2, mid2, e[3]), { run_time = 1.5 }))

  scene:section('sin pi = 0', { source = 97 })
  scene:play(m.Transform(shown, step(top2, mid2, v('0')), { run_time = 1.5 }))
  scene:wait(3)

  scene:section('The top is two', { source = 106 })
  scene:play(m.Indicate(shown.rows[1], { color = m.YELLOW, run_time = 1.5 }))
  scene:wait(4)
  scene:play(m.Transform(shown, step(v('2'), mid2, v('0')), { run_time = 1.5 }))

  scene:section('The rest is zero', { source = 115 })
  scene:play(m.Indicate(shown.rows[2], { color = m.YELLOW, run_time = 1.5 }))
  scene:wait(1.5)
  scene:play(m.Transform(shown, step(v('2'), v('0'), v('0')), { run_time = 1.5 }))
  scene:wait(1)

  -- The output as a point in space.
  scene:section('Two along the x-axis', { source = 122 })
  local axes, labels = S.axes()
  local corner = formula:copy():scale(S.TOP_SCALE / 0.83):to_corner(m.UL, 0.3)
  local result = S.under(S.column(lhs, { v('2'), v('0'), v('0') }, { scale = 0.67 }), corner)
  scene:play(
    m.FadeOut(t_value), m.FadeOut(s_value),
    formula:animate():scale(S.TOP_SCALE / 0.83):to_corner(m.UL, 0.3),
    m.Transform(shown, result),
    { run_time = 1.5 })
  scene:move_camera(S.view(S.GRAPH_VIEW, { run_time = 2.5,
    added_anims = { m.Create(axes, { run_time = 2.5 }), m.FadeIn(labels) } }))
  local P = S.F(0, math.pi)
  local dot = m.Dot(P, { color = m.YELLOW, radius = 0.1 })
  local dot_label = m.Tex('(2, 0, 0)', { font_size = 48, color = m.YELLOW }):move_to({ P[1], P[2], P[3] + 0.55 })
  scene:play(m.FadeIn(dot, { scale = 3 }), m.FadeIn(dot_label))
  scene:wait(4)
  scene:play(m.Flash(P, { color = m.YELLOW }))

  scene.state = { formula = formula, shown = shown, axes = axes, labels = labels, dot = dot, dot_label = dot_label }
end
