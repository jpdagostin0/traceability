-- OneOverX: 1/x as x^-1 and the power rule's answer, then geometry: a
-- puddle of area 1 with width x and height 1/x, the graph of 1/x traced by
-- its corner, and a nudge dx: the area gained on the right equals the area
-- lost off the top. Includes the cutaway AskRecipriocalQuestion. A
-- PiCreatureScene and GraphScene.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local X_RADIUS = m.FRAME_WIDTH / 2

local CONFIG = {
  unit_length = 3.0,
  graph_origin = m.LEFT * (X_RADIUS - m.LARGE_BUFF) + m.DOWN * 2,
  rectangle_color_kwargs = { fill_color = m.BLUE, fill_opacity = 0.5, stroke_width = 1, stroke_color = m.WHITE },
  x_axis_width = 9, y_axis_height = 10,
  morty_scale_val = 0.8, area_label_scale_factor = 0.75,
  dx = 0.1, start_x_value = 1.3, dx_color = m.GREEN, df_color = m.RED,
}

local c = CONFIG

local function get_rectangle(x)
  local y = x ~= 0 and 1 / x or 100
  local o = { width = x * c.unit_length, height = y * c.unit_length }
  for k, v in pairs(c.rectangle_color_kwargs) do o[k] = v end
  local rectangle = m.Rectangle(o)
  rectangle:move_to(c.graph_origin, m.DL)
  return rectangle
end

--- The rectangle of width `x`, its braces, labels and "Area = 1", as a
--- group with fields (GraphScene's get_rectangle_group).
local function get_rectangle_group(x, x_label, one_over_x_label)
  x_label, one_over_x_label = x_label or 'x', one_over_x_label or '\\frac{1}{x}'
  local g = m.VGroup()
  g.x_val = x
  g.rectangle = get_rectangle(x)
  g.x_brace, g.recip_brace = m.Brace(g.rectangle, m.UP), m.Brace(g.rectangle, m.RIGHT)
  g.x_label = m.TexText('$' .. x_label .. '$'):next_to(g.x_brace, m.UP, m.SMALL_BUFF)
  g.recip_label = m.TexText('$' .. one_over_x_label .. '$'):next_to(g.recip_brace, m.RIGHT, m.SMALL_BUFF)
  g.labels = m.VGroup(g.x_label, g.recip_label)
  local area_label = m.TexText('Area = 1')
  area_label:scale(c.area_label_scale_factor)
  local max_width = math.max(g.rectangle:get_width() - 2 * m.SMALL_BUFF, 0)
  if area_label:get_width() > max_width then area_label:set_width(math.max(max_width, 1e-3)) end
  area_label:move_to(g.rectangle)
  g.area_label = area_label
  g:add(g.rectangle, g.x_brace, g.recip_brace, g.labels, g.area_label)
  return g
end

--- The group stretching to width `target_x` (3 seconds by default), its
--- labels changing to `labels` halfway.
local function change_rectangle_group(scene, rect_group, target_x, labels, added_anims, run_time)
  labels = labels or {}
  local start_x = rect_group.x_val
  local anims = { m.UpdateFromAlphaFunc(rect_group, function(group, alpha)
    local x = start_x + (target_x - start_x) * alpha
    local new = get_rectangle_group(x, labels[1], labels[2])
    if alpha < 0.5 then
      local old = get_rectangle_group(x, rect_group.label_texs and rect_group.label_texs[1],
        rect_group.label_texs and rect_group.label_texs[2])
      new.x_label:become(old.x_label)
      new.recip_label:become(old.recip_label)
    end
    group:become(new)
  end, { run_time = run_time or 3 }) }
  for _, a in ipairs(added_anims or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
  rect_group.x_val = target_x
  rect_group.label_texs = labels
end

--- AskRecipriocalQuestion: (what number?) times x = 1.
local function ask_reciprocal_question(scene)
  local tex = m.Tex('(\\text{What number?})', '\\cdot x = 1')
  local arrow = m.Arrow(m.DL, m.UR, { color = m.YELLOW })
  arrow:move_to(tex[1]:get_top(), m.DL)
  scene:play(m.Write(tex))
  scene:play(m.Create(arrow))
  scene:wait()
end

return function(scene)
  scene:section('One over x', { source = 607 })
  scene:clear()
  local s = m.PiCreatureScene(scene)
  local pi = s.pi_creature
  pi:scale(c.morty_scale_val, { about_point = pi:get_corner(m.DR) })
  scene:add(pi)
  local axes = m.GraphAxes({
    x_min = 0, x_max = c.x_axis_width / c.unit_length, x_axis_width = c.x_axis_width,
    y_min = 0, y_max = c.y_axis_height / c.unit_length, y_axis_height = c.y_axis_height,
    x_tick_frequency = 0.5, y_tick_frequency = 0.5, x_labeled_nums = { 0, 1, 2, 3 }, y_labeled_nums = { 1 },
    x_axis_label = '', y_axis_label = '', graph_origin = c.graph_origin,
  })

  -- introduce_function
  local func = m.Tex('f(x) = ', '\\frac{1}{x}')
  func:to_edge(m.UP)
  local recip_copy = m.Tex('\\frac{1}{x}'):move_to(func[2])
  scene:play(m.Write(func), pi:animate():change_mode('pondering'))
  scene:wait()
  scene:play(recip_copy:animate():next_to(pi, m.UL), pi:animate():change_mode('raise_right_hand'))
  local x_to_neg_one = m.Tex('x', '^{-1}'):move_to(recip_copy)
  local neg_two = m.Tex('^{-2}'):move_to(x_to_neg_one[2])
  local x_to_neg_two = m.Tex('x', '^{-2}'):move_to(recip_copy)
  scene:play(m.ReplacementTransform(recip_copy, x_to_neg_one))
  scene:wait()
  local neg_one_front = m.Tex('-1'):scale(1.5)
  neg_one_front:next_to(x_to_neg_one[1], m.LEFT, m.SMALL_BUFF, m.DOWN)
  scene:play(m.ReplacementTransform(x_to_neg_one[2], neg_one_front, { rate_func = m.running_start, path_arc = math.pi }))
  scene:play(m.FadeIn(x_to_neg_two[2]))
  scene:wait()
  s:say('More geometry!', { target_mode = 'hooray', run_time = 2, added_anims = {
    m.FadeOut(m.VGroup(x_to_neg_one[1], neg_one_front, x_to_neg_two[2])) } })
  scene:wait()
  s:remove_bubble()

  scene:section('What number times x is 1?', { source = 634 })
  C.cutaway(scene, ask_reciprocal_question)

  -- introduce_puddle
  scene:section('A puddle of area 1', { source = 640 })
  local rect_group = get_rectangle_group(c.start_x_value)
  scene:play(m.DrawBorderThenFill(rect_group.rectangle), m.Write(rect_group.area_label),
    pi:animate():change_mode('thinking'))
  scene:play(m.GrowFromCenter(rect_group.x_brace), m.Write(rect_group.x_label))
  scene:wait()
  scene:play(m.GrowFromCenter(rect_group.recip_brace), m.Write(rect_group.recip_label))
  scene:add(rect_group)
  scene:play(m.Write(axes))
  scene:add(rect_group)
  scene:wait()
  for _, d in ipairs({ 2, 3 }) do
    change_rectangle_group(scene, rect_group, d, { tostring(d), string.format('\\frac{1}{%d}', d) }, nil, 2)
    scene:wait()
  end
  change_rectangle_group(scene, rect_group, 3)
  scene:wait()

  -- introduce_graph
  scene:section('The graph of 1 over x', { source = 667 })
  local y_max = c.y_axis_height / c.unit_length
  local x_max = c.x_axis_width / c.unit_length
  local graph = axes:plot_parametric_curve(function(t)
    local x = x_max - (x_max - 1 / y_max) * t
    return { x, 1 / x, 0 }
  end, { t_range = { 0, 1 }, samples = 200, color = m.BLUE })
  graph.underlying_function = function(x) return 1 / x end
  -- The rectangle's corner rides the graph down to x = 0.01; the corner
  -- leaves the screen, as in the video.
  change_rectangle_group(scene, rect_group, 0.01, nil, { m.Create(graph, { run_time = 5 }) }, 5)
  s:change_mode('happy')
  change_rectangle_group(scene, rect_group, c.start_x_value)
  scene:wait()

  -- perform_nudge
  scene:section('Nudge x by dx', { source = 686 })
  local rect_copy = rect_group.rectangle:copy()
  rect_copy:set_fill(nil, 0)
  local new_rect = get_rectangle(c.start_x_value + c.dx)
  local recip_brace, recip_label = rect_group.recip_brace, rect_group.recip_label
  recip_brace:generate_target()
  recip_brace.target:next_to(new_rect, m.RIGHT, m.SMALL_BUFF, m.DOWN)
  recip_label:generate_target()
  recip_label.target:next_to(recip_brace.target, m.RIGHT)
  local function dashed(len, direction, color, corner, rect)
    return m.DashedLine(m.ORIGIN, direction * len, { color = color, stroke_width = 2 }):move_to(rect:get_corner(corner),
      direction == m.RIGHT and m.LEFT or m.DOWN)
  end
  local h_lines = m.VGroup(
    dashed(rect_copy:get_width() + m.LARGE_BUFF, m.RIGHT, c.df_color, m.UL, rect_group.rectangle),
    dashed(rect_copy:get_width() + m.LARGE_BUFF, m.RIGHT, c.df_color, m.UL, new_rect))
  local v_lines = m.VGroup(
    dashed(rect_copy:get_height() + m.MED_LARGE_BUFF, m.UP, c.dx_color, m.DR, rect_group.rectangle),
    dashed(rect_copy:get_height() + m.MED_LARGE_BUFF, m.UP, c.dx_color, m.DR, new_rect))
  local dx_brace = m.Brace(v_lines, m.UP)
  local dx_brace_group = m.VGroup(dx_brace, m.TexText('$dx$'):next_to(dx_brace, m.UP, m.SMALL_BUFF))
  local df_brace = m.Brace(h_lines, m.RIGHT)
  local df_label = m.TexText('$d\\left(\\frac{1}{x}\\right)$'):next_to(df_brace, m.RIGHT, m.SMALL_BUFF)
  local df_brace_group = m.VGroup(df_brace, df_label)
  local negative = m.TexText('Negative'):set_color(m.RED)
  negative:next_to(df_label, m.UR)
  negative:shift(m.RIGHT)
  local negative_arrow = m.Arrow(negative:get_left(), df_label:get_corner(m.UR), { color = m.RED })

  local function between(p, q, color)
    local r = m.Rectangle({ width = math.max(math.abs(p[1] - q[1]), 1e-3), height = math.max(math.abs(p[2] - q[2]), 1e-3),
      fill_opacity = 1, fill_color = color, stroke_width = 0 })
    r:move_to((p + q) / 2)
    return r
  end
  local area_gained = between(new_rect:get_corner(m.UR), rect_copy:get_corner(m.DR), c.dx_color)
  local area_lost = between(new_rect:get_corner(m.UL), rect_copy:get_corner(m.UR), c.df_color)
  local area_gained_label = m.TexText('Area gained'):scale(0.75)
  area_gained_label:next_to(rect_copy:get_corner(m.DR), m.UL, m.SMALL_BUFF)
  local area_gained_arrow = m.Arrow(area_gained_label:get_top(), area_gained:get_center(), { buff = 0, color = m.WHITE })
  local area_lost_label = m.TexText('Area lost'):scale(0.75)
  area_lost_label:next_to(rect_copy:get_left(), m.RIGHT)
  local area_lost_arrow = m.Arrow(area_lost_label:get_top(), area_lost:get_center(), { buff = 0, color = m.WHITE })
  local question = m.Tex('\\frac{d(1/x)}{dx} = ???')
  question:next_to(pi:get_corner(m.UL), m.UP, m.MED_SMALL_BUFF)

  scene:play(m.FadeOut(rect_group.area_label), m.ReplacementTransform(rect_copy, new_rect),
    m.MoveToTarget(recip_brace), m.MoveToTarget(recip_label), pi:animate():change_mode('pondering'))
  scene:play(m.GrowFromCenter(dx_brace_group), m.Create(v_lines[1]), m.Create(v_lines[2]))
  scene:wait()
  scene:play(m.GrowFromCenter(df_brace_group), m.Create(h_lines[1]), m.Create(h_lines[2]))
  s:change_mode('confused')
  scene:wait()
  scene:section('Area gained, area lost', { source = 701 })
  scene:play(m.FadeIn(area_gained), m.Write(area_gained_label, { run_time = 2 }), m.Create(area_gained_arrow))
  scene:wait()
  scene:play(m.FadeIn(area_lost), m.Write(area_lost_label, { run_time = 2 }), m.Create(area_lost_arrow))
  scene:wait()
  scene:section('A negative change', { source = 716 })
  scene:play(m.Write(negative), m.Create(negative_arrow))
  scene:wait()
  scene:section('Pause and ponder', { source = 723 })
  scene:play(m.Write(question), pi:animate():change_mode('raise_right_hand'))
  scene:wait(2)
end
