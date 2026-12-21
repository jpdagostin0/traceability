-- AlternateExample: the curves sin(x) y^2 = x, a point (x, y) on them, a
-- tiny step dx, dy in a zoomed canvas, and the change of each side:
-- sin(x)(2y dy) + y^2(cos(x) dx) = dx.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Z = require 'parts.zoom'
local C = require 'parts.circle'
local sqrt, sin, atan2, PI = math.sqrt, math.sin, math.atan2, math.pi
local backed = C.backed

local U = 0.75 -- space units per plane unit along x

return function(scene)
  scene:section('The curves sin(x) y^2 = x', { source = 658.2 })
  scene:clear()
  local example_color = m.MAROON_B
  local zf = 10
  local z = Z.new(scene, { zoom_factor = zf, zoomed_canvas_corner = m.DR, zoomed_canvas_frame_shape = { 3, 4 } })

  -- add_plane
  local formula = backed(m.Tex('\\sin', '(', 'x', ')', 'y', '^2', '=', 'x'))
  formula:to_corner(m.UL)
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -4, 4, 1 }, x_length = 20 * U, y_length = 8 })
  plane:fade()
  plane:add_coordinates()
  scene:add(formula)
  scene:play(m.Write(plane, { run_time = 2 }))
  scene:add(formula)
  scene:wait()
  local f = formula.tex
  local lhs = m.VGroup(f[1], f[2], f[3], f[4], f[5], f[6])
  local rhs = m.VGroup(f[8])

  -- draw_graph
  local graphs = m.VGroup()
  for _, u in ipairs({ -1, 1 }) do
    for _, r in ipairs({ { -4 * PI, -2 * PI }, { -PI, PI }, { 2 * PI, 4 * PI } }) do
      graphs:add(m.FunctionGraph(function(x)
        local y = u * sqrt(x / sin(x))
        if y ~= y or math.abs(y) > 4.5 then return 0 / 0 end
        return y
      end, { x_range = { r[1] + 0.1, r[2] - 0.1 }, samples = 200 }))
    end
  end
  graphs:stretch(U, 1, { about_point = m.ORIGIN })
  scene:play(m.ShowCreation(graphs, { run_time = 3, lag_ratio = 0 }))
  scene:wait()
  local graph = graphs[5]

  -- emphasize_meaning_of_points
  local dot = m.Dot(m.ORIGIN, { color = example_color })
  local label = backed(m.Tex('(', 'x', ',', 'y', ')', { color = example_color }))
  local function place(d, l, alpha)
    local prop = 0.9 + (0.1 - 0.9) * alpha
    local point = graph:point_from_proportion(prop)
    d:move_to(point)
    local n = C.norm(point)
    local vect = n > 0 and point * (1 / n) or m.RIGHT
    vect = m.vec(vect[1] * 2, -vect[2], 0)
    l:move_to(point + vect * (0.4 * l:get_width()))
  end
  local dot_and_label = m.VGroup(dot, label)
  place(dot, label, 0)
  scene:play(m.ShowCreation(dot), m.Write(label), { run_time = 1 })
  scene:play(m.UpdateFromAlphaFunc(dot_and_label, function(g, a) place(g[1], g[2], a) end, { run_time = 3 }))
  scene:wait()
  local movers = m.VGroup()
  local anims = {}
  for count, ij in ipairs({ { 2, 3 }, { 2, 8 }, { 4, 5 } }) do
    local mover = label.tex[ij[1]]:copy()
    movers:add(mover)
    local c = count - 1
    anims[#anims + 1] = mover:animate({ run_time = 3, rate_func = m.squish_rate_func(m.smooth, c / 6, c / 6 + 2 / 3) })
      :move_to(f[ij[2]])
  end
  scene:play(unpack(anims))
  scene:wait()
  scene:play(m.UpdateFromAlphaFunc(dot_and_label, function(g, a) place(g[1], g[2], a) end,
    { run_time = 3, rate_func = function(t) return 1 - m.smooth(t) end }))
  scene:wait()
  scene:play(m.FadeOut(movers))

  -- zoom_in
  scene:section('A tiny step', { source = 676.0 })
  Z.activate(z)
  local lil_rect = z.little_rectangle
  lil_rect:scale(zf)
  lil_rect:move_to(dot)
  scene:wait()
  local center = dot:get_center()
  scene:play(dot_and_label:animate():scale(1 / zf, { about_point = center }), { run_time = 1 })
  scene:play(lil_rect:animate():scale(1 / zf, { about_point = center }), { run_time = 1 })
  scene:wait()

  -- show_tiny_step
  local point = dot:get_center()
  local step_vect = (m.UP + m.LEFT) * (1.2 / zf)
  local new_point = point + step_vect
  local interim_point = m.vec(new_point[1], point[2], 0)
  local dx_line = m.Line(point, interim_point, { color = m.GREEN })
  local dy_line = m.Line(interim_point, new_point, { color = m.RED })
  for _, item in ipairs({ { dx_line, 'dx', m.DOWN }, { dy_line, 'dy', m.LEFT } }) do
    local line = item[1]
    local l = m.Tex(item[2], { color = line:get_color() })
    l:next_to(line, item[3], m.SMALL_BUFF)
    l:scale(1 / zf, { about_point = line:get_center() })
    line.label = backed(l)
  end
  local arrow = m.Arrow(point, new_point, { buff = 0, tip_length = 0.15 / zf, color = m.WHITE, stroke_width = 3 })
  scene:play(m.ShowCreation(arrow))
  for _, line in ipairs({ dx_line, dy_line }) do
    scene:play(m.ShowCreation(line))
    scene:play(m.Write(line.label, { run_time = 1 }))
  end
  scene:wait()

  -- ask_about_derivatives
  scene:section('How much does each side change?', { source = 683.8 })
  local word = backed(m.TexText('Change?'))
  word:next_to(m.Line(lhs:get_center(), rhs:get_center()), m.DOWN, 1.5 * m.LARGE_BUFF)
  local arrows = m.VGroup(m.Arrow(word:get_center(), lhs:get_center(), { color = m.YELLOW_C }),
    m.Arrow(word:get_center(), rhs:get_center(), { color = m.YELLOW_C }))
  scene:play(m.FocusOn(formula))
  scene:play(m.Write(word), m.ShowCreation(arrows))
  scene:wait()
  scene:play(m.FadeOut(word), m.FadeOut(arrows))

  -- differentiate_lhs
  scene:section('Left d-right plus right d-left', { source = 692.5 })
  local brace = m.Brace(lhs, m.DOWN)
  local sine_x = m.VGroup(f[1], f[2], f[3], f[4])
  local sine_rect = m.BackgroundRectangle(sine_x)
  local y_squared = m.VGroup(f[5], f[6])
  local mnemonic = m.TexText("``", 'Left', ' d-Right', ' + ', 'Right', " d-Left''", { arg_separator = '' })
  mnemonic[3]:set_color(m.RED)
  mnemonic[6]:set_color(m.GREEN)
  mnemonic:set_width(m.FRAME_WIDTH / 2 - 2 * m.MED_LARGE_BUFF)
  mnemonic = backed(mnemonic)
  mnemonic:next_to(m.ORIGIN, m.UP)
  mnemonic:to_edge(m.LEFT)

  local derivative = m.Tex('\\sin(x)', '(2y\\,dy)', '+', 'y^2', '(\\cos(x)\\,dx)')
  derivative[2]:set_color(m.RED)
  derivative[5]:set_color(m.GREEN)
  derivative:set_width(m.FRAME_WIDTH / 2 - 2 * m.MED_LARGE_BUFF)
  derivative:next_to(brace, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local derivative_rects = {
    m.BackgroundRectangle(m.VGroup(derivative[1], derivative[2])),
    m.BackgroundRectangle(m.VGroup(derivative[3], derivative[4], derivative[5])),
  }
  derivative_rects[2]:stretch(1.05, 1)

  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(mnemonic))
  scene:wait()
  local pairs_ = {
    { sine_rect, derivative_rects[1] }, { sine_x, derivative[1] }, { y_squared, derivative[2] },
    { sine_rect, derivative_rects[2] }, { y_squared, derivative[3] }, { y_squared, derivative[4] },
    { sine_x, derivative[5] },
  }
  for _, range in ipairs({ { 1, 3 }, { 4, 7 } }) do
    local list = {}
    for k = range[1], range[2] do
      list[#list + 1] = m.ReplacementTransform(pairs_[k][1]:copy(), pairs_[k][2], { path_arc = PI / 2 })
    end
    scene:play(unpack(list))
    scene:wait()
    scene:play(m.Indicate(pairs_[range[2]][2]))
    scene:wait()
  end
  scene:wait()
  scene:play(m.FadeOut(mnemonic))
  local lhs_derivative = m.VGroup(derivative_rects[1], derivative_rects[2], derivative)

  -- differentiate_rhs
  scene:section('The right side changes by dx', { source = 712.0 })
  local equals_dx = m.Tex('=', 'dx')
  equals_dx:scale(0.9)
  equals_dx[2]:set_color(m.GREEN)
  -- Opaque and reaching back over the gap to the left side: the plane's
  -- y tick "2" sits right there.
  equals_dx = backed(equals_dx, { fill_opacity = 1, buff = m.SMALL_BUFF })
  equals_dx:next_to(lhs_derivative, m.RIGHT, m.SMALL_BUFF)
  local circle = m.Circle({ color = m.GREEN })
  circle:replace(rhs)
  circle:scale(1.7)
  local rhs_arrow = m.Arrow(rhs:get_right(), equals_dx.tex[2]:get_top(), { color = m.GREEN })
  scene:play(m.ReplacementTransform(brace, circle))
  scene:play(m.ShowCreation(rhs_arrow))
  scene:play(m.Write(equals_dx))
  scene:wait()
  scene:play(m.FadeOut(circle), m.FadeOut(rhs_arrow))

  -- put_step_on_curve
  scene:section('Both sides change by the same amount', { source = 719.2 })
  local arrow_end = arrow:get_end()
  local xs = arrow_end[1] / U
  local new_end_point = m.vec(arrow_end[1], sqrt(xs / sin(xs)), 0)
  local label_offset = dy_line.label:get_center() - dy_line:get_center()
  local dy_start = dy_line:get_start()
  scene:play(
    arrow:animate():put_start_and_end_on(point, new_end_point),
    dy_line:animate():put_start_and_end_on(dy_start, new_end_point),
    dy_line.label:animate():move_to((dy_start + new_end_point) * 0.5 + label_offset),
    lil_rect:animate():shift(m.DOWN * (lil_rect:get_height() / 3)),
    { run_time = 2 })
  scene:wait(2)

  -- emphasize_equality
  scene:play(m.FocusOn(lhs))
  scene:wait()
  scene:play(m.Indicate(lhs))
  scene:play(m.Indicate(rhs))
  scene:wait()

  -- manipulate_to_find_dy_dx
  scene:section('Commonly, solve for dy/dx', { source = 740.2 })
  local full_derivative = m.VGroup(lhs_derivative, equals_dx)
  local brace2 = m.Brace(full_derivative, m.DOWN)
  local words = backed(brace2:get_text('Commonly, solve for $dy/dx$'))
  scene:play(m.GrowFromCenter(brace2))
  scene:play(m.Write(words))
  scene:wait()
  local randy = m.Randolph()
  randy:to_corner(m.DL)
  randy:look_at(full_derivative)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change_mode('confused'))
  scene:play(m.Blink(randy))
  scene:wait(2)
  scene:play(randy:animate():change_mode('pondering'))
  scene:play(m.Blink(randy))
  scene:wait()
end
