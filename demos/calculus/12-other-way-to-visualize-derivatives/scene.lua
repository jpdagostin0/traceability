-- The other way to visualize derivatives
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (Essence of Calculus, chapter 12; scenes in _2018/alt_calc.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A function as a map from one number line to another. Part 1: f(x) = x^2
-- moves dots from the input line to the output line; a short interval and
-- its image measure the local stretch, 2x; a zoomed view shows the stretch
-- by 2 near x = 1 and the squish by 1/2 near x = 1/4. Part 2: f(x) = 1 + 1/x
-- applied over and over gathers almost every dot at the golden ratio; the
-- zoomed views show why: near phi the map squishes by 1/phi^2 (and flips),
-- near -1/phi it stretches by phi^2. Part 3: the same iteration as a cobweb
-- on the graph.
local m = require 'manim'

-- The zoomed views (see below): two displays at the bottom, input above
-- output, MAG display units per number.
local MAG, H = 41, 0.1
local DISP_W, DISP_H = 9.4, 1.4
local ZIN_C, ZOUT_C = m.vec(0, -2.35, 0), m.vec(0, -3.95, 0)
-- A square 10 x 10 frame: the reader's tall column shows it full width and
-- the 4:3 figures full height.
local scene = m.ZoomedScene({ title = 'The other way to visualize derivatives', frame_width = 10, frame_height = 10,
  zoom_factor = 1 / MAG, zoomed_display_width = DISP_W, zoomed_display_height = DISP_H,
  zoomed_display_center = ZIN_C, image_frame_stroke_width = 2,
  zoomed_camera_config = { default_frame_stroke_color = m.YELLOW, default_frame_stroke_width = 3 } })
local floor, sqrt, max, min = math.floor, math.sqrt, math.max, math.min
local PHI = (1 + sqrt(5)) / 2
local PSI = (1 - sqrt(5)) / 2 -- = -1/phi

local IN_Y, OUT_Y = 2.2, 0
local function fmt(v, places) return m.format_number(v, places or 2) end
local function tex(s, y, opts) return m.Tex(s, opts or { font_size = 32 }):move_to({ 0, y, 0 }) end
local function lerp(a, b, t) return a + (b - a) * t end

--- A 9 unit number line at height y with its numbers above or below.
local function number_line(x_range, y, color, dir)
  local line = m.NumberLine({ x_range = x_range, length = 9, color = color, stroke_width = 3 })
  line:move_to({ 0, y, 0 })
  line:add_numbers(nil, { font_size = 24, direction = dir, include_zero = true })
  return line
end
local function line_tag(s, y)
  return m.Tex(s, { font_size = 26, color = m.GREY_B }):move_to({ -4.6, y, 0 }, m.LEFT)
end

local function fade_out(list)
  local anims = {}
  for _, mob in ipairs(list) do anims[#anims + 1] = m.FadeOut(mob) end
  scene:play(unpack(anims))
end

--- Dots following orbits x0, f(x0), f(f(x0)), ... between an input line
--- (`pin`) and an output line (`pout`). `iterate`: tracker value k + a
--- means the k-th application, first down to the output (a < 0.6), then back
--- up to the input line, where the output becomes the next input. Without
--- it the tracker runs 0 to 1, input to output. Dots outside a line's window
--- (`ok_in`, `ok_out`) fade out, clamped near its edge. `place`, if given,
--- moves each point and may hide it (nil).
local DOWN_SHARE = 0.6
local function orbit_dots(orbits, colors, s_tracker, lines, radius, iterate)
  local pin, pout, ok_in, ok_out, clamp = lines.pin, lines.pout, lines.ok_in, lines.ok_out, lines.clamp
  return m.always_redraw(function()
    local s = s_tracker:get_value()
    local k, a = 0, s
    if iterate then
      k = floor(s)
      a = s - k
    end
    local g = m.VGroup()
    for i, orbit in ipairs(orbits) do
      local xa, xb = orbit[k + 1], orbit[k + 2]
      local p, q, oa, ob, t
      if not iterate or a < DOWN_SHARE then
        t = iterate and m.smooth(a / DOWN_SHARE) or a
        p, q = pin(clamp(xa)), pout(clamp(xb))
        oa, ob = ok_in(xa), ok_out(xb)
      else
        t = m.smooth((a - DOWN_SHARE) / (1 - DOWN_SHARE))
        p, q = pout(clamp(xb)), pin(clamp(xb))
        oa, ob = ok_out(xb), ok_in(xb)
      end
      local opacity
      if oa and ob then opacity = 1
      elseif oa then opacity = max(0, 1 - 2 * t)
      elseif ob then opacity = max(0, 2 * t - 1)
      else opacity = 0 end
      local at = lerp(p, q, t)
      if lines.place then at = lines.place(at) end
      if opacity > 0.02 and at then
        g:add(m.Dot(at, { radius = radius, color = colors[i], fill_opacity = opacity }))
      end
    end
    return g
  end)
end

local function orbits_of(f, xs, n)
  local orbits = {}
  for i, x in ipairs(xs) do
    local orbit = { x }
    for k = 1, n do orbit[k + 1] = f(orbit[k]) end
    orbits[i] = orbit
  end
  return orbits
end

--- How the main number lines map numbers to points, for `orbit_dots`.
local function main_lines(input, output)
  local lo, hi = input.x_min, input.x_max
  local pad = 0.06 * (hi - lo)
  return {
    pin = function(x) return input:n2p(x) end,
    pout = function(x) return output:n2p(x) end,
    ok_in = function(x) return x >= lo and x <= hi end,
    ok_out = function(x) return x >= lo and x <= hi end,
    clamp = function(x) return max(lo - pad, min(hi + pad, x)) end,
  }
end

-- The scene's zoomed camera looks at a window on the input line, an added
-- one at the same magnification at a window on the output line: MAG
-- display units per number, whatever the lines' unit size. What the
-- displays show is drawn into the windows that much smaller than it reads:
-- fine rulers, sample dots and opaque backings that hide the main lines
-- (and their dots) under the frames, as 3b1b's alt_calc scenes do.
-- Heights of the magnified lines in the displays, near the gap between them.
local ZIN_Y, ZOUT_Y = -2.6, -3.7
-- How far either side of its centre a display sees, in numbers.
local SEEN = DISP_W / 2 / MAG

local cam_in, disp_in = scene.zoomed_camera, scene.zoomed_display
local cam_out, disp_out = scene:add_zoomed_camera({ zoomed_display_center = ZOUT_C })
disp_in.display_frame:set_stroke(m.GREY_B)
disp_out.display_frame:set_stroke(m.GREY_B)

local function backing()
  return m.Rectangle({ width = DISP_W, height = DISP_H }):set_stroke(nil, 0):set_fill(m.BLACK, 1)
end
local back_in, back_out = backing(), backing()

--- How many times the displays magnify `line`.
local function zoom_of(line) return MAG / line:get_unit_size() end

--- Points the cameras (and backings) at number `c` on `main_in` and `fc` on
--- `main_out`, each window shown at its line's height in its display: at
--- once, sized for the lines, or as animations to play.
local function aim(main_in, main_out, c, fc, animate)
  local z = zoom_of(main_in)
  local p = main_in:n2p(c) + m.vec(0, (ZIN_C[2] - ZIN_Y) / z, 0)
  local q = main_out:n2p(fc) + m.vec(0, (ZOUT_C[2] - ZOUT_Y) / z, 0)
  if animate then
    return cam_in.frame:animate():move_to(p), back_in:animate():move_to(p),
      cam_out.frame:animate():move_to(q), back_out:animate():move_to(q)
  end
  for _, mob in ipairs({ cam_in.frame, back_in, cam_out.frame, back_out }) do mob:set_width(DISP_W / z) end
  for _, mob in ipairs({ cam_in.frame, back_in }) do mob:move_to(p) end
  for _, mob in ipairs({ cam_out.frame, back_out }) do mob:move_to(q) end
end

--- A fine ruler along `line` from `a` to `b` (ticks every H/2, numbers every
--- H), as small as the displays magnify.
local function fine_ruler(line, a, b, color, dir)
  local z = zoom_of(line)
  local g = m.VGroup(m.Line(line:n2p(a), line:n2p(b), { color = color, stroke_width = 3 / z }))
  local step = H / 2
  for k = math.ceil(a / step - 1e-9), floor(b / step + 1e-9) do
    local v = k * step
    local p = line:n2p(v)
    g:add(m.Line(p + m.vec(0, -0.1 / z, 0), p + m.vec(0, 0.1 / z, 0), { color = color, stroke_width = 2 / z }))
    if k % 2 == 0 then
      if math.abs(v) < 1e-9 then v = 0 end
      g:add(m.Tex(fmt(v, 1), { font_size = 22 }):scale(1 / z):next_to(p, dir, 0.18 / z))
    end
  end
  return g
end
local function fine_rulers(main_in, main_out, a, b)
  return m.VGroup(fine_ruler(main_in, a, b, m.BLUE, m.UP),
    fine_ruler(main_out, max(a, main_out.x_min), b, m.GREY_B, m.DOWN))
end

--- `orbit_dots` lines for dots around `c` on `main_in` and `fc` on
--- `main_out`, laid out as they show in the displays (dots fall straight
--- from one display into the other) and placed back into the windows.
local function zoom_lines(main_in, main_out, c, fc)
  local z = zoom_of(main_in)
  local a_in, a_out = main_in:n2p(c), main_out:n2p(fc)
  return {
    pin = function(x) return m.vec((x - c) * MAG, ZIN_Y, 0) end,
    pout = function(y) return m.vec((y - fc) * MAG, ZOUT_Y, 0) end,
    ok_in = function(x) return math.abs(x - c) <= SEEN end,
    ok_out = function(y) return math.abs(y - fc) <= SEEN end,
    clamp = function(x) return max(min(c, fc) - 1.15 * SEEN, min(max(c, fc) + 1.15 * SEEN, x)) end,
    place = function(p)
      if math.abs(p[2] - ZIN_C[2]) <= DISP_H / 2 then return a_in + (p - m.vec(0, ZIN_Y, 0)) / z end
      if math.abs(p[2] - ZOUT_C[2]) <= DISP_H / 2 then return a_out + (p - m.vec(0, ZOUT_Y, 0)) / z end
    end,
    z = z,
  }
end

local function zoom_dots(f, c, n_side, tracker, lines, iterations)
  local xs = {}
  for i = -n_side, n_side do xs[#xs + 1] = c + H * i / n_side end
  local colors = m.color_gradient({ m.RED, m.YELLOW }, #xs)
  local ghosts = m.VGroup()
  for i, x in ipairs(xs) do
    ghosts:add(m.Dot(lines.place(lines.pin(x)), { radius = 0.05 / lines.z, color = colors[i], fill_opacity = 0.3 }))
  end
  return m.VGroup(ghosts, orbit_dots(orbits_of(f, xs, iterations or 1), colors, tracker, lines, 0.05 / lines.z,
    iterations ~= nil))
end

--- Plays the displays popping out of the frames (with `anims`) and keeps
--- them on screen.
local function pop_out(...)
  scene:add(back_in, back_out)
  scene:play(scene:get_zoomed_display_pop_out_animation({ camera = cam_in }),
    scene:get_zoomed_display_pop_out_animation({ camera = cam_out }), ...)
  scene:activate_zooming({ camera = cam_in })
  scene:activate_zooming({ camera = cam_out })
end

--- Fades the zoomed views out with `list`.
local function zoom_out(list)
  for _, mob in ipairs({ cam_in.frame, cam_out.frame, disp_in, disp_out }) do list[#list + 1] = mob end
  fade_out(list)
  scene:remove(back_in, back_out)
end

-------------------------------------------------------------------------------
-- Part 1: f(x) = x^2 as a transformation.
local square = function(x) return x * x end
local title1 = tex('f(x) = x^2', 4.35, { font_size = 40 })
local in1 = number_line({ 0, 9, 1 }, IN_Y, m.BLUE, m.UP)
local out1 = number_line({ 0, 9, 1 }, OUT_Y, m.GREY_B, m.DOWN)
local tags1 = m.VGroup(line_tag('\\text{inputs } x', IN_Y + 0.85), line_tag('\\text{outputs } f(x)', OUT_Y - 0.9))
local lines1 = main_lines(in1, out1)

scene:play(m.Write(title1), m.Create(in1), m.Create(out1), m.FadeIn(tags1), { run_time = 1.5 })

-- Three inputs and where they land.
local int_arrows = m.VGroup()
local int_dots = m.VGroup()
for _, x in ipairs({ 1, 2, 3 }) do
  local color = m.interpolate_color(m.RED, m.YELLOW, x / 3)
  int_dots:add(m.Dot(in1:n2p(x), { color = color, radius = 0.08 }))
  int_arrows:add(m.Arrow(in1:n2p(x) + m.vec(0, -0.15, 0), out1:n2p(x * x) + m.vec(0, 0.15, 0),
    { buff = 0, color = color, stroke_width = 4 }))
end
local sub1 = tex('1 \\mapsto 1, \\quad 2 \\mapsto 4, \\quad 3 \\mapsto 9', 3.55, { font_size = 30 })
scene:play(m.FadeIn(int_dots), m.Write(sub1))
scene:play(m.LaggedStartMap(m.GrowArrow, int_arrows, { run_time = 2, lag_ratio = 0.4 }))
scene:wait(0.5)

-- Every input from 0 to 3 in steps of 0.1.
local xs1 = {}
for i = 0, 30 do xs1[#xs1 + 1] = i / 10 end
local colors1 = m.color_gradient({ m.RED, m.YELLOW }, #xs1)
local ghosts1 = m.VGroup()
for i, x in ipairs(xs1) do ghosts1:add(m.Dot(in1:n2p(x), { color = colors1[i], radius = 0.05, fill_opacity = 0.35 })) end
local map1 = m.ValueTracker(0)
local dots1 = orbit_dots(orbits_of(square, xs1, 1), colors1, map1, lines1, 0.05, false)
local sub1b = tex('\\text{near 0 they crowd, near 3 they spread}', 3.55, { font_size = 30 })
scene:play(m.FadeOut(int_arrows), m.FadeOut(int_dots), m.FadeIn(dots1))
scene:add(ghosts1, dots1)
scene:play(m.ChangeValue(map1, 1, { run_time = 3 }), m.FadeOut(sub1), m.FadeIn(sub1b))
scene:wait(1)

-- Part 1b: how much a short interval [x, x + 0.1] is stretched.
local DX = 0.1
local xb = m.ValueTracker(0.3)
local stretch = m.always_redraw(function()
  local x = xb:get_value()
  local a, b = in1:n2p(x), in1:n2p(x + DX)
  local c, d = out1:n2p(x * x), out1:n2p((x + DX) ^ 2)
  return m.VGroup(
    m.DashedLine(a, c, { color = m.YELLOW, stroke_width = 2 }),
    m.DashedLine(b, d, { color = m.YELLOW, stroke_width = 2 }),
    m.Line(a, b, { color = m.YELLOW, stroke_width = 10 }),
    m.Line(c, d, { color = m.YELLOW, stroke_width = 10 }),
    tex(string.format('x = %s:\\quad \\dfrac{(x + 0.1)^2 - x^2}{0.1} = %s', fmt(x), fmt(2 * x + DX)), -2.1,
      { font_size = 32, color = m.YELLOW })
  )
end)
local sub1c = tex('\\text{stretch of a short interval}', 3.55, { font_size = 30 })
local deriv1 = tex('\\dfrac{df}{dx}(x) = 2x \\;=\\; \\text{stretch factor near } x', -3.4, { font_size = 34 })
scene:play(m.FadeOut(sub1b), m.FadeIn(sub1c), m.FadeIn(stretch))
scene:play(m.ChangeValue(xb, 2.8, { run_time = 6 }))
scene:play(m.Write(deriv1))
scene:play(m.ChangeValue(xb, 1, { run_time = 1.5 }))
scene:wait(1)

-- Part 1c: zoomed views near x = 1 (stretch by 2) and x = 1/4 (squish by 1/2).
local ruler1 = fine_rulers(in1, out1, 0, 1.15)
local zmap1 = m.ValueTracker(0)
local zdots1 = zoom_dots(square, 1, 12, zmap1, zoom_lines(in1, out1, 1, 1))
local sub1d = tex('\\text{zoomed in near } x = 1', 3.55, { font_size = 30 })
local word1 = tex('\\text{stretched by } 2 = \\tfrac{df}{dx}(1)', 3.55, { font_size = 30, color = m.YELLOW })
aim(in1, out1, 1, 1)
scene:play(m.FadeOut(stretch), m.FadeOut(deriv1), m.FadeOut(sub1c),
  scene:get_zoom_in_animation({ camera = cam_in, run_time = 1 }),
  scene:get_zoom_in_animation({ camera = cam_out, run_time = 1 }))
pop_out(m.FadeIn(ruler1), m.FadeIn(zdots1), m.FadeIn(sub1d))
scene:play(m.ChangeValue(zmap1, 1, { run_time = 2.5 }), m.FadeOut(sub1d), m.FadeIn(word1))
scene:wait(1.5)

-- The cameras pan to x = 1/4 and its image 1/16.
local zmap2 = m.ValueTracker(0)
local zdots2 = zoom_dots(square, 0.25, 12, zmap2, zoom_lines(in1, out1, 0.25, 0.0625))
local sub1e = tex('\\text{zoomed in near } x = \\tfrac14', 3.55, { font_size = 30 })
local word2 = tex('\\text{squished by } \\tfrac12 = \\tfrac{df}{dx}(\\tfrac14)', 3.55, { font_size = 30, color = m.YELLOW })
scene:play(m.FadeOut(zdots1), m.FadeOut(word1), m.FadeIn(zdots2), m.FadeIn(sub1e),
  aim(in1, out1, 0.25, 0.0625, true))
scene:play(m.ChangeValue(zmap2, 1, { run_time = 2.5 }), m.FadeOut(sub1e), m.FadeIn(word2))
scene:wait(1.5)

zoom_out({ zdots2, word2, ruler1, dots1, ghosts1, title1, in1, out1, tags1 })

-------------------------------------------------------------------------------
-- Part 2: f(x) = 1 + 1/x, applied again and again.
local g = function(x) return 1 + 1 / x end
local title2 = tex('f(x) = 1 + \\dfrac{1}{x}', 4.3, { font_size = 38 })
local in2 = number_line({ -3, 3, 1 }, IN_Y, m.BLUE, m.UP)
local out2 = number_line({ -3, 3, 1 }, OUT_Y, m.GREY_B, m.DOWN)
local tags2 = m.VGroup(line_tag('\\text{inputs}', IN_Y + 0.85), line_tag('\\text{outputs}', OUT_Y - 0.9))
local lines2 = main_lines(in2, out2)

local xs2 = {}
for i = -60, 60 do if i ~= 0 then xs2[#xs2 + 1] = i / 20 end end
local colors2 = m.color_gradient({ m.RED, m.YELLOW, m.GREEN, m.BLUE }, #xs2)
local N_ITER = 6
local iter2 = m.ValueTracker(0)
local dots2 = orbit_dots(orbits_of(g, xs2, N_ITER + 1), colors2, iter2, lines2, 0.045, true)
local counter2 = m.always_redraw(function()
  local k = floor(iter2:get_value() + 0.4)
  return tex(string.format('\\text{applications of } f\\text{: } %d', k), 3.5, { font_size = 30 })
end)

scene:play(m.Write(title2), m.Create(in2), m.Create(out2), m.FadeIn(tags2), { run_time = 1.5 })
scene:play(m.FadeIn(dots2), m.FadeIn(counter2))
scene:play(m.ChangeValue(iter2, 1, { run_time = 2.5, rate_func = m.linear }))
scene:wait(0.5)
scene:play(m.ChangeValue(iter2, N_ITER, { run_time = 1.5 * (N_ITER - 1), rate_func = m.linear }))
scene:wait(1)

-- The two fixed points: f(x) = x solves x^2 = x + 1.
local function fixed_mark(x, label, dir)
  local color = m.YELLOW
  local gr = m.VGroup(
    m.Arrow(in2:n2p(x) + m.vec(0, -0.15, 0), out2:n2p(x) + m.vec(0, 0.15, 0), { buff = 0, color = color, stroke_width = 4 }),
    m.Line(in2:n2p(x) + m.vec(0, -0.2, 0), in2:n2p(x) + m.vec(0, 0.2, 0), { color = color, stroke_width = 5 })
  )
  gr:add(m.Tex(label, { font_size = 28, color = color }):next_to(in2:n2p(x) + m.vec(0, -1.1, 0), dir, 0.15))
  return gr
end
local phi_mark = fixed_mark(PHI, '\\varphi \\approx 1.618', m.RIGHT)
local psi_mark = fixed_mark(PSI, '-\\tfrac{1}{\\varphi} \\approx -0.618', m.LEFT)
local fixed_text = tex('f(x) = x \\iff x^2 = x + 1', 3.5, { font_size = 30 })
scene:play(m.FadeOut(dots2), m.FadeOut(counter2), m.FadeIn(fixed_text))
scene:play(m.FadeIn(phi_mark), m.FadeIn(psi_mark))
scene:wait(1.5)

-- Zoomed in on phi: neighbours are squished by 1/phi^2 and flipped, each time.
local ruler2 = fine_rulers(in2, out2, -0.75, 1.75)
local ziter3 = m.ValueTracker(0)
local zdots3 = zoom_dots(g, PHI, 16, ziter3, zoom_lines(in2, out2, PHI, PHI), 4)
local sub2a = tex("f'(\\varphi) = -\\tfrac{1}{\\varphi^2} \\approx -0.382", 3.5, { font_size = 30, color = m.YELLOW })
aim(in2, out2, PHI, PHI)
pop_out(m.FadeOut(fixed_text), m.FadeIn(sub2a), m.FadeIn(cam_in.frame), m.FadeIn(cam_out.frame),
  m.FadeIn(ruler2), m.FadeIn(zdots3))
scene:play(m.ChangeValue(ziter3, 3, { run_time = 6, rate_func = m.linear }))
scene:wait(1)

-- The cameras pan to -1/phi: neighbours are stretched by phi^2 and flipped.
local ziter4 = m.ValueTracker(0)
local zdots4 = zoom_dots(g, PSI, 20, ziter4, zoom_lines(in2, out2, PSI, PSI), 3)
local sub2b = tex("f'(-\\tfrac{1}{\\varphi}) = -\\varphi^2 \\approx -2.618", 3.5, { font_size = 30, color = m.RED })
scene:play(m.FadeOut(sub2a), m.FadeOut(zdots3), m.FadeIn(sub2b), m.FadeIn(zdots4), aim(in2, out2, PSI, PSI, true))
scene:play(m.ChangeValue(ziter4, 2, { run_time = 4, rate_func = m.linear }))
scene:wait(1)

zoom_out({ sub2b, zdots4, ruler2, phi_mark, psi_mark, in2, out2, tags2 })

-------------------------------------------------------------------------------
-- Part 3: the same iteration as a cobweb on the graph of f.
local axes = m.Axes({ x_range = { 0, 3.5, 1 }, y_range = { 0, 3.5, 1 }, x_length = 7, y_length = 7 })
axes:move_to({ 0.25, -0.15, 0 })
axes.x_axis:add_numbers({ 1, 2, 3 }, { font_size = 24 })
axes.y_axis:add_numbers({ 1, 2, 3 }, { font_size = 24, direction = m.LEFT })
local graph = axes:plot(g, { x_range = { 0.27, 3.5 }, clip = true, color = m.BLUE, stroke_width = 5 })
local graph_label = m.Tex('y = f(x)', { font_size = 28, color = m.BLUE }):move_to(axes:c2p(1.15, 3.4))
local diagonal = m.DashedLine(axes:c2p(0, 0), axes:c2p(3.5, 3.5), { color = m.GREY_B, stroke_width = 2 })
local diag_label = m.Tex('y = x', { font_size = 28, color = m.GREY_B }):move_to(axes:c2p(3.4, 2.95))

local X0 = 0.5
local web = { axes:c2p(X0, 0) }
local values = { X0 }
do
  local x = X0
  for _ = 1, 8 do
    local y = g(x)
    web[#web + 1] = axes:c2p(x, y)
    web[#web + 1] = axes:c2p(y, y)
    x = y
    values[#values + 1] = x
  end
end
local steps = m.ValueTracker(0)
local cobweb = m.always_redraw(function()
  local s = steps:get_value()
  local n = floor(s)
  local pts = {}
  for i = 1, min(n + 1, #web) do pts[i] = web[i] end
  if n + 2 <= #web then pts[#pts + 1] = lerp(web[n + 1], web[n + 2], s - n) end
  local gr = m.VGroup(m.Dot(web[1], { color = m.RED, radius = 0.07 }))
  if #pts >= 2 then gr:add(m.VMobject(pts, { color = m.YELLOW, stroke_width = 3 })) end
  local k = floor(s / 2 + 1e-6)
  gr:add(tex(string.format('x_{%d} = %s', k, fmt(values[k + 1], 4)), -4.6, { font_size = 30 }))
  return gr
end)
local phi_dot = m.Dot(axes:c2p(PHI, PHI), { color = m.YELLOW, radius = 0.08 })
local phi_label = m.Tex('(\\varphi, \\varphi)', { font_size = 26, color = m.YELLOW }):next_to(phi_dot, m.DR, 0.1)
local x0_label = m.Tex('x_0', { font_size = 26, color = m.RED }):next_to(web[1], m.UP, 0.15)

scene:play(m.Create(axes), m.FadeIn(diagonal), m.FadeIn(diag_label), { run_time = 1 })
scene:play(m.Create(graph), m.Write(graph_label))
scene:play(m.FadeIn(cobweb), m.FadeIn(x0_label), m.FadeIn(phi_dot), m.FadeIn(phi_label))
scene:play(m.ChangeValue(steps, 2, { run_time = 2, rate_func = m.linear }))
scene:play(m.ChangeValue(steps, #web - 1, { run_time = 6, rate_func = m.linear }))
scene:wait(2)

scene:install()
