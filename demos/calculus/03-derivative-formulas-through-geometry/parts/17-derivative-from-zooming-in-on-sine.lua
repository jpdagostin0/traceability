-- DerivativeFromZoomingInOnSine: zoom in where theta = 1 on the unit
-- circle; a nudge d theta along the circle raises the height by d(sin);
-- the tiny right triangle is similar to the big one, so d(sin)/d theta is
-- adjacent over hypotenuse, cos(theta). An IntroduceUnitCircleWithSine and
-- ZoomedScene.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unit-circle'

local ZOOM = 10
local D_THETA = 0.05

return function(scene)
  scene:section('Zoom in on a point', { source = 892 })
  scene:clear()
  local u = U.new({ include_radial_line_dot = false, remove_angle_label = false, theta_label = '',
    line_class = 'solid', example_radians = 1.0 })
  U.setup_axes(scene, u)
  U.add_title(scene, u)
  U.introduce_unit_circle(scene, u)
  U.draw_example_radians(scene, u)
  U.label_sine(scene, u)
  local r = u.example_radians
  local point = U.point(u, r)

  -- zoom_in: a 4.5 x 3 display in the upper right, magnifying 10 times.
  local camera, display = scene:add_zoomed_camera({ zoomed_display_width = 4.5, zoomed_display_height = 3,
    zoomed_display_corner = m.UR, zoomed_display_corner_buff = m.SMALL_BUFF, zoom_factor = 1 / ZOOM,
    zoomed_camera_config = { magnify_strokes = false } })
  local little_rectangle = camera.frame
  little_rectangle:next_to(point, m.UP, m.LARGE_BUFF)
  scene:activate_zooming({ camera = camera })
  scene:play(m.FadeIn(little_rectangle), m.FadeIn(display))
  scene:play(little_rectangle:animate():move_to(point, m.DR):shift(m.DR * m.SMALL_BUFF))
  scene:wait()

  -- perform_nudge: built ten times too big, then shrunk about the arc, as
  -- the zoomed camera shows it ten times larger.
  scene:section('Nudge theta by d theta', { source = 901 })
  local d_theta_arc = m.Arc({ start_angle = r, angle = D_THETA, radius = u.unit_length, color = m.MAROON_B,
    stroke_width = 6 })
  local arc_center = d_theta_arc:get_center()
  local direction = m.vec(math.cos(r), math.sin(r), 0)
  local big_arc = d_theta_arc:copy():scale(ZOOM, { about_point = arc_center })
  local d_theta_brace = m.Brace(big_arc, direction)
  local d_theta_label = m.Tex('d\\theta'):set_color(m.MAROON_B)
  d_theta_label:next_to(d_theta_brace:get_center(), direction, m.MED_LARGE_BUFF)
  m.VGroup(d_theta_brace, d_theta_label):scale(1 / ZOOM, { about_point = arc_center })
  local nudged_point = U.point(u, r + D_THETA)
  local interim_point = m.vec(nudged_point[1], point[2], 0)
  local h_line = m.DashedLine(interim_point, point, { dash_length = 0.01 })
  local d_sine_line = m.Line(interim_point, nudged_point, { color = C.DERIVATIVE_COLOR })
  local d_sine_brace = m.Brace(m.Line(m.ORIGIN, m.UP), m.LEFT)
  d_sine_brace:set_height(d_sine_line:get_height())
  d_sine_brace:next_to(d_sine_line, m.LEFT, m.SMALL_BUFF / ZOOM)
  local d_sine = m.Tex('d(\\sin(\\theta))'):set_color(C.DERIVATIVE_COLOR)
  d_sine:set_width(1.5 * D_THETA * u.unit_length)
  d_sine:next_to(d_sine_brace, m.LEFT, m.SMALL_BUFF / ZOOM)

  scene:play(m.Create(d_theta_arc))
  scene:play(m.GrowFromCenter(d_theta_brace), m.FadeIn(d_theta_label))
  scene:wait()
  scene:section('The change in height', { source = 911 })
  scene:play(m.Create(h_line), m.Create(d_sine_line))
  scene:play(m.GrowFromCenter(d_sine_brace), m.Write(d_sine))
  scene:wait()
  local little_triangle = m.Polygon(nudged_point, point, interim_point)
  local d_theta_group = m.VGroup(d_theta_brace, d_theta_label)
  local d_sine_group = m.VGroup(d_sine_brace, d_sine)

  -- show_similar_triangles
  scene:section('A tiny right triangle', { source = 921 })
  local big_triangle = m.Polygon(m.ORIGIN, point, m.RIGHT * point[1])
  for _, triangle in ipairs({ little_triangle, big_triangle }) do
    triangle:set_color(m.GREEN)
    triangle:set_fill(m.GREEN, 0.5)
  end
  local big_triangle_copy = big_triangle:copy()
  big_triangle_copy:next_to(m.ORIGIN, m.UL)
  local new_angle_label = u.angle_label:copy()
  new_angle_label:scale(little_triangle:get_width() / big_triangle:get_height(), { about_point = m.ORIGIN })
  new_angle_label:rotate(-math.pi / 2, { about_point = m.ORIGIN })
  new_angle_label:shift(nudged_point)
  new_angle_label[2]:rotate(math.pi / 2)
  local little_triangle_lines = m.VGroup(
    m.Line(little_triangle:get_corner(m.DR), little_triangle:get_corner(m.UL)),
    m.Line(little_triangle:get_corner(m.UL), little_triangle:get_corner(m.DL)))
  little_triangle_lines:set_color(m.GREEN)

  scene:play(m.DrawBorderThenFill(little_triangle))
  scene:play(little_triangle:animate({ rate_func = m.there_and_back })
    :scale(2, { about_point = little_triangle:get_corner(m.DR) }):set_color(m.YELLOW))
  scene:wait()
  for k, group in ipairs({ d_theta_group, d_sine_group }) do
    local line = little_triangle_lines[k]
    scene:add(line)
    scene:play(m.UpdateFromAlphaFunc(line, function(l, alpha)
      l:rotate(math.pi / 12 * m.wiggle(alpha))
    end, { rate_func = m.linear }))
    scene:remove(line)
    scene:play(group:animate({ rate_func = m.there_and_back })
      :scale(1.2, { about_point = group:get_corner(m.DR) }):set_color(m.YELLOW))
    scene:wait()
  end

  scene:section('Similar to the big triangle', { source = 940 })
  scene:play(m.ReplacementTransform(little_triangle:copy():set_fill(nil, 0), big_triangle_copy,
    { path_arc = math.pi / 2, run_time = 2 }))
  scene:wait()
  scene:play(m.ReplacementTransform(big_triangle_copy, big_triangle))
  scene:wait()
  local a0 = u.angle:get_value()
  scene:play(m.UpdateFromAlphaFunc(u.angle, function(tracker, alpha)
    tracker:set_value(a0 + math.pi / 12 * m.wiggle(alpha))
  end, { rate_func = m.linear }))
  scene:wait()
  scene:section('The little angle is theta', { source = 950 })
  scene:play(m.ReplacementTransform(big_triangle:copy():set_fill(nil, 0), little_triangle,
      { path_arc = -math.pi / 2, run_time = 3 }),
    m.ReplacementTransform(u.angle_label:copy(), new_angle_label, { path_arc = -math.pi / 2, run_time = 3 }))
  scene:play(new_angle_label:animate({ rate_func = m.there_and_back }):scale(2):set_color(m.RED))
  scene:wait()

  -- analyze_ratios
  scene:section('Adjacent over hypotenuse', { source = 957 })
  -- Display style (manim's align*), numerators green, denominators maroon.
  local green, maroon = string.format('#%06X', m.GREEN), string.format('#%06X', m.MAROON_B)
  local function ratio(num, den)
    return string.format('\\frac{\\textcolor{%s}{%s}}{\\textcolor{%s}{%s}}', green, num, maroon, den)
  end
  local d_ratio = m.Tex(ratio('d(\\sin(\\theta))', 'd\\theta') .. ' = ', { display = true })
  local trig_ratio = m.Tex(ratio('\\text{Adj.}', '\\text{Hyp.}'), { display = true })
  local cos = m.Tex('= \\cos(\\theta)')
  cos:add_background_rectangle()
  local group = m.VGroup(d_ratio, trig_ratio, cos)
  group:arrange(m.RIGHT)
  group:next_to(u.title, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  for _, mob in ipairs(group.submobjects) do
    scene:play(m.Write(mob))
    scene:wait()
  end
  scene:section('Two ways to see it', { source = 987 })
end
