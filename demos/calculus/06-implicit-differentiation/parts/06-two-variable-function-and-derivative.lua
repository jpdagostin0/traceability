-- TwoVariableFunctionAndDerivative: S(x, y) = x^2 + y^2 takes each point
-- of the plane to a number, 25 on the circle; dS = 2x dx + 2y dy is how much
-- a tiny step dx, dy (seen in the zoomed canvas, lower right) changes it,
-- and dS = 0 keeps the step on the circle's tangent line.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'
local Z = require 'parts.zoom'
local PI = math.pi
local backed = C.backed

--- S(x, y) behind a backing; `[2]` the TeX: `[1]` "S", the rest the
--- argument (one part, or the parts given).
local function get_s_expression(...)
  local parts = { ... }
  if #parts == 2 then parts = { '(' .. tostring(parts[1]) .. ', ' .. tostring(parts[2]) .. ')' } end
  return backed(m.Tex('S', unpack(parts)))
end

return function(scene)
  scene:section('Name it S', { source = 481.1 })
  scene:clear()
  local s = C.new({ zoomed_canvas_corner = m.DR, zoomed_canvas_frame_shape = { 3, 4 } })
  C.setup_plane(scene, s)
  local zf = s.zoom_factor
  local z = s.zoom

  -- write_equation (the plane shows alone first while the narration
  -- introduces the idea)
  scene:wait(3)
  local equation = backed(m.Tex('x', '^2', '+', 'y', '^2'))
  local brace = m.Brace(equation, m.UP)
  local s_expression = get_s_expression('x', 'y')
  local s_rect, s_of_xy = s_expression[1], s_expression[2]
  local s_mob, xy = s_of_xy[1], s_of_xy[2]
  s_expression:next_to(brace, m.UP, m.SMALL_BUFF)
  local group = m.VGroup(equation, s_expression, brace)
  group:shift(m.LEFT * (m.FRAME_WIDTH / 3))
  group:to_edge(m.UP, m.MED_SMALL_BUFF)
  s_mob:save_state()
  s_mob:next_to(brace, m.UP)

  scene:play(m.Write(equation))
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(s_mob))
  scene:wait()
  scene:play(m.FadeIn(s_rect), m.Restore(s_mob), m.GrowFromCenter(xy))
  scene:wait()

  -- show_example_point
  scene:section('A number for every point', { source = 488.2 })
  local point = C.point(s, 3, 4)
  local dot = m.Dot(point, { color = s.example_color })
  local new_s_expression = get_s_expression(3, 4)
  new_s_expression:next_to(dot, m.UR, 0)
  new_s_expression.tex:set_color(s.example_color)
  local equals_25 = backed(m.Tex('=25', { color = m.YELLOW }))
  equals_25:next_to(new_s_expression, m.RIGHT)
  local circle = m.Circle({ radius = s.circle_radius * C.SPACE_UNIT_TO_PLANE_UNIT, color = s.circle_color })

  scene:play(m.ReplacementTransform(s_expression:copy(), new_s_expression), m.ShowCreation(dot))
  scene:play(m.ShowCreation(circle))
  scene:play(m.Write(equals_25))
  scene:wait()
  local example_point_label = m.VGroup(new_s_expression, equals_25)

  -- shift_example_point
  for _, coords in ipairs({ { 4, 4 }, { 3, 3 }, { 3, 4 } }) do
    local p = C.point(s, coords[1], coords[2])
    local label = get_s_expression(coords[1], coords[2])
    label:next_to(p, m.UR, m.SMALL_BUFF)
    label.tex:set_color(s.example_color)
    local rhs = backed(m.Tex(string.format('=%d', coords[1] ^ 2 + coords[2] ^ 2), { color = m.YELLOW }))
    rhs:next_to(label, m.RIGHT)
    scene:play(dot:animate():move_to(p), m.Transform(example_point_label, m.VGroup(label, rhs)))
    scene:wait(2)
  end

  -- take_derivative_symbolically
  scene:section('dS for a tiny step', { source = 509.7 })
  local derivative = m.Tex('dS =', '2', 'x', '\\,dx', '+', '2', 'y', '\\,dy')
  derivative[3]:set_color(m.GREEN)
  derivative[7]:set_color(m.RED)
  derivative:next_to(equation, m.DOWN, m.MED_LARGE_BUFF)
  derivative = backed(derivative)
  derivative:to_edge(m.LEFT)
  local dparts = derivative.tex

  scene:play(m.FadeIn(derivative[1]), m.ReplacementTransform(s_expression.tex[1]:copy(), dparts[1]),
    m.Write(dparts[4]), m.Write(dparts[8]))
  local anims = {}
  for i, j in ipairs({ 2, 1, 4, 6, 5 }) do
    anims[#anims + 1] = m.ReplacementTransform(equation.tex[i]:copy(), dparts[j + 1], {
      path_arc = PI / 2, run_time = 2, rate_func = m.squish_rate_func(m.smooth, (j - 1) / 12, (j + 6) / 12),
    })
  end
  scene:play(unpack(anims))
  scene:wait(2)

  -- show_dx_dy_step
  local s_label = example_point_label
  local rhs = s_label[2]
  s_label:remove(rhs)
  local vect = m.LEFT * 2 + m.DOWN
  local new_point = point + vect * (0.6 / zf)
  local interim_point = m.vec(new_point[1], point[2], 0)
  local dx_line = m.Line(point, interim_point, { color = m.GREEN })
  local dy_line = m.Line(interim_point, new_point, { color = m.RED })
  for _, item in ipairs({ { dx_line, 'dx', m.UP }, { dy_line, 'dy', m.LEFT } }) do
    local line = item[1]
    local label = m.Tex(item[2], { color = line:get_color() })
    label:next_to(line, item[3], m.SMALL_BUFF)
    label = backed(label)
    label:scale(1 / zf, { about_point = line:get_center() })
    line.label = label
  end

  Z.activate(z)
  local lil_rect = z.little_rectangle
  lil_rect:move_to(dot)
  lil_rect:shift(m.LEFT * (0.05 * lil_rect:get_width()))
  lil_rect:shift(m.DOWN * (0.2 * lil_rect:get_height()))
  lil_rect:save_state()
  lil_rect:set_height(m.FRAME_HEIGHT / 2 - m.MED_LARGE_BUFF)
  lil_rect:move_to(s_label, m.UP)
  lil_rect:shift(m.UP * m.MED_SMALL_BUFF)
  scene:wait()
  scene:play(m.FadeOut(rhs), dot:animate():scale(1 / zf, { about_point = point }),
    s_label:animate():scale(1 / zf, { about_point = point }), m.Restore(lil_rect), { run_time = 2 })
  scene:wait()
  for _, line in ipairs({ dx_line, dy_line }) do
    scene:play(m.ShowCreation(line))
    scene:play(m.Write(line.label, { run_time = 1 }))
    scene:wait()
  end

  local new_dot = m.Dot(m.ORIGIN, { color = dot:get_color() })
  new_dot:set_height(dot:get_height())
  new_dot:move_to(new_point)
  local new_s_label = get_s_expression('(3 +', '\\,dx', ', 4 +', '\\,dy', ')')
  new_s_label:set_height(s_label:get_height())
  new_s_label:scale(0.8)
  new_s_label:next_to(new_dot, m.DOWN, m.SMALL_BUFF / zf, m.LEFT)
  new_s_label:shift(m.LEFT * (m.MED_LARGE_BUFF / zf))
  new_s_label.tex:set_color(s.example_color)
  new_s_label.tex[3]:set_color(m.GREEN)
  new_s_label.tex[5]:set_color(m.RED)

  scene:play(m.ShowCreation(new_dot))
  scene:play(m.Write(new_s_label))
  scene:wait()
  local ds = dparts[1]
  scene:play(m.FocusOn(ds))
  scene:play(m.Indicate(ds))
  scene:wait()
  local tiny_step_group = m.VGroup(dx_line, dx_line.label, dy_line, dy_line.label, s_label, new_s_label, new_dot)

  -- plug_in_example_values
  scene:section('dx = -0.02, dy = -0.01', { source = 544.5 })
  local deriv_example = m.Tex('dS =', '2', '(3)', '\\,(-0.02)', '+', '2', '(4)', '\\,(-0.01)')
  deriv_example[3]:set_color(m.GREEN)
  deriv_example[7]:set_color(m.RED)
  deriv_example = backed(deriv_example)
  deriv_example:scale(0.8)
  deriv_example:next_to(m.ORIGIN, m.UP, m.SMALL_BUFF)
  deriv_example:to_edge(m.LEFT, m.MED_SMALL_BUFF)
  local function add_example_parts(...)
    local list = {}
    for _, i in ipairs({ ... }) do
      list[#list + 1] = m.ReplacementTransform(dparts[i + 1]:copy(), deriv_example.tex[i + 1], { run_time = 2 })
    end
    scene:play(unpack(list))
  end
  scene:play(m.FadeIn(deriv_example[1]))
  add_example_parts(0)
  scene:wait()
  add_example_parts(1, 2, 4, 5, 6)
  scene:wait(2)
  add_example_parts(3)
  scene:wait()
  add_example_parts(7)
  scene:wait()

  -- React
  scene:section('Only approximately', { source = 593.1 })
  local randy = m.Randolph()
  randy:next_to(m.ORIGIN, m.LEFT)
  randy:to_edge(m.DOWN)
  local big_rectangle = z.big_rectangle
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change('pondering', deriv_example:get_left()))
  scene:play(m.Blink(randy))
  scene:play(randy:animate():look_at(deriv_example:get_right()))
  scene:wait()
  scene:play(m.Indicate(equation), randy:animate():look_at(equation))
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change('thinking', big_rectangle))
  scene:wait(2)
  scene:play(m.PiCreatureSays(randy, 'Approximately', { target_mode = 'sassy' }))
  scene:wait()
  scene:play(m.RemovePiCreatureBubble(randy))
  scene:play(randy:animate():look_at(deriv_example))
  scene:play(m.FadeOut(deriv_example))
  scene:wait()

  -- ask_about_equalling_zero
  scene:section('Steps along the circle: dS = 0', { source = 602.5 })
  local equals_zero = backed(m.Tex('=0', { color = m.YELLOW }))
  equals_zero:next_to(derivative, m.RIGHT)
  scene:play(m.Write(equals_zero), randy:animate():change('confused', equals_zero))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change('plain', big_rectangle))
  scene:play(m.FadeOut(tiny_step_group), lil_rect:animate():move_to(dot))
  scene:wait()

  -- show_tangent_step
  local p = dot:get_center()
  local step_vect = C.rotate_vector(p, PI / 2) * (1 / C.norm(p))
  local np = p + step_vect * (1 / zf)
  local ip = m.vec(p[1], np[2], 0)
  local new_dot2 = dot:copy():move_to(np)
  local step_dy_line = m.Line(p, ip, { color = m.RED })
  local step_dx_line = m.Line(ip, np, { color = m.GREEN })
  local s25 = m.Tex('S = 25', { color = s.example_color })
  s25:next_to(p, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT)
  s25:scale(1 / zf, { about_point = p })
  local arrows = {}
  for i, target in ipairs({ dot, new_dot2 }) do
    arrows[i] = m.Arrow(s25:get_top(), target:get_center(), {
      color = s.example_color, buff = m.SMALL_BUFF / zf, tip_length = 0.15 / zf, stroke_width = 3,
    })
  end
  for _, item in ipairs({ { step_dy_line, 'dy', m.RIGHT }, { step_dx_line, 'dx', m.UP } }) do
    local line = item[1]
    local label = m.Tex(item[2], { color = line:get_color() })
    label:next_to(line, item[3])
    label:scale(1 / zf, { about_point = line:get_center() })
    scene:play(m.ShowCreation(line))
    scene:play(m.Write(label))
  end
  scene:play(m.ShowCreation(new_dot2))
  scene:play(randy:animate():change('pondering', big_rectangle))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.Write(s25))
  scene:play(m.ShowCreation(arrows[1]))
  scene:wait()
  scene:play(m.ReplacementTransform(arrows[1]:copy(), arrows[2]))
  scene:wait(2)

  -- point_out_equalling_zero
  scene:play(m.FocusOn(equals_zero), randy:animate():look_at(equals_zero))
  scene:play(m.Indicate(equals_zero, { color = m.RED }))
  scene:play(m.Blink(randy))
  scene:play(randy:animate():change_mode('happy'))
  scene:play(randy:animate():look_at(big_rectangle))
  scene:wait(2)

  -- show_tangent_line
  scene:section('The tangent line, approximately', { source = 630.6 })
  local line = m.Line(m.ORIGIN, m.RIGHT * 5)
  line:rotate(C.angle_of_vector(p) + PI / 2)
  line:move_to(p)
  scene:play(m.PiCreatureSays(randy, 'Approximately...'))
  scene:play(m.Blink(randy))
  scene:play(m.RemovePiCreatureBubble(randy))
  scene:play(m.GrowFromCenter(line), randy:animate():look_at(line))
  scene:wait(2)
  scene:play(m.UpdateFromAlphaFunc(lil_rect, function(r, t) r:scale(1 + (zf / 2 - 1) * t) end,
    { run_time = 4, rate_func = m.there_and_back }))
  scene:wait(2)
end
