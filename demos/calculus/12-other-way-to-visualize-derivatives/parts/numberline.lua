-- NumberlineTransformationScene: a function shown as a map from an input
-- number line to an output number line, with sample dots carried from one
-- to the other and a zoomed camera on a neighbourhood of an input. The
-- base class of the transformation scenes in this chapter, as a state
-- table `s` with one function per method (CONFIG as defaults).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local NT = {}
local floor, ceil, abs = math.floor, math.ceil, math.abs
local FRAME_X_RADIUS = m.FRAME_WIDTH / 2

-- The zoomed camera's backing and everything drawn on it sit over the
-- number lines and dots, under the display and frame (z 100).
local ZCBR_Z, ZCBR_CONTENT_Z = 50, 51

NT.CONFIG = {
  input_line_zero_point = m.UP * 0.5 + m.LEFT * (FRAME_X_RADIUS - 1),
  output_line_zero_point = m.DOWN * 2 + m.LEFT * (FRAME_X_RADIUS - 1),
  number_line_config = { include_numbers = true, x_min = -3.5, x_max = 3.5, unit_size = 2 },
  input_line_config = { color = m.BLUE },
  output_line_config = {},
  default_delta_x = 0.1,
  default_sample_dot_radius = 0.07,
  default_sample_dot_colors = { m.RED, m.YELLOW },
  default_mapping_animation_config = { run_time = 3 },
  local_coordinate_num_decimal_places = 2,
  zoom_factor = 0.1,
  zoomed_display_height = 2.5,
  zoomed_display_width = 3,
  zoomed_display_corner_buff = m.MED_SMALL_BUFF,
  mini_line_scale_factor = 2,
  default_coordinate_value_dx = 0.05,
  line_stroke_width = 3,
}

--- `base` with `over`'s keys on top (one level deep for tables of tables).
local function merge(base, over)
  local out = {}
  for k, v in pairs(base or {}) do out[k] = v end
  for k, v in pairs(over or {}) do
    if type(v) == 'table' and type(out[k]) == 'table' and getmetatable(v) == nil and k:find('config$') then
      out[k] = merge(out[k], v)
    else
      out[k] = v
    end
  end
  return out
end
NT.merge = merge

--- A 2018 NumberLine from `cfg` (x_min, x_max, unit_size, color, numbers
--- below every whole number) with its 0 at `zero_point`.
function NT.number_line(cfg, zero_point, stroke_width)
  local line = m.NumberLine({ x_range = { cfg.x_min, cfg.x_max, cfg.tick_frequency or 1 },
    unit_size = cfg.unit_size, color = cfg.color or m.GREY_B, stroke_width = stroke_width or 3,
    leftmost_tick = cfg.leftmost_tick or ceil(cfg.x_min - 1e-9) })
  if cfg.include_numbers then
    local numbers = cfg.numbers
    if not numbers then
      numbers = {}
      for k = ceil(cfg.x_min - 1e-9), floor(cfg.x_max + 1e-9) do numbers[#numbers + 1] = k end
    end
    line:add_numbers(numbers, { font_size = cfg.font_size or 36, include_zero = true })
  end
  line:shift(m.tovec(zero_point) - line:n2p(0))
  return line
end

--- Sets up the scene for a NumberlineTransformationScene with `config`
--- over the defaults: clears it, sizes the zoomed display, adds the lines
--- and their titles. Returns the state table.
function NT.setup(scene, config)
  local cfg = merge(NT.CONFIG, config)
  cfg.input_line_config = merge(cfg.number_line_config, cfg.input_line_config)
  cfg.output_line_config = merge(cfg.number_line_config, cfg.output_line_config)
  local s = { scene = scene, cfg = cfg, zcbr_group = {} }
  scene:clear()
  scene:deactivate_zooming()

  -- The zoomed display and frame, sized for this scene, in the corner.
  local display = scene.zoomed_display
  display:stretch_to_fit_width(cfg.zoomed_display_width)
  display:stretch_to_fit_height(cfg.zoomed_display_height)
  display:to_corner(m.UR, cfg.zoomed_display_corner_buff)
  local frame = scene.zoomed_camera.frame
  frame:stretch_to_fit_width(cfg.zoomed_display_width * cfg.zoom_factor)
  frame:stretch_to_fit_height(cfg.zoomed_display_height * cfg.zoom_factor)
  -- The video's zoomed-camera frame is a thin white box.
  frame:set_stroke(m.WHITE, 2)
  s.frame, s.display = frame, display

  s.input_line = NT.number_line(cfg.input_line_config, cfg.input_line_zero_point, cfg.line_stroke_width)
  s.output_line = NT.number_line(cfg.output_line_config, cfg.output_line_zero_point, cfg.line_stroke_width)
  s.number_lines = m.VGroup(s.input_line, s.output_line)
  scene:add(s.number_lines)

  local input_title, output_title = m.TexText('Inputs'), m.TexText('Outputs')
  input_title:next_to(s.input_line, m.UP, m.MED_SMALL_BUFF, m.LEFT)
  output_title:next_to(s.output_line, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  for _, t in ipairs({ input_title, output_title }) do t:shift_onto_screen() end
  s.titles = m.VGroup(input_title, output_title)
  scene:add(s.titles)

  -- The zoomed camera's opaque backing (it follows the frame).
  frame:next_to(m.vec(-FRAME_X_RADIUS, m.FRAME_HEIGHT / 2, 0), m.UL)
  s.zcbr = m.Rectangle({ width = frame:get_width(), height = frame:get_height(), stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 })
  s.zcbr:move_to(frame)
  s.zcbr:set_z_index(ZCBR_Z)
  s.zoom_activated = false
  return s
end

function NT.get_input_point(s, x) return s.input_line:n2p(x) end
function NT.get_output_point(s, fx) return s.output_line:n2p(fx) end

function NT.number_func_to_point_func(s, func)
  return function(p)
    return s.output_line:n2p(func(s.input_line:p2n(p)))
  end
end

--- numpy's arange(a, b, step) as a list.
local function arange(a, b, step)
  local out = {}
  local n = ceil((b - a) / step - 1e-6)
  for i = 0, n - 1 do out[#out + 1] = a + i * step end
  return out
end
NT.arange = arange

function NT.get_sample_input_points(s, x_min, x_max, delta_x)
  x_min = x_min or s.input_line.x_min
  x_max = x_max or s.input_line.x_max
  delta_x = delta_x or s.cfg.default_delta_x
  local pts = {}
  for _, x in ipairs(arange(x_min, x_max + delta_x, delta_x)) do pts[#pts + 1] = s.input_line:n2p(x) end
  return pts
end

--- Dots along the input line, coloured by a gradient (RED to YELLOW).
function NT.get_sample_dots(s, opts)
  opts = opts or {}
  local radius = opts.dot_radius or s.cfg.default_sample_dot_radius
  local dots = m.VGroup()
  for _, p in ipairs(NT.get_sample_input_points(s, opts.x_min, opts.x_max, opts.delta_x)) do
    dots:add(m.Dot(p, { radius = radius }))
  end
  dots:set_color_by_gradient(unpack(opts.colors or s.cfg.default_sample_dot_colors))
  return dots
end

function NT.get_zoom_factor(s)
  return s.frame:get_height() / s.display:get_height()
end

--- Tiny dots around `x`, as many as the zoomed frame shows.
function NT.get_local_sample_dots(s, x, opts)
  opts = opts or {}
  local zf = NT.get_zoom_factor(s)
  local delta_x = opts.delta_x or s.cfg.default_delta_x * zf
  local dot_radius = opts.dot_radius or s.cfg.default_sample_dot_radius * zf
  local r = opts.sample_radius
  if r == nil then r = floor(s.frame:get_width() / 2 / delta_x) * delta_x end
  return NT.get_sample_dots(s, { x_min = x - r, x_max = x + r, delta_x = delta_x, dot_radius = dot_radius,
    colors = opts.colors })
end

function NT.add_sample_dot_ghosts(s, dots, fade_factor)
  s.sample_dot_ghosts = dots:copy():fade(fade_factor or 0.5)
  s.scene:add(s.sample_dot_ghosts, dots)
end

function NT.get_local_coordinate_values(s, x, dx, n_neighbors)
  dx = dx or s.cfg.default_coordinate_value_dx
  n_neighbors = n_neighbors or 1
  local out = {}
  for n = -n_neighbors, n_neighbors do out[#out + 1] = x + n * dx end
  return out
end

--- Tick marks and tiny numbers at `values` on `line`, sized for the zoomed
--- camera. Fields `tick_marks`, `numbers`.
function NT.get_local_coordinates(s, line, values, places)
  places = places or s.cfg.local_coordinate_num_decimal_places
  local result = m.VGroup()
  result.tick_marks, result.numbers = m.VGroup(), m.VGroup()
  result:add(result.tick_marks, result.numbers)
  local h = 0.15 * s.frame:get_height()
  local zf = NT.get_zoom_factor(s)
  for _, x in ipairs(values) do
    local p = line:n2p(x)
    local tick = m.Line(p + m.UP * h / 2, p + m.DOWN * h / 2, { stroke_width = 2 })
    result.tick_marks:add(tick)
    -- manim scales the number by the zoom factor and a half.
    local number = m.DecimalNumber(abs(x) < 1e-12 and 0 or x, { num_decimal_places = places })
    number:scale(zf * 0.5)
    number:next_to(tick, m.DOWN, 0.5 * 0.33 * zf * 0.5)
    result.numbers:add(number)
  end
  result:set_z_index(ZCBR_CONTENT_Z)
  return result
end

--- A copy of `mob` after moving its submobjects' centres by `point_func`.
local function map_submobjects(mob, point_func)
  local t = mob:copy()
  for _, sub in ipairs(t.submobjects) do sub:move_to(point_func(sub:get_center())) end
  return t
end
NT.map_submobjects = map_submobjects

--- The input line's copy (without numbers) carried to the outputs.
local function line_mapping_animation(s, point_func, anim_opts)
  local line = s.input_line
  local a, b = line:n2p(line.x_min), line:n2p(line.x_max)
  local pts = {}
  local n = 240
  for i = 0, n do
    local p = a + (b - a) * (i / n)
    pts[#pts + 1] = { p[1], p[2], p[3] }
  end
  local copy = m.VMobject(pts, { color = s.cfg.input_line_config.color or m.GREY_B,
    stroke_width = s.cfg.line_stroke_width })
  local ticks = line.ticks:copy()
  local moving = m.VGroup(copy, ticks)
  s.moving_input_line = moving
  local target = m.VGroup(copy:copy():apply_function(point_func), map_submobjects(ticks, point_func))
  moving.target = target
  return m.MoveToTarget(moving, anim_opts)
end

local function anim_opts_of(s, opts)
  local o = merge(s.cfg.default_mapping_animation_config, {})
  for _, key in ipairs({ 'run_time', 'path_arc', 'rate_func' }) do
    if opts[key] ~= nil then o[key] = opts[key] end
  end
  return o
end

--- The zoomed frame (and its backing) as a mini line spanning it, in the
--- style of `line`.
local function mini_line_at(s, line)
  local l, r = s.frame:get_left(), s.frame:get_right()
  local c = (l + r) / 2
  local f = s.cfg.mini_line_scale_factor
  local mini = m.Line(c + (l - c) * f, c + (r - c) * f,
    { color = line.submobjects[1]:get_color(), stroke_width = s.cfg.line_stroke_width })
  mini:set_z_index(ZCBR_CONTENT_Z)
  return mini
end

--- Plays the map of `func` (manim's apply_function): the number line
--- (unless `apply_function_to_number_line = false`), `sample_dots`,
--- `local_sample_dots`, the zoomed frame, coordinates at
--- `target_coordinate_values` on the output line, `added_anims`.
function NT.apply_function(s, func, opts)
  opts = opts or {}
  local scene = s.scene
  local point_func = NT.number_func_to_point_func(s, func)
  local ao = anim_opts_of(s, opts)
  local anims = {}
  if opts.apply_function_to_number_line ~= false then
    anims[#anims + 1] = line_mapping_animation(s, point_func, ao)
  end
  if s.mini_line then
    s.mini_line.target = s.mini_line:copy():move_to(point_func(s.mini_line:get_center()))
    anims[#anims + 1] = m.MoveToTarget(s.mini_line, ao)
  end
  if opts.sample_dots then
    opts.sample_dots.target = map_submobjects(opts.sample_dots, point_func)
    anims[#anims + 1] = m.MoveToTarget(opts.sample_dots, ao)
  end
  if s.zoom_activated then
    local target = point_func(s.frame:get_center())
    anims[#anims + 1] = s.frame:animate(ao):move_to(target)
    anims[#anims + 1] = s.zcbr:animate(ao):move_to(target)
    -- The output line's mini line appears where the frame lands.
    local saved = s.frame:get_center()
    s.frame:move_to(target)
    local target_mini = mini_line_at(s, s.output_line)
    s.frame:move_to(saved)
    scene:add(target_mini)
    s.zcbr_group[#s.zcbr_group + 1] = target_mini
  end
  if opts.target_coordinate_values then
    local coords = NT.get_local_coordinates(s, s.output_line, opts.target_coordinate_values)
    anims[#anims + 1] = m.FadeIn(coords)
    s.zcbr_group[#s.zcbr_group + 1] = coords
    s.local_target_coordinates = coords
  end
  if opts.local_sample_dots then
    opts.local_sample_dots.target = map_submobjects(opts.local_sample_dots, point_func)
    anims[#anims + 1] = m.MoveToTarget(opts.local_sample_dots, ao)
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  if opts.play_run_time then anims[#anims + 1] = { run_time = opts.play_run_time } end
  scene:play(unpack(anims))
end

--- Points the zoomed camera at input `x` (manim's zoom_in_on_input): the
--- frame moves there (or zooms in and the display pops out, the first
--- time), with a mini input line, tiny coordinates at
--- `local_coordinate_values` and `local_sample_dots` growing.
function NT.zoom_in_on_input(s, x, opts)
  opts = opts or {}
  local scene = s.scene
  local pop_out = opts.pop_out ~= false
  local point = NT.get_input_point(s, x)
  local frame, zcbr = s.frame, s.zcbr

  local anims = {}
  local fo = opts.first_anim_kwargs or {}
  if s.zoom_activated then
    local target = frame:copy():move_to(point)
    if opts.zoom_factor then target:set_height(s.display:get_height() * opts.zoom_factor) end
    frame.target = target
    zcbr.target = zcbr:copy():replace(target, nil, true)
    anims[#anims + 1] = m.MoveToTarget(frame)
    anims[#anims + 1] = m.MoveToTarget(zcbr)
  else
    frame:move_to(point)
    if opts.zoom_factor then frame:set_height(s.display:get_height() * opts.zoom_factor) end
    zcbr:replace(frame, nil, true)
    anims[#anims + 1] = m.FadeIn(zcbr)
  end
  -- Where the frame ends up, for the things sized by it.
  local saved_center, saved_h, saved_w = frame:get_center(), frame:get_height(), frame:get_width()
  if frame.target and s.zoom_activated then
    frame:move_to(frame.target):stretch_to_fit_height(frame.target:get_height())
      :stretch_to_fit_width(frame.target:get_width())
  end

  local mini = mini_line_at(s, s.input_line)
  local mini_copy = mini:copy()
  s.mini_line = mini
  s.zcbr_group[#s.zcbr_group + 1] = mini_copy
  s.zcbr_group[#s.zcbr_group + 1] = mini
  anims[#anims + 1] = m.FadeIn(mini)
  anims[#anims + 1] = m.FadeIn(mini_copy)

  local coords = NT.get_local_coordinates(s, s.input_line, opts.local_coordinate_values or { x })
  anims[#anims + 1] = m.FadeIn(coords)
  s.zcbr_group[#s.zcbr_group + 1] = coords
  s.local_coordinates = coords

  if opts.local_sample_dots then
    opts.local_sample_dots:set_z_index(ZCBR_CONTENT_Z)
    anims[#anims + 1] = m.LaggedStartMap(m.GrowFromCenter, opts.local_sample_dots, { run_time = 2 })
    s.zcbr_group[#s.zcbr_group + 1] = opts.local_sample_dots
  end
  if s.zoom_activated then
    frame:move_to(saved_center):stretch_to_fit_height(saved_h):stretch_to_fit_width(saved_w)
  end
  -- The frame shrinking from the whole screen, made last: it blows the
  -- frame up first, and everything above is sized by the frame.
  if not s.zoom_activated then anims[#anims + 1] = scene:get_zoom_in_animation() end
  for _, a in ipairs(opts.first_added_anims or {}) do anims[#anims + 1] = a end
  if fo.run_time then anims[#anims + 1] = { run_time = fo.run_time } end

  local was_active = s.zoom_activated
  if not pop_out and not was_active then
    scene:activate_zooming()
    s.zoom_activated = true
  end
  scene:play(unpack(anims))
  zcbr:replace(frame, nil, true)

  if not was_active and pop_out then
    scene:activate_zooming()
    s.zoom_activated = true
    local second = { scene:get_zoomed_display_pop_out_animation() }
    for _, a in ipairs(opts.second_added_anims or {}) do second[#second + 1] = a end
    scene:play(unpack(second))
  end
end

--- Removes what the zoomed camera's backing holds from the scene's list
--- and from the group (manim's `zcbr_group.remove`).
function NT.zcbr_remove(s, ...)
  for _, mob in ipairs({ ... }) do
    for i = #s.zcbr_group, 1, -1 do
      if s.zcbr_group[i] == mob then table.remove(s.zcbr_group, i) end
    end
    s.scene:remove(mob)
  end
end

--- A brace-free stretch label for the zoomed display ("Scale by 2" with
--- arrows out, in for less than one, flipping arrows when negative), at
--- the top of the display.
function NT.get_stretch_words(s, factor, color, less_than_one)
  color = color or m.RED
  local factor_str = '$' .. tostring(factor) .. '$'
  local words = m.TexText('Scale \\\\ by', factor_str, { font_size = 48 * 0.7, arg_separator = ' ' })
  words:set_color_by_tex(factor_str, color)
  local la, ra
  if type(factor) == 'number' and factor < 0 then
    la, ra = m.Tex('\\circlearrowleft', { font_size = 40 }), m.Tex('\\circlearrowright', { font_size = 40 })
  else
    la, ra = m.Tex('\\leftarrow', { font_size = 40 }), m.Tex('\\rightarrow', { font_size = 40 })
    if less_than_one then la, ra = ra, la end
  end
  la:next_to(words, m.LEFT)
  ra:next_to(words, m.RIGHT)
  local result = m.VGroup(words, la, ra)
  result:next_to(s.display:get_top(), m.DOWN, m.SMALL_BUFF)
  return result
end

--- df/dx(x) = rhs under the title, x and rhs in `color`.
function NT.get_deriv_equation(s, x, rhs, color)
  color = color or m.RED
  local eq = m.Tex('\\frac{df}{dx}(', tostring(x), ')', '=', tostring(rhs))
  eq[2]:set_color(color)
  eq[5]:set_color(color)
  eq:next_to(s.title, m.DOWN, m.MED_LARGE_BUFF)
  s.deriv_equation = eq
  return eq
end

return NT
