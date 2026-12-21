-- Evaluate at one input: f(0, pi) = (2, 0, 0), a point on the x-axis.
--
-- The video writes the evaluation under the formula on its board and marks
-- the point in the grapher on the left; 3b1b/videos has no Scene class for
-- it, so this part is built from the video and its captions in manim style.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

local t, s, v = S.t, S.s, S.v

return function(scene)
  local st = scene.state
  local formula = st.formula
  scene:section('Evaluate at one input', { source = 42 })
  scene:play(m.Indicate(formula.lhs, { color = m.YELLOW }))
  scene:wait(1)

  local lhs = 'f(' .. t('0') .. ', ' .. s('\\pi') .. ')'
  local function step(top, middle, bottom)
    return S.under(S.column(lhs, { top, middle, bottom }, { scale = 0.8 }), formula)
  end

  -- The video writes "f(0," and then the pi.
  scene:section('t = 0 and s = pi', { source = 51 })
  local e = S.entries(t('0'), s('\\pi'))
  local shown = step(e[1], e[2], e[3])
  local t_value = m.Tex('f(0,', { font_size = 48 }):scale(0.8)
  t_value:move_to(shown.lhs, m.LEFT)
  t_value:fix_in_frame()
  local s_value = m.Tex('\\pi)', { font_size = 48 }):scale(0.8)
  s_value:next_to(t_value, m.RIGHT, 0.1)
  s_value:fix_in_frame()
  scene:play(m.Write(t_value))
  scene:wait(8)
  scene:play(m.Write(s_value))
  scene:wait(3)

  scene:section('Plug them in', { source = 68 })
  scene:play(m.FadeOut(t_value), m.FadeOut(s_value), m.TransformFromCopy(formula, shown, { run_time = 1.5 }))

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

  -- The output as a point in space, in the grapher on the left.
  scene:section('Two along the x-axis', { source = 122 })
  scene:play(m.Indicate(shown, { color = m.YELLOW, scale_factor = 1.05 }), { run_time = 1.5 })
  scene:wait(2.5)
  local P = S.F(0, math.pi)
  local dot = m.Dot(P, { color = m.BLUE_A, radius = 0.2 })
  local dot_label = m.Tex('(2, 0, 0)', { font_size = 40, color = m.YELLOW })
  dot_label:fix_in_frame()
  dot_label:move_to({ S.PANEL_X, -2.2, 0 })
  scene:play(m.FadeIn(dot, { scale = 3 }), m.FadeIn(dot_label))
  scene:wait(4)
  scene:play(m.Flash(P, { color = m.YELLOW }))

  st.shown, st.dot, st.dot_label = shown, dot, dot_label
end
