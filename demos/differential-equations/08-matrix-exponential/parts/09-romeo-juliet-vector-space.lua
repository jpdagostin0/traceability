-- RomeoJulietVectorSpace: the two love scales become the axes of a state
-- space, one point (or arrow) holding both values, written as a column
-- vector; the point rotates, its velocity is the rate of change, and the
-- rule becomes d/dt v(t) = M v(t) with M the 90 degree rotation matrix.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.lovers'

local TAU = 2 * math.pi

return function(scene)
  scene:section('A state space', { source = 530 })
  scene:clear()
  -- Set up Romeo and Juliet
  local lovers = L.get_romeo_and_juliet()
  local romeo, juliet = lovers[1], lovers[2]
  lovers:set_height(2.0)
  lovers:arrange(m.LEFT, 3)
  local name_labels = L.get_name_labels(lovers, 36, 1.1)
  scene:add(romeo, juliet, name_labels)

  -- The phase space point: two trackers, then a rotation from time t_rot on.
  local px, py = m.ValueTracker(1), m.ValueTracker(-3)
  local t_rot, base = math.huge, { 0, 0 }
  local function get_psp()
    local t = m.frame_time(scene.time)
    if t >= t_rot then
      local a = 0.25 * (t - t_rot)
      return base[1] * math.cos(a) - base[2] * math.sin(a), base[1] * math.sin(a) + base[2] * math.cos(a)
    end
    return px:get_value(), py:get_value()
  end
  juliet.get_love = function() return (get_psp()) end
  romeo.get_love = function() return select(2, get_psp()) end

  -- Scales
  local juliet_scale = L.get_love_scale(juliet, m.LEFT, 'x', m.BLUE_B)
  local romeo_scale = L.get_love_scale(romeo, m.RIGHT, 'y', m.BLUE)
  local hearts = m.VGroup(L.heart_eyes(romeo), L.heart_eyes(juliet))
  scene:add(juliet_scale.number_line, juliet_scale.dot, juliet_scale.label, romeo_scale.number_line,
    romeo_scale.dot, romeo_scale.label, hearts)

  -- Animate in: a quarter turn about the origin.
  scene:play(m.UpdateFromAlphaFunc(m.VGroup(px, py), function(c, a)
    local ang = a * math.pi / 2
    c[1]:set_value(1 * math.cos(ang) + 3 * math.sin(ang))
    c[2]:set_value(1 * math.sin(ang) - 3 * math.cos(ang))
  end, { run_time = 3, rate_func = m.linear }))

  -- Transition to axes
  scene:section('Axes for the two loves', { source = 538 })
  local axes = m.Axes({ x_range = { -5, 5 }, y_range = { -5, 5 }, height = 7, width = 7,
    axis_config = { include_tip = false } })
  axes:set_x(-3)
  axes.x_axis:add_numbers({ -4, -2, 2, 4 }, { color = m.GREY_B })
  axes.y_axis:add_numbers({ -4, -2, 2, 4 }, { direction = m.LEFT })
  axes.x_axis.numbers:set_color(m.GREY_B)
  axes.y_axis.numbers:set_color(m.GREY_B)
  local targets = {}
  for _, pi in ipairs({ romeo, juliet }) do
    local t = pi:copy():set_height(0.75)
    local label = pi.name_label:copy():scale(0.5)
    local group = m.VGroup(t, label)
    group:arrange(m.DOWN, m.SMALL_BUFF)
    targets[pi] = group
  end
  targets[juliet]:next_to(axes.x_axis:get_right(), m.RIGHT)
  targets[romeo]:next_to(axes.y_axis:get_corner(m.UR), m.RIGHT)
  targets[romeo]:shift_onto_screen(m.MED_SMALL_BUFF)
  scene:remove(hearts, juliet_scale.dot, romeo_scale.dot)
  scene:play(m.LaggedStart(
    m.Transform(juliet_scale.number_line, axes.x_axis), m.FadeOut(juliet_scale.label),
    m.Transform(juliet, targets[juliet][1]), m.Transform(juliet.name_label, targets[juliet][2]),
    m.Transform(romeo_scale.number_line, axes.y_axis), m.FadeOut(romeo_scale.label),
    m.Transform(romeo, targets[romeo][1]), m.Transform(romeo.name_label, targets[romeo][2]),
    { run_time = 3 }))
  scene:remove(juliet_scale.number_line, romeo_scale.number_line)
  scene:add(axes)

  -- h_line and v_line
  local function psp_point() local x, y = get_psp(); return axes:c2p(x, y) end
  local ps_dot = m.always_redraw(function() return m.Dot(psp_point(), { color = m.BLUE }) end)
  local lines = m.always_redraw(function()
    local x, y = get_psp()
    return m.VGroup(m.Line(axes.x_axis:n2p(x), psp_point(), { color = m.BLUE_D, stroke_width = 2 }),
      m.Line(axes.y_axis:n2p(y), psp_point(), { color = m.BLUE_B, stroke_width = 2 }))
  end)
  local x0, y0 = get_psp()
  local x_dec = m.DecimalNumber(x0, { font_size = 24 })
  x_dec:next_to(m.VGroup(m.Dot(axes.y_axis:n2p(y0)), m.Dot(psp_point())), m.UP, m.SMALL_BUFF)
  local y_dec = m.DecimalNumber(y0, { font_size = 24 })
  y_dec:next_to(m.VGroup(m.Dot(axes.x_axis:n2p(x0)), m.Dot(psp_point())), m.RIGHT, m.SMALL_BUFF)
  local line_copies = m.VGroup(m.Line(axes.y_axis:n2p(y0), psp_point(), { color = m.BLUE_B, stroke_width = 2 }),
    m.Line(axes.x_axis:n2p(x0), psp_point(), { color = m.BLUE_D, stroke_width = 2 }))
  scene:play(m.ShowCreation(line_copies[1]), m.ShowCreation(line_copies[2]), m.FadeIn(x_dec), m.FadeIn(y_dec))
  scene:remove(line_copies)
  scene:add(lines, ps_dot)

  -- Add coordinates
  scene:section('Coordinates as a column vector', { source = 544 })
  local lhs = m.Matrix({ { 'x' }, { 'y' } }, { bracket_h_buff = m.SMALL_BUFF })
  local brackets = m.Matrix({ { '+0.00' }, { '+0.00' } })
  brackets:get_entries():set_opacity(0)
  local equation = m.VGroup(lhs, m.Tex('='), brackets)
  equation:arrange(m.RIGHT)
  equation:to_corner(m.UR)
  equation:shift(m.LEFT * m.MED_SMALL_BUFF)
  local entries = m.always_redraw(function()
    local x, y = get_psp()
    local g = m.VGroup()
    for i, v in ipairs({ x, y }) do
      local dec = m.DecimalNumber(v, { num_decimal_places = 2, include_sign = true, font_size = 36 })
      dec:move_to(brackets:get_entries()[i])
      g:add(dec)
    end
    return g
  end)
  scene:play(m.FadeIn(m.VGroup(lhs, equation[2])), m.FadeIn(brackets:get_brackets()),
    m.FadeOut(x_dec), m.FadeOut(y_dec))
  scene:add(entries)

  -- Play around in state space
  scene:play(L.move_psp(px, py, { 3, -2 }, { path_arc = 120 * m.DEGREES, run_time = 2 }))
  scene:play(L.move_psp(px, py, { -5, -2 }, { run_time = 2, rate_func = m.there_and_back }))
  scene:play(L.move_psp(px, py, { 3, 5 }, { run_time = 2, rate_func = m.there_and_back }))
  scene:play(L.move_psp(px, py, { 5, 3 }, { path_arc = -120 * m.DEGREES, run_time = 2 }))

  -- Arrow vs. dot
  scene:section('An arrow or a point', { source = 553 })
  local arrow = m.Arrow(axes:c2p(0, 0), axes:c2p(5, 3), { buff = 0, color = m.BLUE })
  scene:play(m.LaggedStart(m.FadeIn(arrow), m.FadeOut(ps_dot),
    m.ShowPassingFlash(arrow:copy():set_color(m.YELLOW), { run_time = 1, time_width = 0.5 }), { lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.LaggedStart(m.FadeIn(ps_dot), m.FadeOut(arrow), m.FlashAround(m.Dot(axes:c2p(5, 3)), { buff = 0.05 })))
  scene:wait()
  scene:play(m.FlashAround(equation))
  scene:play(L.move_psp(px, py, { 4, 3 }, { run_time = 2 }))
  scene:wait()

  -- Function of time
  scene:section('A function of time', { source = 565 })
  local new_lhs = m.Matrix({ { 'x(t)' }, { 'y(t)' } })
  new_lhs:match_height(lhs)
  new_lhs:move_to(lhs, m.RIGHT)
  scene:play(m.FadeTransform(lhs, new_lhs))
  -- Initialize rotation
  t_rot = scene.time
  base = { 4, 3 }
  scene:wait(2)

  -- Rate of change
  scene:section('The rate of change', { source = 568 })
  local deriv_lhs = m.Matrix({ { "x'(t)" }, { "y'(t)" } }, { bracket_h_buff = m.SMALL_BUFF })
  deriv_lhs:match_height(new_lhs)
  deriv_lhs:move_to(new_lhs)
  deriv_lhs:set_color(m.RED_B)
  local deriv_label = m.Text('Rate of change', { font_size = 24, color = m.RED_B })
  deriv_label:match_width(deriv_lhs)
  deriv_label:next_to(deriv_lhs, m.DOWN, m.SMALL_BUFF)
  local moving = m.VGroup(new_lhs, equation[2], brackets:get_brackets())
  local drop = m.DOWN * (2.0 * deriv_lhs:get_height())
  local shifted = m.always_redraw(function()
    local x, y = get_psp()
    local g = m.VGroup()
    for i, v in ipairs({ x, y }) do
      local dec = m.DecimalNumber(v, { num_decimal_places = 2, include_sign = true, font_size = 36 })
      dec:move_to(brackets:get_entries()[i])
      g:add(dec)
    end
    return g
  end)
  scene:remove(entries)
  scene:add(shifted)
  scene:play(m.FadeIn(deriv_lhs), m.Write(deriv_label, { run_time = 1 }), moving:animate():shift(drop),
    brackets:get_entries():animate():shift(drop))
  scene:wait(5)
  local deriv_vect = m.always_redraw(function()
    local x, y = get_psp()
    local start = axes:c2p(x, y)
    return m.Arrow(start, start + (axes:c2p(-0.5 * y, 0.5 * x) - axes:c2p(0, 0)), { buff = 0, color = m.RED_B })
  end)
  local pre_vect = m.Arrow(deriv_label:get_left(), deriv_label:get_right(), { buff = 0, color = m.RED_B })
  local landing = m.Arrow(psp_point(), psp_point() + m.RIGHT, { buff = 0, color = m.RED_B })
  scene:play(m.FadeTransform(pre_vect, landing))
  scene:remove(pre_vect, landing)
  scene:add(deriv_vect, ps_dot)
  scene:wait(8)

  -- Show equation
  scene:section('The rule as a matrix', { source = 585 })
  local rhs = m.VGroup(m.Tex('='), m.Matrix({ { '-y(t)' }, { 'x(t)' } }, { bracket_h_buff = m.SMALL_BUFF }))
  rhs:match_height(deriv_lhs)
  rhs:arrange(m.RIGHT)
  rhs:next_to(deriv_lhs, m.RIGHT)
  scene:play(m.FadeIn(rhs))
  scene:wait()
  for i = 1, 2 do
    scene:play(m.FlashAround(m.VGroup(deriv_lhs:get_entries()[i], rhs[2]:get_entries()[i]), { run_time = 2, time_width = 4 }))
  end
  scene:wait(2)

  -- Write with a matrix
  scene:section('Written with a matrix', { source = 593 })
  local new_eq = m.VGroup(deriv_lhs:copy(), m.Tex('='), m.IntegerMatrix({ { 0, -1 }, { 1, 0 } }, { bracket_v_buff = m.MED_LARGE_BUFF }),
    m.Matrix({ { 'x(t)' }, { 'y(t)' } }, { bracket_h_buff = m.SMALL_BUFF }))
  new_eq[3]:match_height(new_eq[1])
  new_eq[4]:match_height(new_eq[1])
  new_eq:arrange(m.RIGHT)
  new_eq:to_corner(m.UR)
  local label_target = deriv_label:copy():next_to(new_eq[1], m.DOWN, m.SMALL_BUFF)
  scene:play(m.Transform(deriv_lhs, new_eq[1]), m.Transform(deriv_label, label_target), m.ReplacementTransform(rhs[1], new_eq[2]),
    m.ReplacementTransform(rhs[2], new_eq[4]), m.FadeIn(new_eq[3], { scale = 2 }))
  scene:wait(3)
  local row_rect = m.SurroundingRectangle(m.VGroup(new_eq[3]:get_entries()[1], new_eq[3]:get_entries()[2]),
    { buff = m.SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  local col_rect = m.SurroundingRectangle(new_eq[4]:get_entries(), { buff = m.SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  scene:play(m.ShowCreation(row_rect), m.ShowCreation(col_rect))
  scene:wait(3)
  scene:play(row_rect:animate():move_to(m.VGroup(new_eq[3]:get_entries()[3], new_eq[3]:get_entries()[4])))
  scene:wait(3)
  scene:play(m.FadeOut(m.VGroup(row_rect, col_rect)))

  -- Write general form
  scene:section('The general form', { source = 607 })
  local general_form = m.Tex('{d \\over dt}', '\\vec{\\textbf{v}}', '(t)', '=', '\\textbf{M}', '\\vec{\\textbf{v}}', '(t)',
    { display = true })
  general_form[1]:set_color(m.RED_B)
  general_form[2]:set_color(m.GREY_B)
  general_form[6]:set_color(m.GREY_B)
  general_form:scale(1.2)
  general_form:next_to(new_eq, m.DOWN, m.LARGE_BUFF)
  general_form:shift(m.RIGHT * 0.5)
  local gf_rect = m.SurroundingRectangle(general_form, { buff = m.MED_SMALL_BUFF, color = m.YELLOW, stroke_width = 2 })
  scene:remove(shifted)
  scene:play(m.FadeIn(general_form), m.FadeOut(m.VGroup(moving, brackets:get_entries())))
  scene:wait()
  scene:play(m.ShowCreation(gf_rect))
  scene:wait(2 * TAU)
end
