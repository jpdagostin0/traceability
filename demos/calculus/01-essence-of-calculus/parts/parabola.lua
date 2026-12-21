-- AreaUnderParabola (chapter1.py) as steps on a state table, so
-- PlayingTowardsDADX and AlternateAreaUnderCurve, which subclass it, can
-- skip through its first steps and continue: the graph, its area as
-- rectangles, the question, a variable right end x and A(x).
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local P = {}

local DEFAULTS = {
  x_max = 4, x_labeled_nums = { -1, 0, 1, 2, 3, 4 }, y_min = 0, y_max = 15, y_tick_frequency = 2.5,
  y_labeled_nums = { 5, 10, 15 }, n_rect_iterations = 6, default_right_x = 3,
  func = function(x) return x * x end, graph_label_tex = 'x^2', graph_label_x_val = 3.8,
  deriv_dx = 0.2,
}

--- The scene's state for `config` (AreaUnderParabola's CONFIG, overridden
--- by subclasses' CONFIG), with its axes.
function P.new(config)
  local p = {}
  for k, v in pairs(DEFAULTS) do p[k] = v end
  for k, v in pairs(config or {}) do p[k] = v end
  p.axes = m.GraphAxes({
    x_max = p.x_max, x_axis_width = p.x_axis_width, y_axis_height = p.y_axis_height, x_labeled_nums = p.x_labeled_nums,
    y_min = p.y_min, y_max = p.y_max, y_tick_frequency = p.y_tick_frequency,
    y_labeled_nums = p.y_labeled_nums, graph_origin = p.graph_origin,
    x_axis_label = p.x_axis_label, y_axis_label = p.y_axis_label,
  })
  return p
end

function P.setup_axes(scene, p)
  scene:add(p.axes)
end

function P.show_graph(scene, p)
  p.graph = p.axes:get_graph(p.func, { x_range = { p.axes.x_axis.x_min, p.x_max }, color = m.BLUE })
  p.graph_label = p.axes:get_graph_label(p.graph, p.graph_label_tex,
    { direction = m.LEFT, x_val = p.graph_label_x_val })
  scene:play(m.Create(p.graph))
  scene:play(m.Write(p.graph_label))
  scene:wait()
end

--- Rectangles of width `dx` under the graph from 0 to `x`.
function P.rects(p, x, dx, stroke_width)
  return p.axes:get_riemann_rectangles(p.graph, { x_min = 0, x_max = x, dx = dx, stroke_width = stroke_width })
end

function P.show_area(scene, p)
  local lists = {}
  for n = 0, p.n_rect_iterations - 1 do
    local dx = 0.25 / 2 ^ n
    lists[#lists + 1] = P.rects(p, p.default_right_x, dx, 4 * dx)
  end
  local rects = lists[1]
  scene:play(m.DrawBorderThenFill(rects, { run_time = 2, rate_func = m.smooth, lag_ratio = 0.5 }))
  scene:add(p.axes, p.graph)
  scene:wait()
  for k = 2, #lists do
    scene:play(m.Transform(rects, lists[k], { lag_ratio = 0.5 }))
    scene:add(p.axes, p.graph)
  end
  scene:wait()
  p.rects = rects
  p.dx = 0.25 / 2 ^ (p.n_rect_iterations - 1)
  p.stroke_width = 4 * p.dx
end

function P.ask_about_area(scene, p)
  local rects = p.rects
  local question = m.TexText('Area?')
  question:move_to(rects:get_top(), m.DOWN)
  local mid_rect = rects[math.floor(2 * rects:len() / 3) + 1]
  local arrow = m.Arrow(question:get_bottom(), mid_rect:get_center(), { color = m.YELLOW })
  local v_lines = m.VGroup()
  for _, x in ipairs({ 0, p.default_right_x }) do
    v_lines:add(m.DashedLine(m.UP * m.FRAME_HEIGHT, m.ORIGIN, { color = m.RED }):move_to(p.axes:c2p(x, 0), m.DOWN))
  end
  scene:play(m.Write(question), m.Create(arrow))
  scene:wait()
  scene:play(m.Create(v_lines, { run_time = 2 }))
  scene:wait()
  p.question, p.question_arrow, p.v_lines = question, arrow, v_lines
end

function P.show_confusion(scene, p)
  local morty = m.Mortimer():to_corner(m.DR)
  scene:play(m.FadeIn(morty))
  scene:play(morty:animate():change('confused', p.question))
  scene:play(morty:animate():look_at(p.rects:get_bottom()))
  scene:play(m.Blink(morty))
  scene:play(morty:animate():look_at(p.question))
  scene:wait()
  scene:play(m.Blink(morty))
  scene:play(m.FadeOut(morty))
end

--- move_right_point_to: the right end slides to `target_x`, the
--- rectangles (as many, narrower or wider) following it.
function P.move_right_point_to(scene, p, target_x, opts)
  opts = opts or {}
  local v_line, slider, rects = p.v_lines[2], p.right_point_slider, p.rects
  local curr_x = p.axes.x_axis:point_to_number(v_line:get_bottom())
  local group = m.VGroup(rects, v_line, slider)
  scene:play(m.UpdateFromAlphaFunc(group, function(g, alpha)
    local x = curr_x + (target_x - curr_x) * alpha
    local new_rects = P.rects(p, x, p.dx * x / 3, p.stroke_width)
    local point = p.axes:c2p(x, 0)
    g[2]:move_to(point, m.DOWN)
    g[3]:move_to(point, m.UP)
    g[1]:become(new_rects)
  end, { run_time = opts.run_time or 1 }))
  if p.extra_foreground then scene:add(unpack(p.extra_foreground)) end
end

function P.show_variable_endpoint(scene, p)
  local triangle = m.RegularPolygon({ n = 3, start_angle = math.pi / 2, stroke_width = 0, fill_color = m.WHITE,
    fill_opacity = 1 })
  triangle:set_height(0.25)
  triangle:move_to(p.v_lines[2]:get_bottom(), m.UP)
  local x_label = m.Tex('x'):next_to(triangle, m.DOWN)
  p.right_point_slider = m.VGroup(triangle, x_label)
  local A_func = m.Tex('A(x)'):move_to(p.question, m.DOWN)
  if p.axes.x_axis.numbers then
    scene:play(m.FadeOut(p.axes.x_axis.numbers))
    p.axes.x_axis:remove(p.axes.x_axis.numbers)
  end
  scene:play(m.DrawBorderThenFill(p.right_point_slider))
  P.move_right_point_to(scene, p, 2)
  scene:wait()
  P.move_right_point_to(scene, p, p.default_right_x)
  scene:wait()
  scene:play(m.ReplacementTransform(p.question, A_func))
  scene:wait()
  p.A_func = A_func
end

function P.name_integral(scene, p)
  local f_tex = '$' .. p.graph_label_tex .. '$'
  local words = m.TexText("``Integral'' of ", f_tex)
  words:set_color_by_tex(f_tex, p.graph_label:get_color())
  local brace = m.Brace(p.A_func, m.UP)
  words:next_to(brace, m.UP)
  scene:play(m.Write(words), m.GrowFromCenter(brace))
  scene:wait()
  for _, x in ipairs({ 4, 2, p.default_right_x }) do P.move_right_point_to(scene, p, x, { run_time = 2 }) end
  p.integral_words_group = m.VGroup(brace, words)
end

-- PlayingTowardsDADX's steps.

--- The sliver at the right end for a nudge `dx` (and right end `x`): the
--- moved line, the rectangles, the dA rectangle, braces and labels, laid
--- out as describe_sliver does. `transition` animates to such a layout.
function P.sliver(p, dx, x)
  x = x or p.default_right_x
  local axes = p.axes
  local l = {}
  l.v_left = p.v_lines[2]:copy():move_to(axes:c2p(x, 0), m.DOWN)
  l.v_right = p.v_lines[2]:copy():move_to(axes:c2p(x + dx, 0), m.DOWN)
  l.rights = m.VGroup(l.v_left, l.v_right)
  l.rects = P.rects(p, x + dx, p.dx * (x + dx) / 3, p.stroke_width)
  l.shadow = P.rects(p, x, p.dx * x / 3, p.stroke_width):set_fill(m.BLACK, 0.5)
  l.dx_brace = m.Brace(l.rights, m.DOWN)
  l.dx_label = l.dx_brace:get_text('$dx$')
  local h = axes:c2p(0, p.func(x))[2] - axes:c2p(0, 0)[2]
  l.dA_rect = m.Rectangle({ width = math.max(l.rights:get_width(), 1e-3), height = h, stroke_width = 0,
    fill_color = m.YELLOW, fill_opacity = 0.5 }):move_to(l.rights, m.DOWN)
  l.dA_label = m.Tex('d', 'A'):next_to(l.dA_rect, m.RIGHT, m.MED_LARGE_BUFF, m.UP):set_color(m.GREEN)
  l.dA_arrow = m.Arrow(l.dA_label:get_bottom() + m.DOWN * m.MED_SMALL_BUFF, l.dA_rect:get_center(),
    { buff = 0, color = m.WHITE })
  l.side_brace = m.Brace(l.dA_rect, m.LEFT)
  l.label_copy = p.graph_label:copy():set_color(m.WHITE):next_to(l.side_brace, m.LEFT, m.SMALL_BUFF)
  return l
end

--- transition_to_alt_config for the nudge: every sliver piece on screen
--- morphs into its layout for `dx` (and right end `x`).
function P.transition(scene, p, dx, x, opts)
  opts = opts or {}
  local l = P.sliver(p, dx, x)
  local anims = {
    m.Transform(p.v_lines[2], l.v_right), m.Transform(p.original_v_line, l.v_left),
    m.Transform(p.rects, l.rects), m.Transform(p.shadow_rects, l.shadow),
  }
  for _, key in ipairs({ 'dx_brace', 'dx_label', 'dA_rect', 'dA_label', 'dA_arrow', 'side_brace', 'label_copy' }) do
    if p.sliver_mobs and p.sliver_mobs[key] then anims[#anims + 1] = m.Transform(p.sliver_mobs[key], l[key]) end
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 2 }
  scene:play(unpack(anims))
  p.deriv_dx = dx
end

function P.nudge_x(scene, p)
  p.shadow_rects = p.rects:copy():set_fill(m.BLACK, 0.5)
  p.original_v_line = p.v_lines[2]:copy()
  p.right_v_lines = m.VGroup(p.original_v_line, p.v_lines[2])
  scene:add(p.original_v_line)
  p.extra_foreground = { p.original_v_line }
  local curr_x = p.axes.x_axis:point_to_number(p.original_v_line:get_bottom())
  P.move_right_point_to(scene, p, curr_x + p.deriv_dx)
  scene:play(m.FadeIn(p.shadow_rects))
  scene:add(p.axes, p.graph, p.original_v_line, p.v_lines)
end

function P.describe_sliver(scene, p)
  local l = P.sliver(p, p.deriv_dx)
  local dx_group = m.VGroup(l.dx_brace, l.dx_label)
  local difference_in_area = m.TexText('d', 'ifference in ', 'A', 'rea', { arg_separator = '' })
  difference_in_area:set_color_by_tex('d', m.GREEN, { substring = false })
  difference_in_area:set_color_by_tex('A', m.GREEN, { substring = false })
  difference_in_area:scale(0.7)
  difference_in_area:next_to(l.dA_label, m.UP, m.MED_SMALL_BUFF, m.LEFT)
  local graph_label_copy = p.graph_label:copy()
  scene:play(m.FadeOut(p.right_point_slider), m.FadeIn(dx_group))
  scene:play(m.Indicate(l.dx_label))
  scene:wait()
  scene:play(m.Create(l.dA_arrow))
  scene:wait()
  scene:play(m.Write(l.dA_label, { run_time = 2 }))
  scene:wait()
  scene:play(m.ReplacementTransform(l.dA_label[1]:copy(), difference_in_area[1]),
    m.ReplacementTransform(l.dA_label[2]:copy(), difference_in_area[3]),
    m.FadeIn(difference_in_area[2]), m.FadeIn(difference_in_area[4]))
  scene:wait(2)
  scene:play(m.FadeIn(l.dA_rect))
  scene:add(l.dA_arrow)
  scene:play(m.GrowFromCenter(l.side_brace))
  scene:play(graph_label_copy:animate():set_color(m.WHITE):next_to(l.side_brace, m.LEFT, m.SMALL_BUFF))
  scene:wait()
  scene:play(m.Indicate(dx_group))
  scene:wait()
  scene:play(m.FadeOut(difference_in_area))
  p.dx_group, p.dA_rect, p.dA_label, p.graph_label_copy = dx_group, l.dA_rect, l.dA_label, graph_label_copy
  p.sliver_mobs = { dx_brace = l.dx_brace, dx_label = l.dx_label, dA_rect = l.dA_rect, dA_label = l.dA_label,
    dA_arrow = l.dA_arrow, side_brace = l.side_brace, label_copy = graph_label_copy }
end

--- shrink_dx: the nudge becomes 0.05 (and, unless `stay`, back again).
function P.shrink_dx(scene, p, stay)
  local before = p.deriv_dx
  P.transition(scene, p, 0.05)
  if not stay then
    scene:wait()
    P.transition(scene, p, before)
  end
end

function P.write_dA_dx(scene, p, opts)
  opts = opts or {}
  local f_tex = p.graph_label_tex
  local equation = m.Tex('dA', '\\approx', f_tex, 'dx')
  equation:to_edge(m.RIGHT):shift(m.UP * 3)
  local deriv_equation = m.Tex('{dA', '\\over \\,', 'dx}', '\\approx', f_tex)
  deriv_equation:move_to(equation, m.UL)
  for _, tex_mob in ipairs({ equation, deriv_equation }) do tex_mob:set_color_by_tex('dA', m.GREEN) end
  local dA = m.VGroup(p.dA_label[1], p.dA_label[2])
  local x_squared, dx = p.graph_label_copy, p.dx_group[2]
  scene:play(m.ReplacementTransform(x_squared:copy(), equation:get_part_by_tex(f_tex), { run_time = 2 }),
    m.ReplacementTransform(dx:copy(), equation:get_part_by_tex('dx'), { run_time = 2 }),
    m.ReplacementTransform(dA:copy(), equation:get_part_by_tex('dA'), { run_time = 2 }))
  scene:play(m.Write(equation:get_part_by_tex('approx')))
  scene:wait()
  for _, pair in ipairs({ { f_tex, x_squared }, { 'dx', dx } }) do
    scene:play(m.Indicate(equation:get_part_by_tex(pair[1])), m.Indicate(pair[2]))
    scene:wait(2)
  end
  local anims = {}
  for _, tex in ipairs({ 'dA', 'approx', f_tex, 'dx' }) do
    anims[#anims + 1] = m.ReplacementTransform(equation:get_part_by_tex(tex), deriv_equation:get_part_by_tex(tex),
      { run_time = 2 })
  end
  anims[#anims + 1] = m.Write(deriv_equation:get_part_by_tex('over'))
  scene:play(unpack(anims))
  scene:wait(2)
  if not opts.no_shrink then
    P.shrink_dx(scene, p, true)
    scene:wait()
  end
  p.deriv_equation = deriv_equation
end

return P
