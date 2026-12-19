-- Holding s constant at pi and letting t run freely: the output simplifies
-- to (2 cos t, 2 sin t, 0), a circle of radius two through the first point.
--
-- Built from the captions (no 3b1b/videos Scene class: Grant Sanderson's
-- Khan Academy blackboard lesson); continues part 03's screen.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

local t, s, v = S.t, S.s, S.v

return function(scene)
  local st = scene.state
  scene:section('Hold one input constant', { source = 138 })
  scene:play(m.FadeOut(st.dot_label))
  scene:wait(2)

  scene:section('s stays at pi', { source = 161 })
  local s_fixed = S.note(s('s') .. ' = ' .. s('\\pi'), '\\ \\text{(constant)}')
  s_fixed:next_to(st.formula, m.DOWN, 0.3):align_to(st.formula, m.LEFT)
  scene:play(m.Write(s_fixed))
  scene:wait(1.5)

  scene:section('t ranges freely', { source = 165 })
  local t_free = S.note(t('t'), '\\ \\text{ranges freely}')
  t_free:next_to(s_fixed, m.DOWN, 0.2):align_to(s_fixed, m.LEFT)
  scene:play(m.Write(t_free))
  scene:wait(2)

  -- Rebuild the column for F(t, pi), row by row as on the board.
  local lhs = '\\vec F(' .. t() .. ', ' .. s('\\pi') .. ')'
  local rows = {
    '3\\cos ' .. t() .. ' + \\cos ' .. t() .. '\\cdot(' .. v('-1') .. ')',
    '3\\sin ' .. t() .. ' + \\sin ' .. t() .. '\\cdot(' .. v('-1') .. ')',
    v('0'),
  }
  local function column(entries)
    local c = S.column(lhs, entries, { scale = 0.55 })
    c:to_corner(m.UR, 0.3)
    c:fix_in_frame()
    return c
  end

  scene:section('Keep the values of s', { source = 180 })
  local col = column(rows)
  scene:play(m.FadeOut(st.shown), m.Write(col.lhs), m.Write(col.matrix.brackets))
  scene:wait(4)

  scene:section('3 cos t minus cos t', { source = 186 })
  scene:play(m.Write(col.rows[1], { run_time = 3 }))
  scene:wait(6)

  scene:section('3 sin t minus sin t', { source = 224 })
  scene:play(m.Write(col.rows[2], { run_time = 3 }))
  scene:wait(4)

  scene:section('The bottom stays zero', { source = 246 })
  scene:play(m.Write(col.rows[3]))

  scene:section('Two cos t, two sin t', { source = 249 })
  scene:play(m.Transform(col, column({ v('2') .. '\\cos ' .. t(), rows[2], v('0') }), { run_time = 1.5 }))
  scene:wait(5)
  scene:play(m.Transform(col, column({ v('2') .. '\\cos ' .. t(), v('2') .. '\\sin ' .. t(), v('0') }),
    { run_time = 1.5 }))
  scene:wait(3)

  -- As t runs, the output point runs around a circle of radius two.
  scene:section('A circle of radius two', { source = 272 })
  local tt = m.ValueTracker(0)
  local circle = S.t_curve(math.pi)
  local mover = m.always_redraw(function()
    return m.Dot(S.F(tt:get_value(), math.pi), { color = m.YELLOW, radius = 0.1 })
  end)
  scene:remove(st.dot)
  scene:add(mover)
  scene:play(m.Create(circle), m.ChangeValue(tt, 2 * math.pi), { run_time = 4, rate_func = m.linear })
  local radius = m.Line({ 0, 0, 0 }, { 0, 2, 0 }, { color = m.WHITE, stroke_width = 3 })
  local radius_label = m.Tex('2', { font_size = 36 }):move_to({ -0.35, 1, 0.3 })
  scene:play(m.Create(radius), m.FadeIn(radius_label))
  scene:wait(5.5)
  scene:play(m.Flash(S.F(0, math.pi), { color = m.YELLOW }))
  scene:wait(2)
  scene:play(m.FadeOut(radius), m.FadeOut(radius_label))

  st.s_fixed, st.t_free, st.column, st.t_circle, st.mover = s_fixed, t_free, col, circle, mover
end
