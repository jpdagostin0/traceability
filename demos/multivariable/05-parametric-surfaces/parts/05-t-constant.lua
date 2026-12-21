-- Holding t constant at 0 and letting s run freely: a circle of radius one
-- standing in the xz-plane around (3, 0, 0), through the same first point.
--
-- Built from the captions (no 3b1b/videos Scene class: Grant Sanderson's
-- Khan Academy blackboard lesson); continues part 04's screen.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

local t, s = S.t, S.s

return function(scene)
  local st = scene.state
  scene:section('Now t constant, s free', { source = 286 })
  local t_fixed = S.note(t('t') .. ' = ' .. t('0'), '\\ \\text{(constant)}')
  t_fixed:move_to(st.s_fixed, m.LEFT)
  local s_free = S.note(s('s'), '\\ \\text{ranges freely}')
  s_free:move_to(st.t_free, m.LEFT)
  -- The f(t, pi) work stays on the board, as in the video.
  scene:play(m.FadeOut(st.s_fixed), m.FadeOut(st.t_free))
  scene:play(m.Write(t_fixed))
  scene:wait(1)
  scene:play(m.Write(s_free))
  scene:wait(2)

  scene:section('Draw it', { source = 305 })
  local ss = m.ValueTracker(math.pi)
  local mover = m.always_redraw(function()
    return m.Dot(S.F(0, ss:get_value()), { color = m.BLUE_A, radius = 0.2 })
  end)
  scene:remove(st.mover)
  scene:add(mover)
  -- Drawn from s = pi, the shared point, once around.
  local drawn = m.ParametricCurve(function(u) return S.F(0, u) end,
    { t_range = { math.pi, 3 * math.pi }, samples = 64, color = S.S_COLOR, stroke_width = 5 })
  scene:play(m.Create(drawn), m.ChangeValue(ss, 3 * math.pi), { run_time = 4, rate_func = m.linear })
  scene:wait(1)

  scene:section('Why a circle?', { source = 309 })
  local center = m.Dot({ 3, 0, 0 }, { color = m.WHITE, radius = 0.06 })
  local radius = m.Line({ 3, 0, 0 }, { 3, 0, 1 }, { color = m.WHITE, stroke_width = 3 })
  local radius_label = m.Tex('1', { font_size = 48, color = m.YELLOW }):move_to({ 3.6, 0, 0.6 })
  scene:play(m.FadeIn(center), m.Create(radius), m.FadeIn(radius_label))
  scene:wait(5)
  scene:play(m.FadeOut(center), m.FadeOut(radius), m.FadeOut(radius_label))

  st.t_fixed, st.s_free, st.s_circle, st.mover = t_fixed, s_free, drawn, mover
end
