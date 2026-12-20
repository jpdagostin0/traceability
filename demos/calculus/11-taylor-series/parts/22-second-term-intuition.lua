-- SecondTermIntuition (chapter10.py, an AreaIsDerivative of chapter8.py):
-- the area function f_area under a graph, a nudge from a to x adding a
-- rectangle f(a)(x - a) and a near-triangle 1/2 f_area''(a)(x - a)^2, the
-- first three Taylor terms of f_area as pieces of area.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py and
-- chapter8.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The area under a graph', { source = 887 })
  scene:clear()
  local function func(x) return x * (x - 1) * (x - 2) + 2 end
  local cfg = { t_max = 2.3, dx = 0.15, num_rects = 80 }
  local axes = m.GraphAxes({ x_max = 4, x_axis_label = '', y_axis_label = '', y_min = -1, y_max = 5 })
  scene:add(axes)
  local v_graph = axes:get_graph(func, { x_range = { -1, 4 }, color = m.WHITE, samples = 160 })
  local function get_area(t_min, t_max)
    local width = math.max(t_max - t_min, 0.01)
    return axes:get_riemann_rectangles(v_graph, { x_min = t_min, x_max = t_max, dx = width / cfg.num_rects,
      stroke_width = 0, start_color = m.BLUE_E, end_color = m.GREEN, fill_opacity = 1 })
  end
  local function v_line_at(x) return axes:get_vertical_line_to_graph(x, v_graph, { color = m.YELLOW }) end
  local area = get_area(0, cfg.t_max)
  local func_name = m.Tex('f_{\\text{area}}(x)')
  func_name:move_to(axes:c2p(0.6, 1))
  scene:add(v_graph, area, func_name)
  -- add_T_label
  local triangle = m.RegularPolygon(3, { start_angle = math.pi / 2, stroke_width = 0, fill_color = m.WHITE,
    fill_opacity = 1 })
  triangle:set_height(m.MED_SMALL_BUFF)
  triangle:move_to(axes:c2p(cfg.t_max, 0), m.UP)
  local T_label = m.Tex('x')
  T_label:next_to(triangle, m.DOWN)
  local right_v_line = v_line_at(cfg.t_max)
  scene:play(m.DrawBorderThenFill(triangle), m.Create(right_v_line), m.Write(T_label, { run_time = 1 }))
  local T_label_group = m.VGroup(T_label, triangle)
  local curr_max = cfg.t_max
  -- change_area_bounds
  local function change_area_bounds(new_t_max, run_time)
    local t0 = curr_max
    local group = m.VGroup(area, right_v_line, T_label_group)
    scene:play(m.UpdateFromAlphaFunc(group, function(g, alpha)
      local t = t0 + (new_t_max - t0) * alpha
      g[1]:become(get_area(0, t))
      g[2]:become(v_line_at(t))
      g[3]:move_to(g[2]:get_start(), m.UP)
    end, { run_time = run_time or 1 }))
    scene:add(v_graph, func_name)
    curr_max = new_t_max
  end
  for _, target in ipairs({ 1.6, 2.7, cfg.t_max }) do change_area_bounds(target, 3) end

  scene:section('The graph is its derivative', { source = 910 })
  local deriv = m.Tex('\\frac{df_{\\text{area}}}{dx}(x)')
  deriv:next_to(axes:i2gp(2.7, v_graph), m.RIGHT)
  if deriv:get_right()[1] > m.FRAME_WIDTH / 2 - 0.2 then deriv:shift(m.LEFT * (deriv:get_right()[1] - m.FRAME_WIDTH / 2 + 0.2)) end
  scene:play(m.ApplyWave(v_graph, { direction = m.UP }))
  scene:play(m.Write(deriv, { run_time = 2 }))
  scene:wait()

  scene:section('A nudge dx', { source = 918 })
  local a = cfg.t_max
  local dark_area = area:copy()
  dark_area:set_fill(m.BLACK, 0.5)
  --- The rectangle of width dx at a, its braces and label.
  local function pieces(dx)
    local x0, x1 = axes:c2p(a, 0), axes:c2p(a + dx, func(a))
    local rect = m.Rectangle({ width = x1[1] - x0[1], height = x1[2] - x0[2], stroke_width = 0, fill_color = m.YELLOW,
      fill_opacity = 0.75 })
    rect:move_to((x0 + x1) / 2)
    local dx_brace = m.Brace(rect, m.DOWN, { buff = 0 })
    local dx_label = dx_brace:get_tex('dx')
    local height_brace = m.Brace(rect, m.LEFT)
    return { rect = rect, dx_brace = dx_brace, dx_label = dx_label, height_brace = height_brace,
      area = get_area(0, a + dx), v_line = v_line_at(a + dx) }
  end
  local pc = pieces(cfg.dx)
  change_area_bounds(a + cfg.dx)
  scene:play(m.FadeIn(dark_area))
  scene:add(v_graph, func_name, deriv)
  local rect, dx_brace, dx_label, height_brace = pc.rect, pc.dx_brace, pc.dx_label, pc.height_brace
  scene:play(m.FadeOut(T_label_group), m.FadeIn(m.VGroup(dx_label, dx_brace)), m.FadeIn(rect), m.FadeIn(height_brace))
  scene:wait()
  -- transition_to_alt_config(dx = dx/10), and back.
  for _, dx in ipairs({ cfg.dx / 10, cfg.dx }) do
    local alt = pieces(dx)
    scene:play(m.Transform(rect, alt.rect), m.Transform(dx_brace, alt.dx_brace), m.Transform(dx_label, alt.dx_label),
      m.Transform(height_brace, alt.height_brace), m.Transform(area, alt.area), m.Transform(right_v_line, alt.v_line),
      { run_time = 3 })
    scene:add(v_graph, func_name, deriv)
  end
  scene:play(m.FadeOut(height_brace))

  scene:section('A little triangle', { source = 942 })
  local top_left, v_top = rect:get_corner(m.UL), right_v_line:get_end()
  local tri = m.Polygon(top_left, m.vec(v_top[1], top_left[2], 0), v_top,
    { stroke_width = 0, fill_color = m.MAROON_B, fill_opacity = 1 })
  local circle = m.Circle({ color = m.RED })
  circle:move_to(tri)
  circle:set_height(tri:get_height() * 1.3)
  scene:play(m.DrawBorderThenFill(tri))
  scene:play(m.Create(circle))
  scene:play(m.FadeOut(circle))

  scene:section('From a to x', { source = 949 })
  local x_minus_a = m.Tex('(x-a)')
  x_minus_a:scale(0.7)
  x_minus_a:move_to(dx_label)
  for _, pair in ipairs({ { m.LEFT, 'a' }, { m.RIGHT, 'x' } }) do
    local vect = pair[1]
    local point = rect:get_corner(m.DOWN + vect)
    local label = m.Tex(pair[2])
    label:next_to(point, m.DOWN + vect)
    label:shift(m.LARGE_BUFF * vect)
    local arrow = m.Arrow(label:get_corner(m.UP - vect), point, { buff = m.SMALL_BUFF, tip_length = 0.2, color = m.WHITE })
    scene:play(m.Write(label), m.Create(arrow))
    scene:wait()
  end
  scene:wait()
  scene:play(m.ReplacementTransform(dx_label, x_minus_a))
  scene:wait()

  scene:section('The area of the triangle', { source = 958 })
  local tex_scale_factor = 0.7
  local triangle_copy = tri:copy()
  local base_line = m.Line(tri:get_corner(m.DL), tri:get_corner(m.DR), { color = m.RED })
  local base_label = m.TexText('Base = ', '$(x-a)$')
  base_label:scale(tex_scale_factor)
  base_label:next_to(base_line, m.DR, m.MED_LARGE_BUFF)
  base_label:shift(m.SMALL_BUFF * m.UP)
  local base_term = base_label[2]:copy()
  local base_arrow = m.Arrow(base_label:get_left(), base_line:get_center(), { buff = m.SMALL_BUFF, color = m.RED,
    tip_length = 0.2 })
  local h_brace = m.Brace(tri, m.RIGHT)
  local height_labels = {}
  for i, s in ipairs({ '(\\text{Slope})', '\\frac{d^2 f_{\\text{area}}}{dx^2}(a)' }) do
    height_labels[i] = m.Tex('\\text{Height} = ', s, '(x-a)')
    height_labels[i]:scale(tex_scale_factor)
    height_labels[i]:next_to(h_brace, m.RIGHT)
  end
  local height_term = m.VGroup(height_labels[2][2], height_labels[2][3]):copy()
  scene:play(m.FadeIn(base_label), m.Create(base_arrow), m.Create(base_line))
  scene:wait(2)
  scene:play(m.GrowFromCenter(h_brace), m.Write(height_labels[1]))
  scene:wait(2)
  scene:play(m.ReplacementTransform(height_labels[1], height_labels[2]))
  scene:wait(2)
  -- The area formula.
  local equals_half = m.Tex('=\\frac{1}{2}')
  equals_half:scale(tex_scale_factor)
  local group = m.VGroup(triangle_copy, equals_half, height_term, base_term)
  local target = group:copy()
  target:arrange(m.RIGHT, m.SMALL_BUFF)
  target:to_corner(m.UR)
  -- manim puts a 2 at the UR of the height's (x - a). Tex parts carry the
  -- whole expression's box, so typeset the height with ^{2} and take that
  -- part, lined up on the (x - a) in the target.
  local squared = m.Tex('\\text{Height} = ', '\\frac{d^2 f_{\\text{area}}}{dx^2}(a)', '(x-a)', '^{2}')
  squared:scale(tex_scale_factor)
  squared:shift(target[3][2]:get_center() - squared[3]:get_center())
  local exp_2 = squared[4]
  equals_half:scale(0.1)
  equals_half:move_to(tri)
  equals_half:set_fill(nil, 0)
  scene:add(group)
  scene:play(m.FadeOut(deriv), m.Transform(group, target, { run_time = 2 }))
  scene:wait(2)
  scene:play(m.Transform(base_term, exp_2))
  scene:wait(2)

  scene:section('Three terms, three pieces of area', { source = 995 })
  local mini_area, mini_rect, mini_triangle = dark_area:copy(), rect:copy(), tri:copy()
  mini_area:set_fill(m.BLUE_E, 1)
  mini_area:set_height(1)
  mini_rect:set_height(1)
  mini_triangle:set_height(0.5)
  local geometric_taylor = m.VGroup(m.Tex('f(x) \\approx '), mini_area, m.Tex('+'), mini_rect, m.Tex('+'), mini_triangle)
  geometric_taylor:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  geometric_taylor:to_corner(m.UL)
  local analytic_taylor = m.Tex('f(x) \\approx', 'f(a)', '+', '\\frac{df}{dx}(a)(x-a)', '+',
    '\\frac{1}{2}\\frac{d^2 f}{dx^2}(a)(x-a)^2')
  analytic_taylor[2]:set_color(m.BLUE)
  analytic_taylor[4]:set_color(m.YELLOW)
  analytic_taylor[6]:set_color(m.MAROON_B)
  analytic_taylor:scale(0.7)
  analytic_taylor:next_to(geometric_taylor, m.DOWN, nil, m.LEFT)
  local parts = {}
  for i = 1, 6 do parts[i] = analytic_taylor[i] end
  analytic_taylor:add_background_rectangle()
  local new_func_name = m.Tex('f_{\\text{area}}(a)')
  new_func_name:replace(func_name)
  scene:play(m.FadeIn(geometric_taylor, { run_time = 2, lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.FadeIn(m.VGroup(analytic_taylor.background_rectangle, parts[1], parts[2], parts[3])),
    dark_area:animate():set_fill(m.BLUE_E, 1), m.Transform(func_name, new_func_name))
  scene:add(func_name)
  scene:wait()
  scene:play(m.ApplyMethod(rect, function(r) r:scale(0.5) end, { rate_func = m.there_and_back }))
  scene:play(m.FadeIn(m.VGroup(parts[4], parts[5])))
  scene:wait(2)
  scene:play(m.ApplyMethod(tri, function(t) t:scale(0.5) end, { rate_func = m.there_and_back }))
  scene:play(m.FadeIn(parts[6]))
  scene:wait(3)
end
