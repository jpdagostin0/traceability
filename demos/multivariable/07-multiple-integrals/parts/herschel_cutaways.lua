-- The short herschel.py scenes the video cuts to in the middle of
-- TwoProperties, one function each (they play as cutaways from
-- parts/30-two-properties.lua): IndependentCoordinates, ShowPointR0,
-- RescaleG, ShowXYCoordinate, ManyDifferentFs, VariableInputs,
-- RationalNumbers, VariableC and VariableCWithF.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/herschel.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Changes for the port: fewer random iterations (4 darts, 6 input pairs)
-- and rationals with denominators below 40 (the source: 100), so the
-- scenes fit the narration and stay light.
local m = require 'manim'
local H = require 'parts.herschel'

local exp, cos, atan2, sqrt, PI = math.exp, math.cos, math.atan2, math.sqrt, math.pi
local X = {}

local function triangle(direction, color)
  -- manimgl's ArrowTip scaled 0.5, pointing along `direction`.
  local t = m.Triangle({ color = color, fill_color = color, fill_opacity = 1, stroke_width = 0 })
  t:set_height(0.2)
  t:rotate(atan2(direction[2], direction[1]) - PI / 2)
  return t
end

--- IndependentCoordinates: random darts, the x and y found separately.
function X.independent_coordinates(scene)
  local plane = H.get_plane()
  scene:add(plane, H.get_dartboard(plane, 0.15))
  local normal = H.normals(11)
  for _ = 1, 4 do
    local x, y = normal(0.5), normal(0.5)
    local x_tip = triangle(y < 0 and m.DOWN or m.UP, m.BLUE)
    local y_tip = triangle(x < 0 and m.LEFT or m.RIGHT, m.YELLOW)
    x_tip:move_to(plane:c2p(0, 0), y < 0 and m.DOWN or m.UP):set_opacity(0)
    y_tip:move_to(plane:c2p(0, 0), x < 0 and m.LEFT or m.RIGHT):set_opacity(0)
    scene:add(x_tip, y_tip)
    local p = plane:c2p(x, y)
    scene:play(m.LaggedStart(
      m.ApplyMethod(x_tip, function(t) t:set_x(p[1]):set_opacity(1) end),
      m.ApplyMethod(y_tip, function(t) t:set_y(p[2]):set_opacity(1) end),
      { lag_ratio = 0.5 }
    ))
    local lines = m.VGroup(
      m.DashedLine(plane:c2p(x, 0), p, { color = m.WHITE, stroke_width = 2, dash_length = 0.05 }),
      m.DashedLine(plane:c2p(0, y), p, { color = m.WHITE, stroke_width = 2, dash_length = 0.05 })
    )
    local dot = m.VGroup(m.Dot(p, { color = m.YELLOW, radius = 0.06 }), m.Dot(p, { color = m.YELLOW, radius = 0.15, opacity = 0.3 }))
    scene:play(m.Create(lines[1]), m.Create(lines[2]), m.FadeIn(dot), { run_time = 0.5 })
    scene:wait(0.5)
    scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(x_tip, y_tip, lines, dot), { run_time = 1 }))
  end
end

--- ShowPointR0: the point (x, y) turned onto the x axis is (r, 0).
function X.show_point_r0(scene)
  local plane = H.get_plane()
  scene:add(plane, H.get_dartboard(plane, 0.15))
  local x, y = 0.7, 0.5
  local r = sqrt(x * x + y * y)
  local o = plane:c2p(0, 0)
  local dot = m.Dot(plane:c2p(x, y), { radius = 0.05 })
  local r_line = m.Line(o, dot:get_center(), { color = m.RED, stroke_width = 3 })
  local coord_label = H.tex('({x}, {y})'):next_to(dot, m.UR, m.SMALL_BUFF)
  local new_label = H.tex('({r}, {0})', nil):next_to(plane:c2p(r, 0), m.UR, m.SMALL_BUFF)
  local angle = atan2(y, x)
  scene:add(r_line, dot, coord_label)
  scene:wait()
  scene:play(
    m.Rotate(r_line, -angle, { about_point = o }),
    m.Rotate(dot, -angle, { about_point = o }),
    m.ReplacementTransform(coord_label, new_label),
    { run_time = 3 }
  )
  scene:wait()
end

--- RescaleG: g(0) need not be 1; we rescale later anyway.
function X.rescale_g(scene)
  local function g(x) return 0.5 * exp(-x ^ 4 + x ^ 2) end
  local axes = m.Axes({ x_range = { -2, 2, 1 }, y_range = { 0, 1, 0.25 }, width = 6, height = 3 })
  axes.x_axis:add_numbers()
  scene:add(axes)
  local curve = axes:plot(g, { color = m.BLUE, stroke_width = 3 })
  local tall = curve:copy():stretch(1 / g(0), 2, { about_point = axes:c2p(0, 0) })
  local labels = { m.TexText('$g(0) \\ne 1$', { font_size = 36 }), m.TexText('$g(0) = 1$', { font_size = 36 }),
    m.TexText('Later we', '\\\\', 're-scale anyway', { font_size = 36 }) }
  local curves = { curve, tall, curve }
  for i, label in ipairs(labels) do label:next_to(curves[i]:get_top(), m.UR) end
  local saved = curve:copy()
  scene:play(m.Create(curve), m.FadeIn(labels[1], { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.Transform(curve, tall), m.FadeTransform(labels[1], labels[2]))
  scene:wait(2)
  scene:play(m.Transform(curve, saved), m.FadeTransform(labels[2], labels[3]))
  local area = axes:get_area_under_graph(axes:plot(g), { x_range = { -2, 2 } }):set_fill(m.BLUE, 0.5):set_stroke(nil, 0)
  scene:play(m.FadeIn(area))
  scene:wait()
end

--- ShowXYCoordinate: a point's x, y and distance r.
function X.show_xy_coordinate(scene)
  local plane = H.get_plane()
  scene:add(plane, H.get_dartboard(plane, 0.15))
  local x, y = -1.5, 0.5
  local o = plane:c2p(0, 0)
  local dot = m.Dot(plane:c2p(x, y), { color = m.TEAL })
  local r_line = m.Line(o, dot:get_center(), { color = m.RED, stroke_width = 3 })
  local x_line = m.Line(o, plane:c2p(x, 0), { color = m.BLUE, stroke_width = 5 })
  local y_line = m.Line(plane:c2p(x, 0), plane:c2p(x, y), { color = m.YELLOW, stroke_width = 5 })
  local x_label = m.Tex('x', { color = m.BLUE }):next_to(x_line, m.DOWN, m.SMALL_BUFF)
  local y_label = m.Tex('y', { color = m.YELLOW }):next_to(y_line, m.LEFT, m.SMALL_BUFF)
  local r_label = m.Tex('r', { color = m.RED }):next_to(r_line:get_center(), m.UR, m.SMALL_BUFF)
  scene:play(m.FadeIn(dot), m.Create(x_line), m.FadeIn(x_label, { shift = 0.5 * m.LEFT }))
  scene:play(m.Create(y_line), m.FadeIn(y_label, { shift = 0.5 * m.UP }))
  scene:wait()
  scene:play(m.Create(r_line), m.FadeIn(r_label, { shift = 0.3 * m.LEFT }))
  scene:wait()
end

--- ManyDifferentFs: f could have been anything.
function X.many_different_fs(scene)
  local axes = m.Axes({ x_range = { 0, 4, 1 }, y_range = { 0, 1, 0.25 }, width = 6, height = 3 })
  axes.x_axis:add_numbers()
  scene:add(axes)
  local fs = {
    function(x) return exp(-x * x) end,
    function(x) return 1 / (1 + x * x) end,
    function(x) return exp(-x) end,
    function(x) return 0.5 * exp(-x ^ 4 + x ^ 2) end,
    function(x) return cos(x) ^ 2 / (x + 1) end,
    function(x) return 0.5 * x * x * exp(-x) end,
  }
  local names = { 'e^{-x^2}', '1 \\over (1 + x^2)', 'e^{-x}', '\\frac{1}{2} e^{-x^4 + x^2}', '\\cos^2(x) \\over (x + 1)',
    '\\frac{1}{2} x^2 e^{-x}' }
  local curve = axes:plot(fs[1], { color = m.RED, stroke_width = 3 })
  local name = m.Tex(names[1]):move_to(axes:get_top())
  scene:play(m.Create(curve), m.FadeIn(name, { shift = 0.5 * m.UP }))
  scene:wait()
  for i = 2, 6 do
    local new_name = m.Tex(names[i]):move_to(axes:get_top())
    scene:play(m.Transform(curve, axes:plot(fs[i], { color = m.RED, stroke_width = 3 })), m.FadeTransform(name, new_name))
    name = new_name
    scene:wait(0.5)
  end
end

--- VariableInputs: the key equation holds for every x and y.
function X.variable_inputs(scene)
  local x_tracker, y_tracker = m.ValueTracker(1.0), m.ValueTracker(1.0)
  local equation = m.always_redraw(function()
    local x = string.format('{\\textcolor{#58C4DD}{%.2f}}', x_tracker:get_value())
    local y = string.format('{\\textcolor{#FFFF00}{%.2f}}', y_tracker:get_value())
    return m.Tex('f(\\sqrt{(' .. x .. ')^2 + (' .. y .. ')^2}) = f(' .. x .. ')f(' .. y .. ')')
  end)
  scene:add(equation)
  local _, uniform = H.normals(5)
  for _ = 1, 6 do
    scene:play(m.ChangeValue(x_tracker, uniform() * 10))
    scene:play(m.ChangeValue(y_tracker, uniform() * 10))
    scene:wait(0.5)
  end
end

--- RationalNumbers: the rationals, dense in [0, 1], then the real line.
function X.rational_numbers(scene)
  local interval = m.NumberLine({ x_range = { 0, 1, 1 }, length = 10, include_tip = false })
  interval:center()
  interval:add_numbers({ 0, 1 }, { font_size = 36, num_decimal_places = 0, include_zero = true })
  scene:add(interval)
  local max_n = 40
  local lines, labels = {}, {}
  local function gcd(a, b) while b > 0 do a, b = b, a % b end return a end
  for n = 2, max_n - 1 do
    for k = 1, n - 1 do
      if gcd(n, k) == 1 then
        local color = m.interpolate_color(m.BLUE, m.TEAL, (n - 2) / (max_n - 3))
        local line = m.Line(m.DOWN, m.UP, { color = color, stroke_width = 4 / sqrt(n) })
        line:set_height(2 / n)
        line:move_to(interval:n2p(k / n))
        lines[#lines + 1] = line
        if n < 15 then
          local frac = m.Tex('{' .. k .. ' \\over ' .. n .. '}')
          frac:set_height(1.5 / n)
          frac:next_to(line, m.UP, m.SMALL_BUFF)
          labels[#lines] = frac
        end
      end
    end
  end
  local function group(i, j, with_labels)
    local g = m.VGroup()
    for k = i, math.min(j, #lines) do
      g:add(lines[k])
      if with_labels and labels[k] then g:add(labels[k]) end
    end
    return g
  end
  for _, r in ipairs({ { 1, 9 }, { 10, 27 }, { 28, 57 } }) do
    scene:play(m.LaggedStartMap(m.FadeIn, group(r[1], r[2], true), { lag_ratio = 0.75, rate_func = m.linear, run_time = 3 }))
  end
  local rest = group(58, #lines)
  scene:play(m.LaggedStartMap(m.FadeIn, rest, { lag_ratio = 0.75, run_time = 6, rate_func = m.rush_into }))
  scene:wait()
  local all_labels = m.VGroup()
  for _, l in pairs(labels) do all_labels:add(l) end
  local real_line = m.Line(interval:n2p(0), interval:n2p(1), { color = m.TEAL, stroke_width = 3 })
  local all_lines = group(1, #lines)
  scene:play(
    m.ApplyMethod(all_lines, function(g) for _, l in ipairs(g.submobjects) do l:rotate(-PI / 2) end end, { run_time = 3 }),
    m.FadeOut(all_labels, { run_time = 1 })
  )
  scene:play(m.Create(real_line))
  scene:wait()
end

--- VariableC (and VariableCWithF with `squared`): e^{cx} (or e^{cx^2}) as c
--- moves along a little number line.
function X.variable_c(scene, squared)
  local c_tracker = m.ValueTracker(1)
  local get_c = function() return c_tracker:get_value() end
  local axes
  if squared then
    axes = m.Axes({ x_range = { -4, 4, 1 }, y_range = { 0, 2, 1 }, width = 8, height = 3 })
    axes:center():shift(0.5 * m.DOWN)
  else
    axes = m.Axes({ x_range = { -1, 5, 1 }, y_range = { 0, 4, 1 }, width = 6, height = 4 })
  end
  scene:add(axes)
  local f = squared and function(x, c) return exp(c * x * x) end or function(x, c) return exp(c * x) end
  local curve = m.always_redraw(function()
    return axes:plot(function(x) return f(x, get_c()) end, { color = m.RED, stroke_width = 3, clip = true })
  end)
  local label = H.tex(squared and 'e^{{c}{x}^2}' or 'e^{{c}{x}}', nil)
  if squared then label:next_to(axes:c2p(0, 2), m.LEFT) else label:next_to(axes:c2p(0, 2.7), m.RIGHT) end
  local interval = m.NumberLine({ x_range = { -1, 1, 0.25 }, length = 3, tick_size = 0.05, include_tip = false })
  interval:add_numbers({ -1, 0, 1 }, { num_decimal_places = 1, font_size = 16, include_zero = true })
  interval:move_to(axes, m.UR):shift(0.5 * m.DOWN)
  local c_group = m.always_redraw(function()
    local p = interval:n2p(get_c())
    local tip = triangle(m.DOWN, m.RED):move_to(p, m.DOWN)
    local text = H.tex(string.format('{c} = %.2f', get_c()), { font_size = 36 }):next_to(tip, m.UP, m.SMALL_BUFF, m.LEFT)
    return m.VGroup(tip, text)
  end)
  scene:add(curve, label, interval, c_group)
  local values = squared and { -1.0, -0.3, 0.1, -0.5, -1.0 } or { 0.5, -1.0, -0.5, 0.25, -0.2, 0.3 }
  for _, c in ipairs(values) do
    scene:play(m.ChangeValue(c_tracker, c, { run_time = 2 }))
    scene:wait(0.5)
  end
end

return X
