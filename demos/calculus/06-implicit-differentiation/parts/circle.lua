-- SlopeOfCircleExample's setup and steps (a ZoomedScene subclass in the
-- original), shared by its part, LightweightCircleExample (in
-- CompareLadderAndCircle) and TwoVariableFunctionAndDerivative.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Z = require 'parts.zoom'
local cos, sin, atan2, sqrt, PI = math.cos, math.sin, math.atan2, math.sqrt, math.pi

local C = {}

C.SPACE_UNIT_TO_PLANE_UNIT = 0.75

C.CONFIG = {
  x_radius = 9, y_radius = 5,
  example_point = { 3, 4 },
  circle_radius = 5,
  circle_color = m.YELLOW,
  example_color = m.MAROON_B,
  zoom_factor = 20,
  zoomed_canvas_corner = m.UL,
  zoomed_canvas_corner_buff = m.MED_SMALL_BUFF,
  zoomed_canvas_frame_shape = { 3, 3 },
}

function C.new(opts)
  local s = {}
  for k, v in pairs(C.CONFIG) do s[k] = v end
  for k, v in pairs(opts or {}) do s[k] = v end
  return s
end

function C.rotate_vector(v, angle)
  local c, si = cos(angle), sin(angle)
  return m.vec(v[1] * c - v[2] * si, v[1] * si + v[2] * c, 0)
end

function C.angle_of_vector(v) return atan2(v[2], v[1]) end

function C.norm(v) return sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3]) end

--- `mob` behind a BackgroundRectangle, as `add_background_rectangle` built
--- it in 2017: `[1]` the rectangle, `[2]` the mobject.
function C.backed(mob, opts)
  local group = m.VGroup(m.BackgroundRectangle(mob, opts), mob)
  group.tex = mob
  return group
end

--- The 2017 `Mobject.fade`: colours darken halfway to black (opaque), so a
--- dimming rectangle drawn later covers the grid as it did in the video.
function C.fade_plane(plane, darkness)
  darkness = darkness or 0.5
  for _, leaf in ipairs(plane:family_leaves()) do
    if leaf.stroke_color then
      local keep = (1 - darkness) * (leaf.stroke_opacity or 1)
      leaf:set_stroke(m.interpolate_color(leaf.stroke_color, m.BLACK, 1 - keep), nil, 1)
    end
  end
  return plane
end

--- The 2017 NumberPlane.get_axis_labels: full-size x and y on background
--- rectangles, x above the right end of the x axis and y right of the top
--- of the y axis, pushed to the frame's edge.
function C.get_axis_labels(plane)
  local labels = m.VGroup()
  for _, q in ipairs({ { plane.x_axis, 'x', m.UP, m.RIGHT }, { plane.y_axis, 'y', m.RIGHT, m.UP } }) do
    local label = C.backed(m.Tex(q[2]))
    local axis = q[1]
    label:next_to(q[4][1] ~= 0 and axis:get_right() or axis:get_top(), q[3])
    label:to_edge(q[4], m.SMALL_BUFF)
    labels:add(label)
  end
  return labels
end

function C.setup_plane(scene, s)
  local u = C.SPACE_UNIT_TO_PLANE_UNIT
  local plane = m.NumberPlane({
    x_range = { -s.x_radius, s.x_radius, 1 }, y_range = { -s.y_radius, s.y_radius, 1 },
    x_length = 2 * s.x_radius * u, y_length = 2 * s.y_radius * u,
  })
  C.fade_plane(plane)
  plane.axis_labels = C.get_axis_labels(plane)
  plane:add(plane.axis_labels)
  plane:add_coordinates()
  scene:add(plane)
  s.plane = plane
  s.zoom = Z.new(scene, s)
end

function C.point(s, x, y) return s.plane:c2p(x, y) end

function C.introduce_circle(scene, s)
  local circle = m.Circle({ radius = s.circle_radius * C.SPACE_UNIT_TO_PLANE_UNIT, color = s.circle_color })
  local equation = C.backed(m.Tex('x', '^2', '+', 'y', '^2', '=', '5', '^2'))
  equation:next_to(circle:point_from_proportion(1 / 8), m.UR)
  equation:to_edge(m.RIGHT)
  scene:play(m.ShowCreation(circle, { run_time = 2 }))
  scene:play(m.Write(equation))
  scene:wait()
  s.circle = circle
  s.circle_equation = equation
end

function C.talk_through_pythagorean_theorem(scene, s)
  local point = C.point(s, s.example_point[1], s.example_point[2])
  local x_axis_point = m.vec(point[1], 0, 0)
  local dot = m.Dot(point, { color = s.example_color })
  local x_line = m.Line(m.ORIGIN, x_axis_point, { color = m.GREEN })
  local y_line = m.Line(x_axis_point, point, { color = m.RED })
  local radial_line = m.Line(m.ORIGIN, point, { color = s.example_color })
  local lines = m.VGroup(radial_line, x_line, y_line)
  local labels = m.VGroup()

  -- `s.hold` stretches the waits to the video's pauses (its edit holds the
  -- coloured equation for a few seconds before the lines fade).
  local hold = s.hold or { 0, 0 }
  if hold[1] > 0 then scene:wait(hold[1]) end
  scene:play(m.ShowCreation(dot))
  for i, tex in ipairs({ '5', 'x', 'y' }) do
    local line = lines[i]
    local label = C.backed(m.Tex(tex, { color = line:get_color() }))
    label:next_to(line:get_center(), C.rotate_vector(m.UP, line:get_angle()), m.SMALL_BUFF)
    scene:play(m.ShowCreation(line), m.Write(label))
    labels:add(label)
  end

  local full_group = m.VGroup(dot, lines, labels)
  local start_angle = C.angle_of_vector(point)
  local end_angle = PI / 12
  local spatial_radius = C.norm(point)
  local function update_full_group(group, alpha)
    local g_dot, g_lines, g_labels = group[1], group[2], group[3]
    local angle = start_angle + (end_angle - start_angle) * alpha
    local new_point = C.rotate_vector(m.RIGHT, angle) * spatial_radius
    local new_x_axis_point = m.vec(new_point[1], 0, 0)
    g_dot:move_to(new_point)
    g_lines[2]:put_start_and_end_on(m.ORIGIN, new_x_axis_point)
    g_lines[3]:put_start_and_end_on(new_x_axis_point, new_point)
    g_lines[1]:put_start_and_end_on(m.ORIGIN, new_point)
    for i = 1, 3 do
      g_labels[i]:next_to(g_lines[i]:get_center(), C.rotate_vector(m.UP, g_lines[i]:get_angle()), m.SMALL_BUFF)
    end
    return group
  end
  scene:play(m.UpdateFromAlphaFunc(full_group, update_full_group, { rate_func = m.there_and_back, run_time = 5 }))
  scene:wait(2)

  -- Move labels to equation
  local movers = labels:copy()
  local eq = s.circle_equation.tex
  local anims = {}
  for i, pair in ipairs({ { movers[2], eq[1] }, { movers[3], eq[4] }, { movers[1], eq[7] } }) do
    anims[i] = m.ApplyMethod(pair[1], function(mob) mob:replace(pair[2]) end)
  end
  scene:play(unpack(anims))
  scene:wait(1 + hold[2])

  scene:play(m.FadeOut(lines), m.FadeOut(labels), m.FadeOut(movers))
  scene:remove(full_group)
  scene:add(dot)
  scene:wait()
  s.example_point_dot = dot
end

function C.draw_example_slope(scene, s)
  local point = s.example_point_dot:get_center()
  local line = m.Line(m.ORIGIN, point, { color = s.example_color })
  line:rotate(PI / 2)
  line:scale(2)
  line:move_to(point)

  local word = C.backed(m.TexText('Slope?'))
  word:next_to(line:get_start(), m.UP, nil, m.LEFT)

  local coords = C.backed(m.Tex('(', tostring(s.example_point[1]), ',', tostring(s.example_point[2]), ')'))
  coords:scale(0.7)
  coords:next_to(point, m.LEFT)
  coords:shift(m.DOWN * m.SMALL_BUFF)
  coords.tex:set_color(s.example_color)

  scene:play(m.GrowFromCenter(line))
  scene:play(m.Write(word))
  scene:wait()
  scene:play(m.Write(coords))
  scene:wait()

  s.tangent_line = line
  s.slope_word = word
  s.example_point_coords_mob = coords
end

function C.show_perpendicular_radius(scene, s)
  local point = s.example_point_dot:get_center()
  local radial_line = m.Line(m.ORIGIN, point, { color = m.RED })
  local perp_mark = m.VGroup(m.Line(m.UP, m.UP + m.RIGHT), m.Line(m.UP + m.RIGHT, m.RIGHT))
  perp_mark:scale(0.2, { about_point = m.ORIGIN })
  perp_mark:set_stroke(nil, 2)
  perp_mark:rotate(radial_line:get_angle() + PI, { about_point = m.ORIGIN })
  perp_mark:shift(point)

  scene:play(m.ShowCreation(radial_line))
  scene:play(m.ShowCreation(perp_mark))
  scene:wait()
  scene:play(m.Indicate(perp_mark))
  scene:wait()

  local morty = m.Mortimer({ flip = false }):to_corner(m.DL)
  scene:play(m.FadeIn(morty))
  local words = m.VGroup(m.TexText('Suppose you'), m.TexText("don't know this.")):arrange(m.DOWN, m.SMALL_BUFF)
  scene:play(m.PiCreatureBubbleIntroduction(morty, words))
  local to_fade = m.VGroup(morty, morty.bubble)
  scene:play(m.Blink(morty))
  scene:wait()

  scene:play(m.FadeOut(to_fade))
  scene:play(m.FadeOut(radial_line), m.FadeOut(perp_mark))
  scene:wait()
end

function C.show_dx_and_dy(scene, s)
  local dot = s.example_point_dot
  local point = dot:get_center()
  local zf = s.zoom_factor
  local step_vect = C.rotate_vector(point, PI / 2)
  step_vect = step_vect * ((1 / zf) / C.norm(step_vect))

  local step_line = m.Line(m.ORIGIN, m.LEFT, { color = m.WHITE })
  local brace = m.Brace(step_line, m.DOWN)
  local step_text = brace:get_text('Step')
  step_text:next_to(brace, m.DOWN, m.SMALL_BUFF)
  local step_group = m.VGroup(step_line, brace, step_text)
  -- About the origin, as the 2017 manim turned and scaled: the step then
  -- starts at the point.
  step_group:rotate(C.angle_of_vector(point) - PI / 2, { about_point = m.ORIGIN })
  step_group:scale(1 / zf, { about_point = m.ORIGIN })
  step_group:shift(point)

  local interim_point = step_line:get_corner(m.UR)
  local dy_line = m.Line(point, interim_point, { color = m.RED })
  local dx_line = m.Line(interim_point, point + step_vect, { color = m.GREEN })
  for _, pair in ipairs({ { dx_line, 'dx' }, { dy_line, 'dy' } }) do
    local line = pair[1]
    local label = m.Tex(pair[2], { color = line:get_color() })
    label:scale(1 / zf)
    local v = C.rotate_vector(m.DOWN, line:get_angle())
    local next_to_vect = m.vec(math.floor(v[1] + 0.5), math.floor(v[2] + 0.5), 0)
    label:next_to(line, next_to_vect, m.MED_SMALL_BUFF / zf)
    line.label = label
  end

  local z = s.zoom
  Z.activate(z)
  z.little_rectangle:move_to(step_line:get_center())
  z.little_rectangle:save_state()
  z.little_rectangle:scale(zf)
  scene:wait()
  scene:play(m.Restore(z.little_rectangle), dot:animate():scale(1 / zf), { run_time = 2 })
  scene:wait()
  scene:play(m.ShowCreation(step_line))
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(step_text))
  scene:wait()
  for _, line in ipairs({ dy_line, dx_line }) do
    scene:play(m.ShowCreation(line))
    scene:play(m.Write(line.label))
    scene:wait()
  end
  scene:wait()

  s.step_group = step_group
  s.dx_line = dx_line
  s.dy_line = dy_line
end

function C.write_slope_as_dy_dx(scene, s)
  local slope_word = s.slope_word
  local new_slope_word = C.backed(m.TexText('Slope ='))
  new_slope_word:next_to(m.ORIGIN, m.RIGHT)
  new_slope_word:shift(m.UP * slope_word:get_center()[2])

  local dy_dx = m.Tex('{d', 'y', '\\over', 'd', 'x}')
  m.VGroup(dy_dx[1], dy_dx[2]):set_color(m.RED)
  m.VGroup(dy_dx[4], dy_dx[5]):set_color(m.GREEN)
  dy_dx:next_to(new_slope_word, m.RIGHT)
  dy_dx = C.backed(dy_dx)

  scene:play(m.Transform(slope_word, new_slope_word))
  scene:play(m.Write(dy_dx))
  scene:wait()
  s.dy_dx = dy_dx
end

function C.point_out_this_is_not_a_graph(scene, s)
  local equation = s.circle_equation
  local x, y = equation.tex[1], equation.tex[4]
  local brace = m.Brace(equation, m.DOWN)
  local brace_text = C.backed(brace:get_text('Not $y = f(x)$', { color = m.RED }))
  local alt_brace_text = C.backed(brace:get_text('Implicit curve'))
  for _, text in ipairs({ brace_text, alt_brace_text }) do text:to_edge(m.RIGHT, m.MED_SMALL_BUFF) end

  local new_circle = s.circle:copy()
  new_circle:set_color(m.BLUE)

  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  scene:play(m.Indicate(x))
  scene:wait()
  scene:play(m.Indicate(y))
  scene:wait()
  scene:play(m.Transform(brace_text, alt_brace_text))
  scene:wait()
  scene:play(m.ShowCreation(new_circle, { run_time = 2 }))
  scene:play(new_circle:animate():set_stroke(nil, 0))
  scene:remove(new_circle)
  scene:wait()
  scene:play(m.FadeOut(brace), m.FadeOut(brace_text))
  scene:wait()
end

function C.perform_implicit_derivative(scene, s)
  local equation = s.circle_equation
  local eq = equation.tex
  local morty = m.Mortimer({ flip = false })
  morty:next_to(m.ORIGIN, m.LEFT)
  morty:to_edge(m.DOWN, m.SMALL_BUFF)
  local q_marks = m.Tex('???')
  q_marks:next_to(morty, m.UP)

  local rect = m.Rectangle({
    width = m.FRAME_WIDTH / 2 - m.SMALL_BUFF, height = m.FRAME_HEIGHT / 2 - m.SMALL_BUFF,
    stroke_width = 0, fill_color = m.BLACK, fill_opacity = 0.8,
  })
  rect:to_corner(m.DR, 0)

  -- 2x dx + 2y dy = 0, one part per glyph.
  local derivative = m.Tex('2', 'x', '\\,d', 'x', '+', '2', 'y', '\\,d', 'y', '=', '0')
  local dx = m.VGroup(derivative[3], derivative[4])
  local dy = m.VGroup(derivative[8], derivative[9])
  dx:set_color(m.GREEN)
  dy:set_color(m.RED)

  scene:play(m.FadeIn(rect), m.FadeIn(morty),
    equation:animate():next_to(m.ORIGIN, m.DOWN, m.MED_LARGE_BUFF):shift(m.RIGHT * (m.FRAME_WIDTH / 4)))
  -- The moved equation drew above the dimming rectangle in the video.
  scene:add(equation)
  scene:play(morty:animate():change('confused', equation))
  scene:play(m.Blink(morty))
  derivative:next_to(equation, m.DOWN)
  derivative:shift(m.RIGHT * (eq[6]:get_center()[1] - derivative[10]:get_center()[1]))

  -- Differentiate
  scene:play(morty:animate():look_at(derivative[1]),
    m.ReplacementTransform(eq[2]:copy(), derivative[1]),
    m.ReplacementTransform(eq[1]:copy(), derivative[2]))
  scene:play(m.Write(dx, { run_time = 1 }))
  scene:wait()
  scene:play(m.ReplacementTransform(eq[3]:copy(), derivative[5]),
    m.ReplacementTransform(eq[4]:copy(), derivative[7]),
    m.ReplacementTransform(eq[5]:copy(), derivative[6]))
  scene:play(m.Write(dy, { run_time = 1 }))
  scene:play(m.Blink(morty))
  local zero_too = derivative[11]:copy()
  scene:play(m.ReplacementTransform(eq[6]:copy(), derivative[10]),
    m.ReplacementTransform(eq[7]:copy(), derivative[11]),
    m.ReplacementTransform(eq[8]:copy(), zero_too))
  scene:remove(zero_too)
  scene:wait()

  -- React
  scene:play(morty:animate():change_mode('erm'))
  scene:play(m.Blink(morty))
  scene:play(m.Write(q_marks))
  scene:wait()
  scene:play(m.Indicate(dx), morty:animate():look_at(dx))
  scene:play(m.Indicate(dy), morty:animate():look_at(dy))
  scene:wait()
  scene:play(morty:animate():change_mode('shruggie'), m.FadeOut(q_marks))
  scene:play(m.Blink(morty))
  scene:play(morty:animate():change('pondering', derivative))

  -- Rearrange
  local x, y, eq_sign = derivative[2], derivative[7], derivative[10]
  local final_form = m.Tex('{d', 'y', '\\over', 'd', 'x}', '=', '{-', 'x', '\\over', 'y}')
  local new_dy = m.VGroup(final_form[1], final_form[2])
  local new_dx = m.VGroup(final_form[4], final_form[5])
  new_dy:set_color(dy:get_color())
  new_dx:set_color(dx:get_color())
  new_dy:add(final_form[3])
  local new_x = m.VGroup(final_form[7], final_form[8])
  local new_y = m.VGroup(final_form[9], final_form[10])
  local new_eq = final_form[6]
  final_form:next_to(derivative, m.DOWN)
  final_form:shift(m.RIGHT * (eq_sign:get_center()[1] - new_eq:get_center()[1]))

  local anims = {}
  for _, pair in ipairs({ { dy, new_dy }, { dx, new_dx }, { eq_sign, new_eq }, { x, new_x }, { y, new_y } }) do
    anims[#anims + 1] = m.ReplacementTransform(pair[1]:copy(), pair[2], { run_time = 2, path_arc = PI / 2 })
  end
  anims[#anims + 1] = morty:animate():look_at(final_form)
  scene:play(unpack(anims))
  scene:wait(2)

  s.morty = morty
  s.neg_x_over_y = m.VGroup(final_form[7], final_form[8], final_form[9], final_form[10])
end

function C.show_final_slope(scene, s)
  local morty = s.morty
  local dy_dx = s.dy_dx
  local coords = s.example_point_coords_mob
  local x, y = coords.tex[2]:copy(), coords.tex[4]:copy()

  local frac = s.neg_x_over_y:copy()
  frac:generate_target()
  local eq = C.backed(m.Tex('='))
  eq:next_to(dy_dx, m.RIGHT)
  frac.target:next_to(eq, m.RIGHT)
  frac.target:shift(m.DOWN * m.SMALL_BUFF)
  local rect = m.BackgroundRectangle(frac.target)

  scene:play(m.FadeIn(rect), m.MoveToTarget(frac), m.Write(eq), morty:animate():look_at(rect), { run_time = 2 })
  scene:wait()
  scene:play(m.FocusOn(coords), morty:animate():look_at(coords))
  scene:play(m.Indicate(coords))
  local scale_factor = 1.4
  scene:play(
    x:animate():scale(scale_factor):set_color(m.GREEN):move_to(frac[2]),
    m.FadeOut(frac[2]),
    y:animate():scale(scale_factor):set_color(m.RED):move_to(frac[4], m.DOWN):shift(m.UP * m.SMALL_BUFF),
    m.FadeOut(frac[4]),
    morty:animate():look_at(frac),
    { run_time = 2 })
  scene:wait()
  scene:play(m.Blink(morty))
end

return C
