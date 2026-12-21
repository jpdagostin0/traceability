-- IntroduceProductAsArea (a ReconfigurableScene) as a helper: its CONFIG as
-- defaults and one function per method, taking a state table, so
-- ConstantMultiplicationFigure and the video's return to the box can reuse
-- it. f(x) = sin(x) x^2 is the area of a box whose width is sin(x) and
-- height x^2; nudging x by dx adds a strip at the bottom, sin(x) d(x^2), one
-- on the right, x^2 d(sin(x)), and a corner too small to matter.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local P = {}

P.CONFIG = {
  top_func = math.sin,
  top_func_label = '\\sin(x)',
  top_func_nudge_label = 'd(\\sin(x))',
  top_func_derivative = '\\cos(x)',
  side_func = function(x) return x * x end,
  side_func_label = 'x^2',
  side_func_nudge_label = 'd(x^2)',
  side_func_derivative = '2x',
  x_unit_to_space_unit = 3,
  box_kwargs = { fill_color = m.YELLOW, fill_opacity = 0.75, stroke_width = 1 },
  df_box_kwargs = { fill_color = m.GREEN, fill_opacity = 0.75, stroke_width = 0 },
  box_corner_location = m.LEFT * 6 + m.UP * 2.5,
  slider_center = m.RIGHT * 3.5 + m.DOWN * 2,
  slider_width = 6,
  slider_x_max = 3,
  x_slider_handle_height = 0.25,
  slider_handle_color = m.BLUE,
  default_x = 0.75,
  dx = 0.1,
  tiny_dx = 0.01,
}

--- A state table with `opts` over the CONFIG.
function P.new(scene, opts)
  local s = { scene = scene }
  for k, v in pairs(P.CONFIG) do s[k] = v end
  for k, v in pairs(opts or {}) do s[k] = v end
  return s
end

local function lerp(a, b, t) return a + (b - a) * t end

function P.get_box(s, x)
  local box = m.Rectangle({
    width = math.max(1e-3, s.x_unit_to_space_unit * s.top_func(x)),
    height = math.max(1e-3, s.x_unit_to_space_unit * s.side_func(x)),
    color = m.WHITE, fill_color = s.box_kwargs.fill_color, fill_opacity = s.box_kwargs.fill_opacity,
    stroke_width = s.box_kwargs.stroke_width,
  })
  box:move_to(s.box_corner_location, m.UL)
  return box
end

function P.get_box_labels(s, box)
  local result = m.VGroup()
  for _, entry in ipairs({ { s.top_func_label, m.UP }, { s.side_func_label, m.RIGHT } }) do
    local brace = m.Brace(box, entry[2])
    local label = m.Tex(entry[1])
    label:next_to(brace, entry[2], m.SMALL_BUFF)
    result:add(m.VGroup(brace, label))
  end
  return result
end

function P.get_box_label_group(s, x)
  local box = P.get_box(s, x)
  return m.VGroup(box, P.get_box_labels(s, box))
end

local function slider_handle(s, line, x)
  local triangle = m.RegularPolygon(3, { start_angle = math.pi / 2, fill_color = s.slider_handle_color,
    fill_opacity = 0.8, stroke_width = 0 })
  triangle:set_height(s.x_slider_handle_height)
  triangle:move_to(line:number_to_point(x), m.UP)
  local x_mob = m.Tex('x')
  x_mob:next_to(triangle, m.DOWN, m.SMALL_BUFF)
  return triangle, x_mob
end

function P.get_x_slider(s, x)
  local line = m.NumberLine({ x_range = { 0, s.slider_x_max, 0.25 }, length = s.slider_width, color = m.GREY })
  local numbers = {}
  for k = 0, s.slider_x_max do numbers[#numbers + 1] = k end
  line:add_numbers(numbers, { direction = m.UP, buff = m.SMALL_BUFF, include_zero = true, font_size = 36 })
  for _, number in ipairs(line.numbers.submobjects) do number:add_background_rectangle() end
  line:move_to(s.slider_center)
  local triangle, x_mob = slider_handle(s, line, x)
  local result = m.VGroup(line, triangle, x_mob)
  result.x_val = x
  return result
end

--- Moves x to `target_x` over `opts.run_time` (2): the box, its labels and
--- the slider's handle follow. `opts.added_anims` play along.
function P.animate_x_change(s, target_x, opts)
  opts = opts or {}
  local scene = s.scene
  local box_label_group = opts.box_label_group or s.box_label_group
  local x_slider = opts.x_slider or s.x_slider
  local start_x = x_slider.x_val
  local line = x_slider[1]
  local anims = {
    m.UpdateFromAlphaFunc(box_label_group, function(c, alpha)
      c:become(P.get_box_label_group(s, lerp(start_x, target_x, alpha)))
    end),
    m.UpdateFromAlphaFunc(m.VGroup(x_slider[2], x_slider[3]), function(c, alpha)
      local triangle, x_mob = slider_handle(s, line, lerp(start_x, target_x, alpha))
      c[1]:become(triangle)
      c[2]:become(x_mob)
    end),
  }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 2, rate_func = opts.rate_func }
  scene:play(unpack(anims))
  if not (opts.rate_func and math.abs(opts.rate_func(1)) < 1e-9) then x_slider.x_val = target_x end
end

function P.get_nudge_label_group(s)
  local line = s.x_slider[1]
  local dx_line = m.Line(line:number_to_point(s.x_slider.x_val), line:number_to_point(s.x_slider.x_val + s.dx))
  dx_line:set_stroke(s.df_box_kwargs.fill_color, 6)
  local brace = m.Brace(dx_line, m.UP)
  brace:stretch_to_fit_height(0.2)
  brace:next_to(dx_line, m.UP, m.SMALL_BUFF)
  brace:set_stroke(nil, 1)
  local dx = m.Tex('dx')
  dx:scale(0.7)
  dx:next_to(brace, m.UP, m.SMALL_BUFF)
  dx:set_color(s.df_box_kwargs.fill_color)
  return m.VGroup(dx_line, brace, dx)
end

--- The bottom, corner and right strips a nudge of `s.dx` adds to the box.
function P.get_df_boxes(s)
  local box = s.box_label_group[1]
  local alt_box = P.get_box(s, s.x_slider.x_val + s.dx)
  local h, w = box:get_height(), box:get_width()
  local dh, dw = alt_box:get_height() - h, alt_box:get_width() - w
  local df_boxes = m.VGroup()
  for _, entry in ipairs({ { dh, w, m.DOWN }, { dh, dw, m.DR }, { h, dw, m.RIGHT } }) do
    df_boxes:add(m.Rectangle({ height = math.max(1e-3, entry[1]), width = math.max(1e-3, entry[2]),
      fill_color = s.df_box_kwargs.fill_color, color = s.df_box_kwargs.fill_color,
      fill_opacity = s.df_box_kwargs.fill_opacity, stroke_width = s.df_box_kwargs.stroke_width,
    }):next_to(box, entry[3], 0))
  end
  return df_boxes
end

function P.get_df_box_labels(s, df_boxes)
  local corner_box, right_box = df_boxes[2], df_boxes[3]
  local result = m.VGroup()
  for _, entry in ipairs({
    { right_box, m.UP, s.top_func_nudge_label, m.LEFT },
    { corner_box, m.RIGHT, s.side_func_nudge_label, m.ORIGIN },
  }) do
    local brace = m.Brace(entry[1], entry[2])
    local label = m.Tex(entry[3] ~= '' and entry[3] or '\\,')
    label:next_to(brace, entry[2], m.SMALL_BUFF, entry[4])
    label:set_color(df_boxes[1]:get_color())
    result:add(m.VGroup(brace, label))
  end
  return result
end

--- The strips as nudge_x leaves them: spaced out from the box's corner,
--- with the side label pushed right past them.
local function placed_df_boxes(s)
  local df_boxes = P.get_df_boxes(s)
  df_boxes:space_out_submobjects(1.1)
  df_boxes:move_to(s.box_label_group[1], m.UL)
  return df_boxes
end

function P.introduce_box(s)
  local scene = s.scene
  s.box_label_group = P.get_box_label_group(s, s.default_x)
  s.x_slider = P.get_x_slider(s, s.default_x)
  local box, labels = s.box_label_group[1], s.box_label_group[2]
  scene:play(m.Write(labels))
  scene:play(m.DrawBorderThenFill(box))
  scene:add(s.box_label_group)
  scene:wait()
  for _, mob in ipairs(s.x_slider.submobjects) do
    scene:play(m.Write(mob, { run_time = 1 }))
  end
  scene:add(s.x_slider)
  scene:wait()
  for _, new_x in ipairs({ 0.5, 2, s.default_x }) do P.animate_x_change(s, new_x, { run_time = 2 }) end
  scene:wait()
end

function P.talk_though_sine(s)
  local scene = s.scene
  local x_axis = s.x_slider[1]
  local scale_factor = s.x_slider[1]:get_width() / s.slider_x_max
  local graph = m.FunctionGraph(math.sin, { x_range = { 0, math.pi }, color = m.BLUE })
  graph:scale(scale_factor)
  graph:move_to(x_axis:number_to_point(0), m.DL)
  local label = m.Tex('\\sin(x)', { color = m.BLUE }):next_to(graph, m.UP)
  local y_axis = m.Line(x_axis:number_to_point(0), x_axis:number_to_point(s.slider_x_max), { color = m.GREY, stroke_width = 2 })
  local function v_line_at(x)
    local v_line = m.Line(m.ORIGIN, m.UP, { color = m.WHITE, stroke_width = 2 })
    v_line:set_height(math.max(1e-3, math.sin(x) * scale_factor), true)
    v_line:move_to(x_axis:number_to_point(x), m.DOWN)
    return v_line
  end
  local v_line = v_line_at(s.x_slider.x_val)

  scene:play(m.Rotate(y_axis, math.pi / 2, { about_point = y_axis:get_left() }))
  scene:play(m.Create(graph), m.Write(label, { run_time = 1 }))
  scene:play(m.Create(v_line))
  for k, x in ipairs({ 0.25, math.pi / 2, 3, s.default_x }) do
    local start = s.x_slider.x_val
    P.animate_x_change(s, x, { run_time = ({ 2, 4, 4, 2 })[k], added_anims = {
      m.UpdateFromAlphaFunc(v_line, function(c, alpha) c:become(v_line_at(lerp(start, x, alpha))) end),
    } })
    scene:wait()
  end
  scene:play(m.FadeOut(y_axis), m.FadeOut(graph), m.FadeOut(label), m.FadeOut(v_line))
  scene:wait()
  for _, x in ipairs({ 1, 0.5, s.default_x }) do P.animate_x_change(s, x) end
  scene:wait()
end

function P.define_f_of_x(s)
  local scene = s.scene
  local f_def = m.Tex('f(x)', '=', s.top_func_label, s.side_func_label, '=', '\\text{Area}')
  f_def:to_corner(m.UR)
  f_def[6]:set_color(s.box_kwargs.fill_color)
  scene:play(m.Write(m.VGroup(f_def[1], f_def[2], f_def[3], f_def[4], f_def[5])))
  scene:play(m.ReplacementTransform(s.box_label_group[1]:copy():set_fill(nil, 0), f_def[6], { run_time = 1.5 }))
  scene:wait()
  s.f_def = f_def
end

function P.nudge_x(s)
  local scene = s.scene
  local labels = s.box_label_group[2]
  local nudge_label_group = P.get_nudge_label_group(s)
  local original_dx = s.dx
  s.dx = s.tiny_dx
  local thin_df_boxes = P.get_df_boxes(s)
  s.dx = original_dx
  local df_boxes = P.get_df_boxes(s)
  local right_box = df_boxes[3]

  scene:play(m.FocusOn(nudge_label_group))
  scene:play(m.GrowFromCenter(nudge_label_group[1]), m.GrowFromCenter(nudge_label_group[2]),
    m.GrowFromCenter(nudge_label_group[3]))
  P.animate_x_change(s, s.default_x + s.dx, { rate_func = m.there_and_back, run_time = 2 })
  scene:wait()
  scene:play(m.ReplacementTransform(thin_df_boxes, df_boxes), labels[2]:animate():shift(m.RIGHT * right_box:get_width()))
  local target = placed_df_boxes(s)
  scene:play(m.Transform(df_boxes, target))
  scene:wait()
  s.df_boxes = df_boxes
  s.df_box_labels = P.get_df_box_labels(s, df_boxes)
  s.nudge_label_group = nudge_label_group
  s.x_slider:add(nudge_label_group)
end

local function set_color_boxes_and_label(s, boxes, label)
  local scene = s.scene
  boxes:save_state()
  label:save_state()
  scene:play(m.GrowFromCenter(label))
  scene:play(boxes:animate():set_color(m.RED), label:animate():set_color(m.RED))
  scene:play(label[2]:animate({ rate_func = m.there_and_back }):scale(1.1))
  scene:play(m.Restore(boxes), m.Restore(label))
  scene:wait()
end

local function full_box_parts(s)
  local box, labels = s.box_label_group[1], s.box_label_group[2]
  return { box, s.df_boxes[1], s.df_boxes[2], s.df_boxes[3], labels[1], labels[2], s.df_box_labels[1], s.df_box_labels[2] }
end

local function faders_except(s, keep)
  local faders = m.VGroup()
  for _, mob in ipairs(full_box_parts(s)) do
    local kept = false
    for _, k in ipairs(keep) do if k == mob then kept = true end end
    if not kept then faders:add(mob) end
  end
  return faders
end

function P.write_df(s)
  local scene = s.scene
  local deriv = m.Tex('df', '=', s.top_func_label, s.side_func_nudge_label, '+', s.side_func_label, s.top_func_nudge_label)
  deriv:scale(0.9)
  deriv:next_to(s.f_def, m.DOWN, m.LARGE_BUFF)
  deriv:to_edge(m.RIGHT)
  for i, part in ipairs(deriv.submobjects) do
    if (part.tex_string or ''):sub(1, 1) == 'd' then deriv[i]:set_color(s.df_box_kwargs.fill_color) end
  end
  local bottom_box_area = m.VGroup(deriv[3], deriv[4])
  local right_box_area = m.VGroup(deriv[6], deriv[7])
  local bottom_box, corner_box, right_box = s.df_boxes[1], s.df_boxes[2], s.df_boxes[3]
  local plus = m.Tex('+')
  local df_boxes_copy = m.VGroup(bottom_box:copy(), plus, right_box:copy(), plus:copy(), corner_box:copy())
  s.deriv, s.df_boxes_copy = deriv, df_boxes_copy

  scene:play(m.Write(m.VGroup(deriv[1], deriv[2])))
  local target = df_boxes_copy:copy()
  target:arrange(m.RIGHT)
  target:set_fill(nil, s.df_box_kwargs.fill_opacity)
  target:next_to(deriv[2])
  plus:set_fill(nil, 0)
  df_boxes_copy[4]:set_fill(nil, 0)
  scene:play(m.Transform(df_boxes_copy, target))
  scene:wait()

  scene:section('The nudge changes both sides', { source = 339 })
  -- set_color_right_boxes, set_color_bottom_boxes
  set_color_boxes_and_label(s, m.VGroup(s.df_boxes[2], s.df_boxes[3]), s.df_box_labels[1])
  set_color_boxes_and_label(s, m.VGroup(s.df_boxes[1], s.df_boxes[2]), s.df_box_labels[2])

  -- describe_bottom_box
  scene:section('The bottom strip, sin(x) d(x squared)', { source = 350 })
  local labels = s.box_label_group[2]
  local faders = faders_except(s, { bottom_box, labels[1], s.df_box_labels[2] })
  faders:save_state()
  scene:play(faders:animate():fade(0.8))
  scene:wait()
  scene:play(m.FocusOn(df_boxes_copy[1]))
  scene:play(m.ReplacementTransform(df_boxes_copy[1], bottom_box_area),
    m.VGroup(df_boxes_copy[2], df_boxes_copy[3], df_boxes_copy[4], df_boxes_copy[5]):animate():next_to(bottom_box_area, m.RIGHT))
  scene:wait()
  scene:play(m.Restore(faders))

  -- describe_right_box
  scene:section('The right strip, x squared d(sin(x))', { source = 361 })
  local after_plus = df_boxes_copy[2]:get_right() + m.RIGHT * m.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  right_box_area:move_to(after_plus, m.LEFT)
  faders = faders_except(s, { right_box, s.df_box_labels[1], labels[2] })
  faders:save_state()
  scene:play(faders:animate():fade(0.8))
  scene:wait()
  scene:play(m.FocusOn(df_boxes_copy[3]))
  scene:play(m.ReplacementTransform(df_boxes_copy[3], right_box_area),
    m.VGroup(df_boxes_copy[4], df_boxes_copy[5]):animate():next_to(right_box_area, m.DOWN, m.MED_SMALL_BUFF, m.RIGHT))
  scene:wait()
  scene:play(m.Restore(faders))

  scene:section('Ignore the corner', { source = 370 })
  P.ignore_corner(s)
end

--- ignore_corner, with WriteDXSquared (a separate scene in the video, a
--- red (...)(dx)^2 over this one) written beside the corner's copy.
function P.ignore_corner(s)
  local scene = s.scene
  local corner = s.df_boxes[2]
  corner:save_state()
  local corner_copy = m.VGroup(s.df_boxes_copy[4], s.df_boxes_copy[5])
  local words = m.TexText('Ignore', { color = m.RED })
  words:next_to(corner_copy, m.LEFT, m.LARGE_BUFF)
  words:shift(m.DOWN * m.MED_SMALL_BUFF)
  local arrow = m.Arrow(words:get_right(), corner_copy:get_left(), { buff = m.SMALL_BUFF, color = m.RED })
  scene:play(corner:animate():set_color(m.RED), corner_copy:animate():set_color(m.RED))
  s.corner_ignored = true
  scene:wait()
  scene:play(m.Write(words), m.Create(arrow))
  scene:wait()
  local term = m.Tex('(...)(dx)^2', { color = m.RED }):next_to(corner_copy, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.Write(term))
  scene:wait()
  scene:play(m.FadeOut(words), m.FadeOut(arrow), m.FadeOut(corner_copy), m.FadeOut(term))
  scene:wait()
end

--- The box parts (labels, strips, their labels, the nudge) for `s` with
--- `changes` over its config: ReconfigurableScene's alternative layout.
local function alt_parts(s, changes)
  local alt = {}
  for k, v in pairs(s) do alt[k] = v end
  for k, v in pairs(changes) do alt[k] = v end
  alt.box_label_group = P.get_box_label_group(alt, alt.x_slider.x_val)
  local df_boxes = P.get_df_boxes(alt)
  alt.box_label_group[2][2]:shift(m.RIGHT * df_boxes[3]:get_width())
  alt.df_boxes = placed_df_boxes(alt)
  -- ReconfigurableScene replays the alternative scene up to here, so a
  -- corner already marked to ignore stays red.
  if s.corner_ignored then alt.df_boxes[2]:set_color(m.RED) end
  alt.df_box_labels = P.get_df_box_labels(alt, alt.df_boxes)
  alt.nudge_label_group = P.get_nudge_label_group(alt)
  return alt
end

local function reconfigure(s, alt, run_time)
  s.scene:play(m.Transform(s.box_label_group, alt.box_label_group), m.Transform(s.df_boxes, alt.df_boxes),
    m.Transform(s.df_box_labels, alt.df_box_labels), m.Transform(s.nudge_label_group, alt.nudge_label_group),
    { run_time = run_time or 2 })
end

function P.show_thinner_dx(s)
  local scene = s.scene
  local original = alt_parts(s, {})
  reconfigure(s, alt_parts(s, { dx = s.tiny_dx }))
  scene:wait()
  reconfigure(s, original)
end

function P.expand_derivative(s)
  local scene = s.scene
  local expanded_deriv = m.Tex('df', '=', s.top_func_label, s.side_func_derivative, '\\,dx', '+',
    s.side_func_label, s.top_func_derivative, '\\,dx')
  local final_deriv = m.Tex('{df \\over ', 'dx}', '=', s.top_func_label, s.side_func_derivative, '+',
    s.side_func_label, s.top_func_derivative)
  local color = s.df_box_kwargs.fill_color
  for _, new_deriv in ipairs({ expanded_deriv, final_deriv }) do
    for _, part in ipairs(new_deriv.submobjects) do
      for _, sub in ipairs({ 'df', 'dx', s.top_func_derivative, s.side_func_derivative }) do
        if part.tex_string:find(sub, 1, true) then part:set_color(color) end
      end
    end
    new_deriv:scale(0.9)
    new_deriv:next_to(s.deriv, m.DOWN, m.MED_LARGE_BUFF)
    new_deriv:shift_onto_screen()
  end
  local function indicate(mob)
    scene:play(mob:animate({ rate_func = m.there_and_back }):scale(1.2):set_color(m.YELLOW))
  end
  -- The derivative as it stands, a d-term doubled where expanded has two parts.
  local d = s.deriv
  local deriv = { d[1], d[2], d[3], d[4], d[4], s.df_boxes_copy[2], d[6], d[7], d[7] }
  local non_deriv = { 1, 2, 3, 6, 7 }
  for _, indices in ipairs({ { 4, 5 }, { 8, 9 } }) do
    local top_part, bottom_part = m.VGroup(), m.VGroup()
    for _, i in ipairs(indices) do
      top_part:add(deriv[i]:copy())
      bottom_part:add(expanded_deriv[i])
    end
    scene:play(top_part:animate():move_to(bottom_part))
    scene:wait()
    indicate(top_part)
    scene:wait()
    scene:play(m.ReplacementTransform(top_part, bottom_part))
    scene:wait()
  end
  local top_part, bottom_part = m.VGroup(), m.VGroup()
  for _, i in ipairs(non_deriv) do
    top_part:add(deriv[i]:copy())
    bottom_part:add(expanded_deriv[i])
  end
  scene:play(m.ReplacementTransform(top_part, bottom_part))
  scene:wait()

  scene:section('df over dx', { source = 422 })
  local anims = {}
  for _, pair in ipairs({ { 1, 1 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 2 }, { 6, 6 }, { 7, 7 }, { 8, 8 }, { 9, 2 } }) do
    anims[#anims + 1] = m.ReplacementTransform(expanded_deriv[pair[1]], final_deriv[pair[2]], { path_arc = -math.pi / 2 })
  end
  scene:play(unpack(anims))
  scene:wait()
  for _, index in ipairs({ 1, 2, 4, 5, 7, 8 }) do indicate(final_deriv[index]) end
  scene:wait()
  s.final_deriv = final_deriv
end

--- transition_to_alt_config with the abstract labels g(x) and h(x): every
--- label is rewritten for any two functions.
P.ABSTRACT = {
  top_func_label = 'g(x)',
  top_func_nudge_label = 'dg',
  top_func_derivative = '\\frac{dg}{dx}',
  side_func_label = 'h(x)',
  side_func_nudge_label = 'dh',
  side_func_derivative = '\\frac{dh}{dx}',
}

function P.write_derivative_abstractly(s)
  local scene = s.scene
  local alt = alt_parts(s, P.ABSTRACT)
  local f_def = m.Tex('f(x)', '=', alt.top_func_label, alt.side_func_label, '=', '\\text{Area}')
  f_def:to_corner(m.UR)
  f_def[6]:set_color(s.box_kwargs.fill_color)
  local deriv = m.Tex('df', '=', alt.top_func_label, alt.side_func_nudge_label, '+', alt.side_func_label,
    alt.top_func_nudge_label)
  deriv:scale(0.9)
  deriv:next_to(f_def, m.DOWN, m.LARGE_BUFF)
  deriv:to_edge(m.RIGHT)
  deriv[4]:set_color(s.df_box_kwargs.fill_color)
  deriv[7]:set_color(s.df_box_kwargs.fill_color)
  local final_deriv = m.Tex('{df \\over ', 'dx}', '=', alt.top_func_label, alt.side_func_derivative, '+',
    alt.side_func_label, alt.top_func_derivative)
  for _, i in ipairs({ 1, 2, 5, 8 }) do final_deriv[i]:set_color(s.df_box_kwargs.fill_color) end
  final_deriv:scale(0.9)
  final_deriv:next_to(deriv, m.DOWN, m.MED_LARGE_BUFF)
  final_deriv:shift_onto_screen()
  local old_deriv = m.VGroup(s.deriv[1], s.deriv[2], s.deriv[3], s.deriv[4], s.df_boxes_copy[2], s.deriv[6], s.deriv[7])
  scene:play(m.Transform(s.box_label_group, alt.box_label_group), m.Transform(s.df_boxes, alt.df_boxes),
    m.Transform(s.df_box_labels, alt.df_box_labels), m.Transform(s.f_def, f_def),
    m.Transform(old_deriv, deriv), m.Transform(s.final_deriv, final_deriv), { run_time = 2 })
  scene:wait()
end

function P.write_mneumonic(s)
  local scene = s.scene
  local morty = m.Mortimer()
  morty:scale(0.7)
  morty:to_edge(m.DOWN)
  morty:shift(m.LEFT * 2)
  local words = m.TexText("``Left ", 'd(Right) ', '+', ' Right ', 'd(Left)', "''", { arg_separator = '' })
  m.VGroup(words[2], words[5]):set_color(s.df_box_kwargs.fill_color)
  words:scale(0.7)
  words:next_to(morty:get_corner(m.UL), m.UP)
  words:shift_onto_screen()
  scene:play(m.FadeIn(morty))
  morty:change_mode('raise_right_hand')
  scene:play(m.Write(words))
  scene:wait()
end

return P
