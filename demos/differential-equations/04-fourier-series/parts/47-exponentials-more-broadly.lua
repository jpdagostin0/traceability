-- ExponentialsMoreBroadly (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Exponentials more broadly: e^{it} walks the unit circle, and the
-- exponential of the rotation matrix does the same in a vector field.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Exponentials more broadly', { source = 1433 })
  scene:clear()
  local LP = string.format('#%06X', m.interpolate_color(m.PINK, m.WHITE, 0.25))
  local t, n = '{\\textcolor{' .. LP .. '}{t}}', '{\\textcolor{' .. C.YELLOW .. '}{n}}'
  local formula = m.Tex('f(' .. t .. ') = \\sum_{n = -\\infty}^\\infty c_' .. n .. ' e^{' .. n .. ' \\cdot 2\\pi i ' .. t
    .. '}', { display = true })
  formula:scale(1.5)
  formula:to_edge(m.UP)
  formula:add_background_rectangle()
  local plane = m.ComplexPlane({ x_range = { -4, 4, 1 }, y_range = { -2, 2, 1 }, x_length = 16, y_length = 8 })
  scene:play(m.FadeInFromDown(formula))
  scene:wait()
  scene:add(plane, formula)
  local f_target = formula:copy():scale(0.7):to_corner(m.UL)
  scene:play(m.Transform(formula, f_target), m.Create(plane))

  -- pull_out_complex_exponent
  local angle = m.ValueTracker(0)
  local circle = m.always_redraw(function()
    local a = angle:get_value()
    if a <= 0 then return nil end
    return m.Arc({ radius = 2, angle = a, color = m.YELLOW })
  end)
  local dot = m.always_redraw(function()
    local a = angle:get_value()
    return m.Dot(m.vec(2 * math.cos(a), 2 * math.sin(a), 0))
  end)
  local c_exp = m.always_redraw(function()
    local a = angle:get_value()
    return m.Tex('e^{i' .. t .. '}'):scale(1.5):next_to(m.vec(2 * math.cos(a), 2 * math.sin(a), 0), m.UR, m.SMALL_BUFF)
  end)
  scene:play(m.GrowFromCenter(dot), m.FadeIn(c_exp))
  scene:add(circle)
  scene:play(m.ChangeValue(angle, 2 * math.pi), { run_time = 4 })
  scene:wait()

  -- show_matrix_exponent
  local m_exp = m.Tex('\\text{exp}\\left(\\begin{bmatrix} 0 & -1 \\\\ 1 & 0 \\end{bmatrix}' .. t .. '\\right) = '
    .. '\\begin{bmatrix} \\cos(' .. t .. ') & -\\sin(' .. t .. ') \\\\ \\sin(' .. t .. ') & \\cos(' .. t
    .. ') \\end{bmatrix}', { display = true })
  m_exp:to_corner(m.UL)
  m_exp:add_background_rectangle()
  local field = m.VectorField(function(p) return m.vec(-p[2], p[1], 0) end, { max_magnitude = 7, delta_x = 0.5,
    delta_y = 0.5, length_func = function(norm) return 0.35 * m.sigmoid(norm) end })
  scene:play(m.FadeInFromDown(m_exp), m.FadeOut(formula, { shift = m.UP }), m.FadeOut(c_exp))
  scene:remove(m_exp)
  scene:add(field, m_exp)
  scene:play(m.Create(field, { lag_ratio = 0.001 }))
  scene:play(m.ChangeValue(angle, 4 * math.pi, { rate_func = m.linear }), { run_time = 2 * math.pi })
  scene:wait()
end
