-- PiecewiseConstantPlot (chapter8.py) as steps on one state, since the
-- video cuts away from it four times (the car with jumps in speed, the
-- students, the car journeys, "Tell me that's not surprising") and comes
-- back: velocity always changing, a piecewise constant approximation,
-- rectangles of width dt, one rectangle's area v(t) dt, the integral sign
-- as a sum, the roles of dt, and the area the sums approach.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

local P = {
  min_graph_proportion = 0.1, max_graph_proportion = 0.8, num_riemann_approximations = 7,
  riemann_rect_fill_opacity = 0.75, tick_size = 0.2,
}

local p = {}
P.state = p

--- What is on screen when the video cuts away.
function P.pause(scene)
  p.saved = {}
  for i, mob in ipairs(scene.mobjects) do p.saved[i] = mob end
end

--- Back to it after a cut.
function P.resume(scene)
  scene.mobjects = {}
  for i, mob in ipairs(p.saved) do scene.mobjects[i] = mob end
  scene:_checkpoint()
end

function P.setup_graph(scene)
  p.axes = V.axes({ y_axis_label = '' })
  p.v_graph, p.v_graph_label = V.get_v_graph_and_label(p.axes)
  scene:add(p.axes, p.v_graph, p.v_graph_label)
end

function P.get_pw_constant_graph()
  local result = m.VGroup()
  for left_x = 0, 7 do
    local y = V.v_func(left_x)
    result:add(m.Line(p.axes:c2p(left_x, y), p.axes:c2p(left_x + 1, y), { color = V.VELOCITY_COLOR }))
  end
  return result
end

function P.get_ticks(rects)
  local ticks = m.VGroup()
  local n = rects:len()
  for i = 0, n do
    local point = p.axes:c2p(8 * i / n, 0)
    ticks:add(m.Line(point + m.UP * (P.tick_size / 2), point + m.DOWN * (P.tick_size / 2), { color = m.YELLOW }))
  end
  return ticks
end

function P.always_changing(scene)
  local axes, graph = p.axes, p.v_graph
  local group = m.VGroup(m.Dot(), m.Arrow(m.LEFT, m.RIGHT, { color = m.YELLOW_C }), m.TexText('Always changing'))
  local function update_group(g, alpha)
    local t = 8 * (P.min_graph_proportion + (P.max_graph_proportion - P.min_graph_proportion) * alpha)
    local point = axes:i2gp(t, graph)
    g[1]:move_to(point)
    local angle = axes:angle_of_tangent(t, graph) + math.pi / 2
    local vect = m.vec(math.cos(angle), math.sin(angle), 0)
    g[2]:become(m.Arrow(point + vect * (m.MED_SMALL_BUFF + 1.4), point + vect * m.MED_SMALL_BUFF,
      { color = m.YELLOW_C }))
    g[3]:next_to(g[2]:get_start(), m.UP)
    return g
  end
  update_group(group, 0)
  scene:play(m.Write(group[3]), m.Create(group[2]), m.DrawBorderThenFill(group[1]), { run_time = 1 })
  scene:play(m.UpdateFromAlphaFunc(group, update_group, { rate_func = m.there_and_back, run_time = 5 }))
  scene:wait()
  scene:play(m.FadeOut(group))
end

function P.show_piecewise_constant_graph(scene)
  local pw = P.get_pw_constant_graph()
  local alt_lines = {}
  for i = 1, 4 do
    local line = pw[i]:copy():set_color(m.YELLOW)
    line.start_dot = m.Dot(line:get_start(), { color = m.YELLOW })
    line.end_dot = m.Dot(line:get_end(), { color = m.YELLOW })
    alt_lines[i] = line
  end
  p.v_graph:save_state()
  p.v_graph_label:save_state()
  scene:play(p.v_graph:animate():fade(0.7), p.v_graph_label:animate():fade(0.7))
  scene:play(m.Create(pw, { run_time = 2 }))
  scene:wait()
  local line = alt_lines[1]
  scene:play(m.Create(line))
  scene:wait()
  for i = 2, 4 do
    local new_line = alt_lines[i]
    for _, mob in ipairs({ line.end_dot, new_line.start_dot, new_line }) do
      scene:play(m.Transform(line, mob, { run_time = 1 / 3 }))
    end
    scene:remove(line)
    scene:add(new_line)
    scene:wait(2)
    line = new_line
  end
  scene:play(m.FadeOut(line))
  p.pw_constant_graph = pw
end

function P.compute_distance_on_each_interval(scene)
  local rect_list = p.axes:get_riemann_rectangles_list(p.v_graph, P.num_riemann_approximations,
    { max_dx = 1, x_min = 0, x_max = 8 })
  for _, rects in ipairs(rect_list) do rects:set_fill(nil, P.riemann_rect_fill_opacity) end
  local flat = p.axes:get_graph(function() return 0 end)
  local flat_rects = p.axes:get_riemann_rectangles(flat, { x_min = 0, x_max = 8, dx = 1 })
  local rects = rect_list[1]
  local rect = rects[2]
  flat_rects.submobjects[2] = rect:copy()
  local right_brace, top_brace = m.Brace(rect, m.RIGHT), m.Brace(rect, m.UP)
  right_brace.label = right_brace:get_text('$7\\frac{\\text{m}}{\\text{s}}$')
  top_brace.label = top_brace:get_text('$1$s')
  scene:play(m.FadeIn(rect))
  for _, brace in ipairs({ right_brace, top_brace }) do
    scene:play(m.GrowFromCenter(brace), m.Write(brace.label, { run_time = 1 }))
    brace:add(brace.label)
    scene:wait()
  end
  scene:remove(rect)
  scene:play(m.ReplacementTransform(flat_rects, rects, { run_time = 2, lag_ratio = 0.5 }))
  scene:add(right_brace)
  scene:play(m.FadeOut(top_brace), m.FadeOut(right_brace))
  scene:wait()
  p.rects, p.rect_list = rects, rect_list
end

function P.approximate_original_curve(scene)
  scene:play(m.FadeOut(p.pw_constant_graph), m.Restore(p.v_graph), m.Restore(p.v_graph_label))
  scene:add(p.rects)
  for k = 2, #p.rect_list do
    p.rects = V.refine(scene, p.rects, p.rect_list[k])
    scene:wait()
  end
end

function P.revert_to_specific_approximation(scene)
  local target_rects = p.rect_list[3]:copy()
  target_rects:set_fill(nil, 1)
  local ticks = P.get_ticks(target_rects)
  local brace = m.Brace(m.VGroup(ticks[5], ticks[6]), m.DOWN)
  local dt_label = brace:get_text('$dt$')
  local example_text = m.TexText('For example, \\\\', '$dt$', '$=0.25$', { arg_separator = ' ' })
  example_text:to_corner(m.UR)
  example_text:set_color_by_tex('dt', m.YELLOW)
  scene:play(m.ReplacementTransform(p.rects, target_rects, { run_time = 2, lag_ratio = 0.5 }))
  scene:wait()
  scene:play(m.Create(ticks), m.FadeOut(p.axes.x_axis.numbers))
  scene:play(m.GrowFromCenter(brace), m.Write(dt_label))
  scene:wait()
  scene:play(m.FadeIn(m.VGroup(example_text[1], example_text[3]), { run_time = 2, lag_ratio = 0.5 }),
    m.ReplacementTransform(dt_label:copy(), example_text[2]))
  scene:wait()
  p.rects, p.ticks, p.dt_brace, p.dt_label, p.dt_example_text = target_rects, ticks, brace, dt_label, example_text
end

-- show_specific_rectangle, in three stretches around the cuts.

function P.show_specific_rectangle_1(scene)
  local rects = p.rects
  local rect = rects[5]:copy()
  local rect_top = m.Line(rect:get_corner(m.UL), rect:get_corner(m.UR), { color = V.VELOCITY_COLOR })
  local t_vals = { 1, 1.25 }
  local t_labels = m.VGroup()
  for i, t in ipairs(t_vals) do
    local vect = i == 1 and m.LEFT or m.RIGHT
    local label = m.Tex('t=' .. tostring(t)):scale(0.7)
    label:next_to(rect, m.DOWN)
    label:shift(vect * 1.5)
    label:add(m.Arrow(label:get_critical_point(vect * -1), rect:get_corner(m.DOWN + vect),
      { buff = m.SMALL_BUFF, tip_length = 0.15, color = m.WHITE }))
    t_labels:add(label)
  end
  local v_lines, h_lines, height_labels = m.VGroup(), m.VGroup(), m.VGroup()
  for _, t in ipairs(t_vals) do
    local v_line = p.axes:get_vertical_line_to_graph(t, p.v_graph, { color = m.YELLOW, stroke_width = 2 })
    local y_axis_point = m.vec(p.axes.graph_origin[1], v_line:get_end()[2], 0)
    local h_line = m.DashedLine(v_line:get_end(), y_axis_point)
    local label = m.Tex(string.format('%.1f', V.v_func(t))):scale(0.5)
    label:next_to(h_line, m.LEFT, m.SMALL_BUFF)
    v_lines:add(v_line)
    h_lines:add(h_line)
    height_labels:add(label)
  end
  local circle = m.Circle({ radius = 0.25, color = m.WHITE }):move_to(rect:get_top())

  scene:play(rects:animate():set_fill(nil, 0.25))
  scene:add(rect)
  scene:wait()
  for i = 1, 2 do scene:play(m.FadeIn(t_labels[i])) end
  scene:wait()
  for i = 1, 2 do
    scene:play(m.Create(v_lines[i]))
    scene:play(m.Create(h_lines[i]))
    scene:play(m.Write(height_labels[i], { run_time = 1 }))
    scene:wait()
  end
  scene:wait()
  local t_label_copy = t_labels[1]:copy()
  scene:play(t_label_copy:animate():scale(1 / 0.7):next_to(p.v_graph_label, m.DL, 0))
  scene:wait()
  scene:play(m.FadeOut(t_label_copy))
  scene:wait()
  p.rect, p.rect_top, p.circle, p.t_labels = rect, rect_top, circle, t_labels
  p.v_lines, p.h_lines, p.height_labels = v_lines, h_lines, height_labels
end

function P.show_specific_rectangle_2(scene)
  local rect = p.rect
  scene:play(m.Create(p.circle))
  scene:play(m.Create(p.rect_top))
  scene:play(m.FadeOut(p.circle))
  rect:add(p.rect_top)
  scene:wait()
  for _ = 1, 2 do
    scene:play(rect:animate({ run_time = 4, rate_func = m.there_and_back })
      :stretch_to_fit_height(p.v_lines[2]:get_height()):move_to(rect:get_bottom(), m.DOWN))
    scene:add(p.v_lines)
  end
end

function P.show_specific_rectangle_3(scene)
  local rect = p.rect
  scene:play(m.FadeOut(p.v_lines[2]), m.FadeOut(p.h_lines[2]), m.FadeOut(p.height_labels[2]))
  scene:play(p.v_lines[1]:animate({ rate_func = m.there_and_back }):set_color(m.RED))
  scene:wait()
  local area = m.TexText('7$\\frac{\\text{m}}{\\text{s}}$', '$\\times$', '0.25s', '=', '1.75m', { arg_separator = ' ' })
  area:next_to(rect, m.RIGHT, m.LARGE_BUFF)
  local arrow = m.Arrow(area:get_left(), rect:get_center(), { buff = 0, color = m.WHITE })
  area:shift(m.RIGHT * m.SMALL_BUFF)
  scene:play(m.Write(area), m.Create(arrow))
  scene:wait(2)
  scene:play(m.FadeOut(area), m.FadeOut(arrow), m.FadeOut(p.v_lines[1]), m.FadeOut(p.h_lines[1]),
    m.FadeOut(p.height_labels[1]), m.FadeOut(rect), m.FadeOut(p.t_labels))
end

function P.show_v_dt_for_all_rectangles(scene)
  local dt_brace_group = m.VGroup(p.dt_brace, p.dt_label)
  local last_rect, last_brace, last_v_t
  for i = 11, 20 do
    local rect = p.rects[i]
    local brace = m.Brace(rect, m.LEFT)
    local v_t = m.Tex('v(t)'):next_to(brace, m.LEFT, m.SMALL_BUFF)
    local anims = { rect:animate():set_fill(nil, 1), dt_brace_group:animate():next_to(rect, m.DOWN, m.SMALL_BUFF) }
    if last_rect then
      anims[#anims + 1] = last_rect:animate():set_fill(nil, 0.25)
      anims[#anims + 1] = m.ReplacementTransform(last_brace, brace)
      anims[#anims + 1] = m.ReplacementTransform(last_v_t, v_t)
    else
      anims[#anims + 1] = m.GrowFromCenter(brace)
      anims[#anims + 1] = m.Write(v_t)
    end
    scene:play(unpack(anims))
    scene:wait()
    last_rect, last_brace, last_v_t = rect, brace, v_t
  end
  p.v_t, p.v_t_brace = last_v_t, last_brace
end

function P.write_integral_symbol(scene)
  local integral = m.Tex('\\int', '^8', '_0', 'v(t)', '\\,dt')
  integral:to_corner(m.UR)
  local int_part = integral[1]
  local bounds = { integral[3], integral[2] }
  local sum_word = m.TexText("``Sum''")
  sum_word:next_to(integral, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local int_copy = int_part:copy()
  local int_symbol = m.Tex('\\int'):replace(sum_word, 2)
  int_symbol:move_to(sum_word)

  scene:play(m.FadeOut(p.dt_example_text))
  scene:play(m.Write(int_part))
  scene:wait()
  scene:play(m.Transform(int_copy, int_symbol))
  scene:play(m.ReplacementTransform(int_copy, sum_word))
  scene:wait()
  for _, bound in ipairs(bounds) do scene:play(m.Write(bound)) end
  scene:wait()
  for k, bound in ipairs(bounds) do
    local bound_copy = bound:copy()
    local point = p.axes:c2p(k == 1 and 0 or 8, 0)
    scene:play(bound_copy:animate():scale(1.5):next_to(point, m.DOWN, m.MED_LARGE_BUFF))
  end
  scene:play(m.ApplyWave(p.ticks, { direction = m.UP }))
  scene:wait()
  for _, pair in ipairs({ { p.v_t, integral[4] }, { p.dt_label, integral[5] } }) do
    scene:play(m.ReplacementTransform(pair[1]:copy():set_color(m.YELLOW), pair[2], { run_time = 2 }))
  end
  scene:wait()
  p.integral, p.sum_word = integral, sum_word
end

--- Each rectangle in turn rises a little and lights up (`run_time`).
local function wave_rects(rects, run_time, shift)
  local anims = {}
  local n = rects:len()
  for i, rect in ipairs(rects.submobjects) do
    local alpha = 0.8 * (i - 1) / math.max(n - 1, 1)
    anims[#anims + 1] = rect:animate({ run_time = run_time, rate_func = m.squish_rate_func(m.there_and_back, alpha, alpha + 0.2) })
      :shift(m.UP * (shift or 0.2)):set_fill(nil, 1)
  end
  return anims
end
P.wave_rects = wave_rects

function P.roles_of_dt(scene)
  local rects, next_rects = p.rects, p.rect_list[4]
  local morty = m.Mortimer({ height = 2 })
  morty:to_corner(m.DL)
  local int_dt = p.integral[5]
  local dt_copy = int_dt:copy()
  scene:play(m.FadeIn(morty))
  scene:play(morty:animate():change_mode('raise_right_hand'):look(m.UR),
    dt_copy:animate():next_to(morty:get_corner(m.UR), m.UP):set_color(m.YELLOW))
  scene:play(m.Blink(morty))
  scene:play(m.ReplacementTransform(dt_copy:copy(), int_dt, { run_time = 2 }), morty:animate():look_at(int_dt))
  scene:wait(2)
  scene:play(m.ReplacementTransform(dt_copy:copy(), p.dt_label), morty:animate():look_at(p.dt_label))
  local bumps = {}
  local n = p.ticks:len()
  for i, tick in ipairs(p.ticks.submobjects) do
    local alpha = 0.8 * (i - 1) / (n - 1)
    bumps[#bumps + 1] = tick:animate({ run_time = 2, rate_func = m.squish_rate_func(m.there_and_back, alpha, alpha + 0.2) })
      :shift(m.UP * (tick:get_height() / 2))
  end
  scene:play(unpack(bumps))
  scene:wait()
  -- Shrink dt just a bit
  scene:play(morty:animate():change_mode('pondering'), rects:animate():set_fill(nil, 0.75),
    m.FadeOut(dt_copy), m.FadeOut(p.v_t), m.FadeOut(p.v_t_brace))
  local half_brace = p.dt_brace:copy():stretch(0.5, 1):move_to(p.dt_brace, m.LEFT)
  p.rects = V.refine(scene, rects, next_rects, { added_anims = {
    m.Transform(p.dt_brace, half_brace),
    m.Transform(p.ticks, P.get_ticks(next_rects), { run_time = 2, lag_ratio = 0.5 }),
  } })
  scene:wait()
  scene:play(m.Blink(morty))
  local anims = wave_rects(p.rects, 2)
  anims[#anims + 1] = morty:animate():change_mode('thinking')
  scene:play(unpack(anims))
  scene:wait()
  p.morty = morty
end

function P.what_does_sum_approach(scene)
  local morty = p.morty
  local cross = m.Tex('\\times'):set_color(m.RED)
  cross:replace(p.sum_word, nil, true)
  local brace = m.Brace(p.integral, m.DOWN)
  local dt_to_0 = brace:get_text('$dt \\to 0$')
  local distance_words = m.TexText('Area', '= Distance traveled', { arg_separator = ' ' })
  distance_words:next_to(p.rects, m.UP)
  local arrow = m.Arrow(distance_words[1]:get_bottom(), p.rects:get_center(), { color = m.WHITE })
  local staging = m.TeacherStudents(scene)
  staging:says(morty, 'Why not $\\Sigma$?', { target_mode = 'sassy' })
  scene:play(m.Blink(morty))
  scene:wait()
  scene:play(m.Write(cross))
  scene:wait()
  staging:remove_bubbles()
  scene:play(m.FadeOut(cross), m.FadeOut(p.sum_word), m.FadeOut(p.ticks), m.FadeOut(p.dt_brace),
    m.FadeOut(p.dt_label))
  scene:play(m.FadeIn(brace), m.FadeIn(dt_to_0))
  for k = 5, #p.rect_list do
    p.rects = V.refine(scene, p.rects, p.rect_list[k], { added_anims = { morty:animate():look_at(p.rects) } })
    scene:wait()
  end
  scene:play(m.Write(distance_words), m.Create(arrow), morty:animate():change('pondering', distance_words))
  scene:wait()
  scene:play(m.Blink(morty))
  scene:wait()
  p.area_arrow = arrow
end

function P.label_integral(scene)
  local words = m.TexText("``Integral of $v(t)$''")
  words:to_edge(m.UP)
  local arrow = m.Arrow(words:get_right(), p.integral:get_left(), { color = m.YELLOW_C })
  scene:play(m.Indicate(p.integral))
  scene:play(m.Write(words, { run_time = 2 }))
  scene:play(m.Create(arrow))
  scene:wait()
  local anims = wave_rects(p.rects, 3)
  anims[#anims + 1] = p.morty:animate():change('happy', p.rects)
  scene:play(unpack(anims))
  scene:wait()
end

return P
