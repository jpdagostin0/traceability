-- AnalyzeFunctionWithTransformations' setup and methods, shared with
-- StabilityAndInstability: f(x) = 1 + 1/x on centred number lines from
-- -3.5 to 3.5, applied over and over to dots, its fixed points phi and
-- -1/phi, and zoomed views of each.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'

local A = {}
local PHI, PHI_BRO = (1 + math.sqrt(5)) / 2, (1 - math.sqrt(5)) / 2
A.PHI, A.PHI_BRO = PHI, PHI_BRO

--- 1 + 1/x, kept finite: points sent to infinity (from 0) land far off
--- screen instead.
function A.func(x)
  local y = 1 + 1 / x
  if y ~= y or y > 1e6 then return 1e6 elseif y < -1e6 then return -1e6 end
  return y
end

function A.setup(scene, config)
  local cfg = { input_line_zero_point = m.UP * 0.5, output_line_zero_point = m.DOWN * 2,
    zoomed_display_width = 3.5, zoomed_display_height = 2,
    -- The class empties the mapping config (manim then keeps the base's 3 s
    -- maps); the video shows the dots hopping about once a second.
    default_mapping_animation_config = { run_time = 1 },
    line_stroke_width = 2, num_initial_applications = 10, num_repeated_local_applications = 7 }
  for k, v in pairs(config or {}) do cfg[k] = v end
  local s = NT.setup(scene, cfg)
  s.num_initial_applications = cfg.num_initial_applications
  s.num_repeated_local_applications = cfg.num_repeated_local_applications
  return s
end

function A.add_function_title(s)
  local title = m.Tex('f(x)', '=', '1 +', '\\frac{1}{x}', { display = true })
  title:to_edge(m.UP)
  s.scene:add(title)
  s.title = title
  s.title_home = title:get_center()
end

--- Arrows from sample points to their images under `func` (none near 0).
local function arrows_for(s, points, func)
  local point_func = NT.number_func_to_point_func(s, func)
  local zero = s.input_line:n2p(0)
  local arrows = m.VGroup()
  for _, p in ipairs(points) do
    local d = p - zero
    if math.sqrt(d[1] * d[1] + d[2] * d[2]) > 0.3 then
      arrows:add(m.Arrow(p, point_func(p), { buff = m.SMALL_BUFF, tip_length = 0.15, stroke_width = 1 }))
    end
  end
  arrows:set_color_by_gradient(m.RED, m.YELLOW)
  return arrows
end

function A.show_arrows(s, sample_points)
  local scene = s.scene
  local arrows = arrows_for(s, sample_points, A.func)
  local alt_arrows = arrows_for(s, sample_points, function(x) return 1 / x end)
  -- A backing over "1 +", sized from the part on its own.
  local one_plus = s.title[3]
  local probe = m.Tex('1 +', { display = true })
  local one_plus_rect = m.Rectangle({ width = probe:get_width() + 0.2, height = probe:get_height() + 0.2,
    stroke_width = 0, fill_color = m.BLACK, fill_opacity = 0.8 })
  one_plus_rect:move_to(one_plus:get_center())
  scene:play(m.LaggedStartMap(m.GrowArrow, arrows, { run_time = 2 }))
  scene:wait()
  scene:play(m.LaggedStartMap(function(a) return m.ApplyMethod(a, function(c) c:scale(0.7) end,
    { rate_func = m.there_and_back }) end, arrows, { run_time = 2 }))
  scene:wait()
  scene:play(m.Transform(arrows, alt_arrows, { rate_func = m.there_and_back_with_pause }),
    m.FadeIn(one_plus_rect, { rate_func = m.there_and_back_with_pause }), { run_time = 4 })
  scene:remove(one_plus_rect)
  -- The arrows end where they started.
  local back = arrows_for(s, sample_points, A.func)
  arrows:become(back)
  scene:wait()
  s.all_arrows = arrows
end

function A.repeatedly_apply_function(s)
  local scene = s.scene
  local input_zero, output_zero = s.input_line:n2p(0), s.output_line:n2p(0)
  local sample_dots = NT.get_sample_dots(s, { delta_x = 0.05, dot_radius = 0.05, x_min = -10, x_max = 10 })
  sample_dots:set_stroke(m.BLACK, 0.5)
  -- The dot at 0 has no image (manim sends it to infinity, off screen).
  for _, d in ipairs(sample_dots.submobjects) do
    if math.abs(s.input_line:p2n(d:get_center())) < 1e-6 then sample_dots:remove(d) break end
  end
  local sample_points = {}
  for i, d in ipairs(sample_dots.submobjects) do sample_points[i] = d:get_center() end
  scene:play(m.LaggedStartMap(function(d) return m.FadeIn(d, { shift = m.DOWN * 0.5 }) end, sample_dots,
    { run_time = 2 }))
  scene:section('Arrows from inputs to outputs', { source = 622 })
  A.show_arrows(s, sample_points)
  scene:wait()
  -- Three seconds longer than the video here, for its fast narration.
  scene:sync(645)
  scene:section('Apply it again and again', { source = 642 })
  local shift_vect = m.vec(0, input_zero[2] - output_zero[2], 0)
  for _ = 1, s.num_initial_applications do
    NT.apply_function(s, A.func, { apply_function_to_number_line = false, sample_dots = sample_dots })
    scene:wait()
    local lower = s.output_line:copy():shift(-shift_vect):fade(1)
    local upper = s.output_line:copy()
    scene:remove(s.output_line)
    scene:play(m.ReplacementTransform(lower, s.output_line), upper:animate():shift(shift_vect):fade(1),
      sample_dots:animate():shift(shift_vect))
    scene:remove(upper)
    scene:wait()
  end
  scene:play(m.FadeOut(sample_dots))
end

function A.show_phi_and_phi_bro(s)
  local scene = s.scene
  s.input_phi_point, s.output_phi_point = s.input_line:n2p(PHI), s.output_line:n2p(PHI)
  s.input_phi_bro_point, s.output_phi_bro_point = s.input_line:n2p(PHI_BRO), s.output_line:n2p(PHI_BRO)
  local function tick_at(p)
    local tick = m.Line(m.UP * 0.1, m.DOWN * 0.1, { color = m.YELLOW, stroke_width = 3 })
    tick:move_to(p, m.DOWN)
    tick:shift(m.DOWN * m.SMALL_BUFF)
    return tick
  end
  local phi_tick, phi_bro_tick = tick_at(s.input_phi_point), tick_at(s.input_phi_bro_point)
  local phi_label = m.Tex('1.618\\dots', { color = m.YELLOW })
  phi_label:next_to(phi_tick, m.UP)
  local phi_bro_label = m.Tex('-0.618\\dots', { color = m.YELLOW })
  phi_bro_label:next_to(phi_bro_tick, m.UP)
  local kw = { buff = m.SMALL_BUFF, tip_length = 0.2, stroke_width = 4 }
  local phi_arrow = m.Arrow(phi_tick:get_center(), s.output_phi_point, kw)
  local phi_bro_arrow = m.Arrow(phi_bro_tick:get_center(), s.output_phi_bro_point, kw)
  scene:play(m.LaggedStartMap(function(a) return m.ApplyMethod(a, function(c) c:set_stroke(nil, 0.1):set_fill(nil, 0) end) end,
    s.all_arrows, { run_time = 2 }), m.FadeIn(phi_arrow), m.FadeIn(phi_bro_arrow))
  scene:play(m.Write(phi_label), m.GrowFromCenter(phi_tick))
  scene:play(m.Write(phi_bro_label), m.GrowFromCenter(phi_bro_tick))
  s.phi_label, s.phi_tick, s.phi_bro_label, s.phi_bro_tick = phi_label, phi_tick, phi_bro_label, phi_bro_tick
  s.phi_arrow, s.phi_bro_arrow = phi_arrow, phi_bro_arrow
end

--- The free strip between the title in the corner and the zoomed display
--- (manim's video-sized text overlaps the display there): its x range.
local function strip(s)
  local left = s.title:copy():to_corner(m.UL):get_right()[1] + m.MED_SMALL_BUFF
  local right = s.display:get_left()[1] - m.MED_SMALL_BUFF
  return left, right
end

function A.zoom_in_on_phi(s)
  local scene = s.scene
  local local_sample_dots = NT.get_local_sample_dots(s, PHI, { dot_radius = 0.005, sample_radius = 1 })
  local values = { 1.55, 1.6, 1.65, 1.7 }
  s.phi_tick:set_z_index(51)
  s.zcbr_group[#s.zcbr_group + 1] = s.phi_tick
  local title = s.title
  local deriv_lhs = m.Tex('\\left|\\frac{df}{dx}(\\textcolor{yellow}{\\varphi})\\right|', { display = true })
  local deriv_rhs = m.Tex('< 1')
  local approx_value = m.Tex(string.format('\\approx |%.2f|', -1 / PHI ^ 2))
  -- Centred in the strip left free by the title and the display, shrunk
  -- only if the final line (lhs, approx, rhs) does not fit there.
  local left, right = strip(s)
  local width = deriv_lhs:get_width() + approx_value:get_width() + deriv_rhs:get_width() + 2 * m.MED_SMALL_BUFF
  if width > right - left then
    for _, mob in ipairs({ deriv_lhs, deriv_rhs, approx_value }) do mob:scale((right - left) / width) end
  end
  s.title_home = m.vec((left + right) / 2, s.title_home[2], 0)
  deriv_rhs:next_to(deriv_lhs, m.RIGHT)
  m.VGroup(deriv_lhs, deriv_rhs):move_to(s.title_home)
  approx_value:move_to(s.title_home)

  NT.zoom_in_on_input(s, PHI, { local_sample_dots = local_sample_dots, local_coordinate_values = values })
  scene:section('Near phi: contracted', { source = 684 })
  scene:wait()
  NT.apply_function(s, A.func, { apply_function_to_number_line = false, local_sample_dots = local_sample_dots,
    target_coordinate_values = values })
  scene:wait()
  scene:play(m.FadeInFromDown(deriv_lhs), m.FadeInFromDown(deriv_rhs), title:animate():to_corner(m.UL))
  scene:wait()
  scene:play(deriv_lhs:animate():next_to(approx_value, m.LEFT), deriv_rhs:animate():next_to(approx_value, m.RIGHT),
    m.FadeIn(approx_value))
  scene:wait()
  for _ = 1, s.num_repeated_local_applications do
    NT.apply_function(s, A.func, { apply_function_to_number_line = false, local_sample_dots = local_sample_dots,
      path_arc = 60 * math.pi / 180, run_time = 2 })
  end
  s.deriv_text = m.VGroup(deriv_lhs, deriv_rhs, approx_value)
end

function A.zoom_in_on_phi_bro(s)
  local scene, frame, zcbr = s.scene, s.frame, s.zcbr
  local local_sample_dots = NT.get_local_sample_dots(s, PHI_BRO)
  local values = { -0.65, -0.6, -0.55 }
  local deriv_text = m.Tex('\\left| \\frac{df}{dx}\\left(\\frac{-1}{\\varphi}\\right) \\right|',
    string.format('\\approx |%.2f|', -1 / PHI_BRO ^ 2), '> 1', { display = true })
  local left, right = strip(s)
  if deriv_text:get_width() > right - left then deriv_text:set_width(right - left) end
  deriv_text:move_to(s.title_home)
  local w = frame:get_width() * 4 / frame:get_height()
  scene:play(frame:animate({ run_time = 2 }):stretch_to_fit_height(4):stretch_to_fit_width(w):center(),
    s.deriv_text:animate({ run_time = 2 }):fade(1))
  scene:wait()
  zcbr:set_fill(nil, 0)
  NT.zoom_in_on_input(s, PHI_BRO, { local_sample_dots = local_sample_dots, local_coordinate_values = values,
    zoom_factor = s.cfg.zoom_factor, first_anim_kwargs = { run_time = 2 } })
  scene:wait()
  scene:play(m.FadeInFromDown(deriv_text))
  scene:wait()
  zcbr:set_fill(nil, 1)
  NT.apply_function(s, A.func, { apply_function_to_number_line = false, local_sample_dots = local_sample_dots,
    target_coordinate_values = values })
  scene:wait()
  for _ = 1, s.num_repeated_local_applications do
    NT.apply_function(s, A.func, { apply_function_to_number_line = false, local_sample_dots = local_sample_dots,
      path_arc = 20 * math.pi / 180, run_time = 2 })
  end
end

return A
