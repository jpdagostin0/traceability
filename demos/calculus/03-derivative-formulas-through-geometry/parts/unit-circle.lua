-- IntroduceUnitCircleWithSine's steps (chapter3.py), on a state table so
-- DerivativeFromZoomingInOnSine, which subclasses it with other CONFIG,
-- runs the same steps: the axes, the title, the unit circle swept by its
-- radius, an arc of theta radians, sin(theta) as the height, and the walk
-- around the circle.
--
-- The radius turns with a tracker (`u.angle`) and is redrawn from it, so the
-- dashed height can follow it (manim's UpdateFromFunc on the line).
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local U = {}

local X_RADIUS = m.FRAME_WIDTH / 2

local DEFAULTS = {
  unit_length = 2.5, circle_color = m.BLUE, example_radians = 0.8, rotations_per_second = 0.25,
  include_radial_line_dot = true, remove_angle_label = true, line_class = 'dashed', theta_label = '= 0.8',
}

function U.new(config)
  local u = {}
  for k, v in pairs(DEFAULTS) do u[k] = v end
  for k, v in pairs(config or {}) do u[k] = v end
  return u
end

--- GraphScene.setup_axes with the class's CONFIG (numbers nudged off the axes).
function U.setup_axes(scene, u)
  u.axes = m.GraphAxes({
    x_min = -3, x_max = 3, x_axis_width = 15, y_min = -2, y_max = 2, y_axis_height = 10,
    x_labeled_nums = { -2, -1, 1, 2 }, y_labeled_nums = { -1, 1 }, x_tick_frequency = 0.5, y_tick_frequency = 0.5,
    graph_origin = m.ORIGIN,
  })
  local xn, yn = u.axes.x_axis.numbers, u.axes.y_axis.numbers
  if xn then
    m.VGroup(xn[1], xn[2]):shift(m.LEFT * m.MED_SMALL_BUFF)
    m.VGroup(xn[3], xn[4]):shift(m.RIGHT * m.SMALL_BUFF)
  end
  if yn then
    yn[1]:shift(m.DOWN * m.MED_SMALL_BUFF)
    yn[2]:shift(m.UP * m.MED_SMALL_BUFF)
  end
  scene:add(u.axes)
end

function U.add_title(scene, u)
  u.title = m.Tex('f(\\theta) = \\sin(\\theta)')
  u.title:to_corner(m.UL)
  scene:add(u.title)
end

--- The end of the radius at angle `a`.
function U.point(u, a)
  return m.vec(u.unit_length * math.cos(a), u.unit_length * math.sin(a), 0)
end

function U.introduce_unit_circle(scene, u)
  u.circle = m.Circle({ radius = u.unit_length, color = u.circle_color })
  u.angle = m.ValueTracker(0)
  u.radial_line = m.always_redraw(function()
    local p = U.point(u, u.angle:get_value())
    local line = m.Line(m.ORIGIN, p, { color = m.RED })
    if u.include_radial_line_dot then return m.VGroup(line, m.Dot(p)) end
    return line
  end)
  u.radial_line_static = m.Line(m.ORIGIN, U.point(u, 0), { color = m.RED })
  local first = u.include_radial_line_dot and m.VGroup(u.radial_line_static, m.Dot(U.point(u, 0))) or u.radial_line_static
  scene:play(m.Create(first))
  scene:remove(first)
  scene:add(u.radial_line)
  scene:play(m.Create(u.circle), m.ChangeValue(u.angle, 2 * math.pi), { run_time = 2 })
  u.angle:set_value(0)
  scene:wait()
end

function U.draw_example_radians(scene, u)
  local r = u.example_radians
  local line = m.Line(m.ORIGIN, m.UP * (r * u.unit_length), { color = m.YELLOW })
  line:shift(m.RIGHT * X_RADIUS / 3):to_edge(m.UP)
  local arc = m.Arc({ angle = r, radius = u.unit_length, color = m.YELLOW })
  local arc_copy = arc:copy():set_color(m.WHITE)
  local brace = m.Brace(line, m.RIGHT)
  local brace_text = m.Tex('\\theta', u.theta_label ~= '' and u.theta_label or '\\,')
  brace_text:set_color(m.YELLOW)
  brace_text:next_to(brace, m.RIGHT, m.SMALL_BUFF)
  local theta_copy = m.Tex('\\theta'):set_color(m.YELLOW):move_to(brace_text[1])

  scene:play(m.GrowFromCenter(line), m.GrowFromCenter(brace))
  scene:play(m.Write(brace_text))
  scene:add(theta_copy)
  scene:wait()
  scene:play(line:animate():move_to(U.point(u, 0), m.DOWN), m.FadeOut(brace))
  scene:play(m.ReplacementTransform(line, arc))
  scene:wait()
  scene:play(m.ChangeValue(u.angle, r), m.Create(arc_copy))
  scene:wait()
  arc_copy:generate_target()
  arc_copy.target:scale(0.2, { about_point = m.ORIGIN })
  theta_copy:generate_target()
  theta_copy.target:next_to(arc_copy.target, m.RIGHT, m.SMALL_BUFF, m.DOWN)
  theta_copy.target:shift(m.UP * m.SMALL_BUFF)
  scene:play(m.MoveToTarget(arc_copy), m.MoveToTarget(theta_copy))
  scene:wait()
  u.arc = arc
  u.angle_label = m.VGroup(arc_copy, theta_copy)
  u.example_theta_equation = brace_text
end

function U.label_sine(scene, u)
  local p = U.point(u, u.angle:get_value())
  local drop_point = m.RIGHT * p[1]
  local v_line
  if u.line_class == 'dashed' then v_line = m.DashedLine(p, drop_point) else v_line = m.Line(p, drop_point) end
  local brace = m.Brace(v_line, m.RIGHT)
  local brace_text = m.TexText('$\\sin($', '$\\theta$', '$)$')
  brace_text[2]:set_color(m.YELLOW)
  brace_text:next_to(brace, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.Create(v_line))
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  local faders = { m.FadeOut(brace), m.FadeOut(brace_text), m.FadeOut(u.example_theta_equation) }
  if u.remove_angle_label then faders[#faders + 1] = m.FadeOut(u.angle_label) end
  scene:play(unpack(faders))
  u.v_line = v_line
end

function U.walk_around_circle(scene, u)
  scene:remove(u.v_line)
  local v_line = m.always_redraw(function()
    local p = U.point(u, u.angle:get_value())
    return m.DashedLine(p, m.RIGHT * p[1])
  end)
  scene:add(v_line)
  local start = u.angle:get_value()
  local filler_arc = m.Arc({ start_angle = start, angle = 2 * math.pi - start, radius = u.unit_length, color = m.YELLOW })
  local filler_portion = 1 - start / (2 * math.pi)
  scene:play(m.ChangeValue(u.angle, 2 * math.pi, { rate_func = m.linear }), m.Create(filler_arc, { rate_func = m.linear }),
    { run_time = filler_portion / u.rotations_per_second })
  for k = 1, 5 do
    scene:play(m.ChangeValue(u.angle, 2 * math.pi * (k + 1), { rate_func = m.linear, run_time = 1 / u.rotations_per_second }))
  end
  u.v_line = v_line
  u.filler_arc = filler_arc
end

return U
