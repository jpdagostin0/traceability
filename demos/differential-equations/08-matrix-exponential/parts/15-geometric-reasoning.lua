-- GeometricReasoningForRomeoJuliet: the state as an arrow in the Romeo and
-- Juliet axes; its velocity is the arrow turned 90 degrees, so it moves in
-- a circle, its speed equals the radius, one radian per unit of time, and a
-- full turn takes 2 pi units.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local L = require 'parts.lovers'

local TAU = 2 * math.pi
local unpack = unpack or table.unpack

--- AnalyzeRomeoAndJulietSpace.get_romeo_juliet_axes: axes -5..5 at the
--- left, the lovers small at the ends of the axes.
local function get_romeo_juliet_axes(height)
  height = height or 5
  local axes = m.Axes({ x_range = { -5, 5 }, y_range = { -5, 5 }, height = height, width = height,
    axis_config = { include_tip = false } })
  axes:to_edge(m.LEFT)
  axes.x_axis:add_numbers({ -4, -2, 2, 4 }, { font_size = 12 })
  axes.y_axis:add_numbers({ -4, -2, 2, 4 }, { font_size = 12, direction = m.LEFT })
  axes.x_axis.numbers:set_color(m.GREY_A)
  axes.y_axis.numbers:set_color(m.GREY_A)
  local lovers = L.get_romeo_and_juliet()
  local romeo, juliet = lovers[1], lovers[2]
  lovers:set_height(0.5)
  juliet:next_to(axes.x_axis:get_right(), m.RIGHT)
  romeo:next_to(axes.y_axis:get_top(), m.UP)
  local names = m.VGroup(m.Text('Romeo', { font_size = 12 }):next_to(romeo, m.DOWN, 0.05),
    m.Text('Juliet', { font_size = 12 }):next_to(juliet, m.DOWN, 0.05))
  axes.lovers, axes.name_labels = lovers, names
  axes:add(lovers, names)
  return axes
end

return function(scene)
  scene:section('Velocity perpendicular to position', { source = 690 })
  scene:clear()
  -- Setup
  local axes = get_romeo_juliet_axes()
  local origin = axes:c2p(0, 0)
  scene:add(axes)
  local equation = C.get_2d_equation({ { '0', '-1' }, { '1', '0' } })
  local ddt, xy1, mat = equation[1], equation[2], equation[4]
  equation:to_corner(m.UR)
  scene:add(equation)

  -- Show 90 degree rotation
  local mat_brace = m.Brace(mat, m.DOWN, { buff = m.SMALL_BUFF })
  local mat_label = m.TexText('90-degree rotation matrix', { font_size = 30, color = m.TEAL })
  mat_label:next_to(mat_brace, m.DOWN, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(mat_brace), m.Write(mat_label, { run_time = 1 }))
  scene:wait()

  -- Spiral around to various points
  local pts = {}
  for _, xy in ipairs({ { 4, 3 }, { 0, 2 }, { 0, -1 }, { -3, -4 }, { -3, 2 }, { 3, 1 } }) do
    pts[#pts + 1] = axes:c2p(xy[1], xy[2])
  end
  local curve = m.VMobject(pts)
  curve:make_smooth(16)
  local along = m.ValueTracker(0)
  local moving_arrow = m.always_redraw(function()
    return m.Arrow(origin, curve:point_from_proportion(along:get_value()), { buff = 0, color = m.BLUE })
  end)
  scene:add(moving_arrow)
  scene:play(m.ChangeValue(along, 1, { run_time = 5 }))
  scene:wait()
  scene:remove(moving_arrow)
  local ps_arrow = m.Arrow(origin, axes:c2p(3, 1), { buff = 0, color = m.BLUE })
  scene:add(ps_arrow)

  -- Rate of change
  scene:section('Circular motion', { source = 702 })
  local vector = ps_arrow:get_end() - ps_arrow:get_start()
  local deriv_vect = ps_arrow:copy():set_color(m.RED):shift(vector)
  local deriv_rect = m.SurroundingRectangle(m.VGroup(ddt, xy1), { color = m.RED, stroke_width = 2 })
  local d_line = m.DashedLine(ps_arrow:get_start(), ps_arrow:get_end(), { stroke_width = 1, color = m.WHITE })
  d_line:shift(vector)
  local angle = math.atan2(vector[2], vector[1])
  local tip = ps_arrow:get_end()
  local elbow = m.VMobject({ { 1, 0, 0 }, { 1, 1, 0 }, { 0, 1, 0 } }, { stroke_width = 2 })
  elbow:scale(0.25, { about_point = m.ORIGIN })
  elbow:rotate(angle, { about_point = m.ORIGIN })
  elbow:shift(tip)
  scene:play(m.TransformFromCopy(ps_arrow, deriv_vect, { path_arc = 30 * m.DEGREES }), m.ShowCreation(deriv_rect))
  scene:add(d_line, deriv_vect)
  local arc = m.Arc({ start_angle = angle, angle = 90 * m.DEGREES, arc_center = tip, radius = 0.25, stroke_width = 2 })
  scene:play(m.ShowCreation(arc), m.Rotate(deriv_vect, 90 * m.DEGREES, { about_point = tip }),
    { run_time = 2, rate_func = m.rush_into })
  scene:remove(arc)
  scene:add(elbow)
  scene:wait()

  -- Show rotation
  local rot_group = m.VGroup(ps_arrow, d_line, elbow, deriv_vect)
  local radius = math.sqrt(vector[1] ^ 2 + vector[2] ^ 2)
  local circle = m.Circle({ radius = radius, color = m.GREY, stroke_width = 1, arc_center = origin })
  scene:play(m.Rotate(rot_group, TAU - angle, { about_point = origin, run_time = 6, rate_func = m.linear }),
    m.FadeIn(circle))
  scene:wait()

  -- Show matching length
  scene:section('Speed equals the radius', { source = 717 })
  local flat = m.Arrow(origin, origin + m.RIGHT * radius, { buff = 0, color = m.RED }):shift(m.UP * 0.2)
  local start_vect = deriv_vect:copy()
  scene:play(m.Transform(deriv_vect, flat, { run_time = 1.5 }))
  scene:wait(0.5)
  scene:play(m.Transform(deriv_vect, start_vect, { run_time = 1.5 }))
  scene:wait()

  -- Show one radian of arc
  scene:section('One radian per unit time', { source = 725 })
  local arc1 = m.Arc({ start_angle = 0, angle = 1, radius = radius, arc_center = origin, color = m.YELLOW,
    stroke_width = 3 })
  local spts = { { origin[1], origin[2], 0 } }
  for k = 0, 24 do
    local a = k / 24
    spts[#spts + 1] = { origin[1] + radius * math.cos(a), origin[2] + radius * math.sin(a), 0 }
  end
  local sector = m.Polygon(unpack(spts))
  sector:set_stroke(nil, 0)
  sector:set_fill(m.GREY_D, 1)
  local t_value = m.ValueTracker(0)
  local label_at = arc1:point_from_proportion(0.5)
  local scale = m.ValueTracker(1)
  local t_label = m.always_redraw(function()
    local g = m.VGroup(m.Tex('t = ', { font_size = 30 }),
      m.DecimalNumber(t_value:get_value(), { font_size = 20 }))
    g:arrange(m.RIGHT, m.SMALL_BUFF)
    g:scale(scale:get_value())
    g:next_to(label_at + m.UP * (scale:get_value() - 1), m.UR, m.SMALL_BUFF)
    return g
  end)
  scene:add(t_label)
  scene:play(m.Rotate(rot_group, 1, { about_point = origin }), m.ShowCreation(arc1), m.ChangeValue(t_value, 1),
    { run_time = 2, rate_func = m.linear })
  sector:set_opacity(0)
  scene:remove(axes, rot_group, arc1, t_label)
  scene:add(sector, axes, rot_group, arc1, t_label)
  scene:play(sector:animate():set_fill(m.GREY_D, 1), { run_time = 0.5 })
  scene:wait(0.5)
  local radius_line = m.Line(origin, arc1:get_start(), { color = m.RED, stroke_width = 5 })
  scene:play(m.ShowCreation(radius_line), { run_time = 0.6 })
  scene:play(m.Rotate(radius_line, -math.pi / 2, { about_point = radius_line:get_end() }), { run_time = 0.6 })
  scene:play(m.Transform(radius_line, arc1:copy():set_stroke(m.RED, 5)), { run_time = 0.6 })
  scene:play(m.FadeOut(radius_line), { run_time = 0.6 })
  scene:wait(0.5)

  -- One radian per unit time
  scene:section('Two pi for a full turn', { source = 732 })
  scene:play(m.ChangeValue(scale, 2))
  local wedge = m.VGroup(sector, arc1)
  for x = 1, 5 do
    wedge:rotate(1, { about_point = origin })
    scene:play(m.Rotate(rot_group, 1, { about_point = origin }), m.ChangeValue(t_value, 1 + x),
      { run_time = 1.4, rate_func = m.linear })
  end
  scene:play(m.FadeOut(wedge), m.Rotate(rot_group, TAU - 6, { about_point = origin }), m.ChangeValue(t_value, TAU),
    { run_time = 1.4 * (TAU - 6), rate_func = m.linear })
  scene:wait(1.5)
end
