-- Derivative formulas through geometry
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry" (Essence
-- of Calculus, chapter 3; scenes in _2017/eoc/chapter3.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Four nudges, four derivatives: a square of side x grows by two strips and
-- a corner (d(x^2) = 2x dx + dx^2); a cube grows by three slabs, three rods
-- and a tiny cube (d(x^3) = 3x^2 dx + ...); a rectangle of area 1 trades a
-- strip on its side for one on its top (d(1/x) = -dx/x^2); and a point on
-- the unit circle rises by about cos(theta) dtheta (d(sin) = cos dtheta).
local m = require 'manim'
local box = require 'box'

local scene = m.ThreeDScene({ title = 'Derivative formulas through geometry' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES })

--- FadeOut for each mobject, then the options (a FadeOut of a new group
--- would leave members added one by one on screen).
local function fade_out(list, opts)
  local anims = {}
  for i, mob in ipairs(list) do anims[i] = m.FadeOut(mob) end
  anims[#anims + 1] = opts or { run_time = 1 }
  return unpack(anims)
end

-- Everything 2D stays inside x = -5.3 .. 5.3, what a 4:3 figure shows.
local LEFT_EDGE = -5.1
local TEXT_X = 0.2

-- Part 1: the square. x is 3.2 units, dx 0.4 (exaggerated).
local X, DX = 3.2, 0.4
local corner = m.vec(-4.5, -2.9, 0)
local function rect(x0, y0, w, h, color, opacity)
  return m.Polygon(corner + m.vec(x0, y0, 0), corner + m.vec(x0 + w, y0, 0), corner + m.vec(x0 + w, y0 + h, 0),
    corner + m.vec(x0, y0 + h, 0), { color = color, fill_color = color, fill_opacity = opacity or 0.75, stroke_width = 2 })
end
local square = rect(0, 0, X, X, m.BLUE)
local sq_label = m.Tex('x^2', { font_size = 48 }):move_to(square:get_center())
local bottom = m.Brace(m.Line(corner, corner + m.vec(X, 0, 0)), m.DOWN)
local bottom_label = bottom:get_tex('x')
local left = m.Brace(m.Line(corner, corner + m.vec(0, X, 0)), m.LEFT)
local left_label = left:get_tex('x')
local right_strip = rect(X, 0, DX, X, m.YELLOW)
local top_strip = rect(0, X, X, DX, m.YELLOW)
local tiny = rect(X, X, DX, DX, m.RED)
local dx_label = m.Tex('dx', { font_size = 32, color = m.YELLOW }):next_to(right_strip, m.DOWN, m.SMALL_BUFF)
local dx_label2 = m.Tex('dx', { font_size = 32, color = m.YELLOW }):next_to(top_strip, m.LEFT, m.SMALL_BUFF)
local strip_label = m.Tex('x\\,dx', { font_size = 30 }):move_to(right_strip:get_center()):rotate(math.pi / 2)
local strip_label2 = m.Tex('x\\,dx', { font_size = 30 }):move_to(top_strip:get_center())

local f_label = m.Tex('f(x) = x^2', { font_size = 44 }):move_to(m.vec(TEXT_X, 3.2, 0), m.LEFT)
local df = m.Tex('df = 2x\\,dx + (dx)^2', { font_size = 40 })
  :next_to(f_label, m.DOWN, m.MED_LARGE_BUFF):align_to(f_label, m.LEFT)
local ratio = m.Tex('\\frac{df}{dx} = 2x + dx \\;\\to\\; 2x', { font_size = 36, color = m.YELLOW })
  :next_to(df, m.DOWN, m.MED_LARGE_BUFF):align_to(f_label, m.LEFT)

scene:play(m.DrawBorderThenFill(square), m.Write(f_label))
scene:play(m.GrowFromCenter(bottom), m.Write(bottom_label), m.GrowFromCenter(left), m.Write(left_label),
  m.Write(sq_label))
scene:play(m.FadeIn(right_strip), m.FadeIn(top_strip), m.FadeIn(tiny), m.Write(dx_label), m.Write(dx_label2))
scene:play(m.Write(strip_label), m.Write(strip_label2))
scene:play(m.Write(df))
scene:play(m.Indicate(tiny, { color = m.RED }), { run_time = 1.2 })
scene:play(m.Write(ratio))
scene:wait(1)

local part1 = { square, sq_label, bottom, bottom_label, left, left_label, right_strip, top_strip, tiny, dx_label,
  dx_label2, strip_label, strip_label2, f_label, df, ratio }
scene:play(fade_out(part1))

-- Part 2: the cube of side x = 2, grown by dx = 0.4. `gap` pulls the new
-- pieces away from the cube so each can be seen.
local C, D = 2, 0.4
local gap = m.ValueTracker(0)
local grown = m.ValueTracker(0)
local cube = box.box({ 0, 0, 0 }, { C, C, C }, m.BLUE_D)
local pieces = m.always_redraw(function()
  local g, a = gap:get_value(), grown:get_value()
  local d = D * a
  if d < 1e-3 then return m.VGroup() end
  local function at(o, s, color, dir)
    return box.box({ o[1] + g * dir[1], o[2] + g * dir[2], o[3] + g * dir[3] }, s, color)
  end
  return m.VGroup(
    at({ C, 0, 0 }, { d, C, C }, m.YELLOW, { 1, 0, 0 }),
    at({ 0, C, 0 }, { C, d, C }, m.YELLOW, { 0, 1, 0 }),
    at({ 0, 0, C }, { C, C, d }, m.YELLOW, { 0, 0, 1 }),
    at({ C, C, 0 }, { d, d, C }, m.RED, { 1, 1, 0 }),
    at({ C, 0, C }, { d, C, d }, m.RED, { 1, 0, 1 }),
    at({ 0, C, C }, { C, d, d }, m.RED, { 0, 1, 1 }),
    at({ C, C, C }, { d, d, d }, m.PURPLE, { 1, 1, 1 })
  )
end)
local edge_labels = m.VGroup(
  m.Tex('x', { font_size = 40 }):move_to(m.vec(C / 2, -0.35, 0)),
  m.Tex('x', { font_size = 40 }):move_to(m.vec(-0.35, C / 2, 0)),
  m.Tex('x', { font_size = 40 }):move_to(m.vec(-0.3, -0.3, C / 2))
)
local cube_eq = m.VGroup(
  m.Tex('f(x) = x^3', { font_size = 40 }),
  m.Tex('df = 3x^2\\,dx + 3x\\,(dx)^2 + (dx)^3', { font_size = 36 }),
  m.Tex('\\frac{df}{dx} \\to 3x^2', { font_size = 40, color = m.YELLOW })
):arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT }):move_to(m.vec(LEFT_EDGE, 2.7, 0), m.LEFT)
cube_eq:fix_in_frame()
scene:add_fixed_in_frame_mobjects(cube_eq:get(1))

scene:move_camera({ phi = 65 * m.DEGREES, theta = -40 * m.DEGREES, focus = { 1.2, 1.2, 0.9 }, zoom = 1.05,
  run_time = 2.5, added_anims = { m.FadeIn(cube), m.FadeIn(edge_labels) } })
scene:add(pieces)
scene:play(m.ChangeValue(grown, 1, { run_time = 1.5 }))
scene:play(m.ChangeValue(gap, 0.6, { run_time = 1.5 }))
scene:play(m.FadeIn(cube_eq:get(2)))
scene:move_camera({ theta = -5 * m.DEGREES, run_time = 3.5 })
scene:play(m.FadeIn(cube_eq:get(3)))
scene:play(m.ChangeValue(gap, 0, { run_time = 1.5 }))
scene:wait(0.5)

-- Part 3: a rectangle of area 1, width x and height 1/x (2 units per unit).
scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, focus = { 0, 0, 0 }, zoom = 1, run_time = 2,
  added_anims = { m.FadeOut(cube), m.FadeOut(pieces), m.FadeOut(edge_labels), m.FadeOut(cube_eq:get(1)), m.FadeOut(cube_eq:get(2)),
    m.FadeOut(cube_eq:get(3)) } })
scene:remove(pieces, cube)

local U = 2
local o3 = m.vec(-4.4, -2.8, 0)
local x = m.ValueTracker(1)
local h = m.ValueTracker(0)
local recip = m.always_redraw(function()
  local a, d = x:get_value(), h:get_value()
  local function r(x0, y0, x1, y1, color, op)
    return m.Polygon(o3 + m.vec(x0 * U, y0 * U, 0), o3 + m.vec(x1 * U, y0 * U, 0), o3 + m.vec(x1 * U, y1 * U, 0),
      o3 + m.vec(x0 * U, y1 * U, 0), { color = color, fill_color = color, fill_opacity = op, stroke_width = 2 })
  end
  local g = m.VGroup()
  if d > 1e-3 then
    local b = a + d
    g:add(r(0, 0, a, 1 / b, m.BLUE, 0.75))
    g:add(r(0, 1 / b, a, 1 / a, m.RED, 0.8))
    g:add(r(a, 0, b, 1 / b, m.YELLOW, 0.8))
  else
    g:add(r(0, 0, a, 1 / a, m.BLUE, 0.75))
  end
  g:add(m.Tex('x', { font_size = 36 }):move_to(o3 + m.vec(a * U / 2, -0.35, 0)))
  g:add(m.Tex('\\tfrac1x', { font_size = 36 }):move_to(o3 + m.vec(-0.0, 1 / a * U / 2, 0), m.RIGHT):shift(m.LEFT * 0.1))
  g:add(m.Tex('\\text{area} = 1', { font_size = 32 }):move_to(o3 + m.vec(a * U / 2, 0.5 / (a + d) * U, 0)))
  return g
end)
local recip_eq = m.VGroup(
  m.Tex('f(x) = \\tfrac1x', { font_size = 40 }),
  m.Tex('\\tfrac{1}{x+dx}\\,dx = x \\cdot \\bigl(-d(\\tfrac1x)\\bigr)', { font_size = 34 }),
  m.Tex('\\frac{d(1/x)}{dx} = -\\frac{1}{x(x+dx)} \\;\\to\\; -\\frac{1}{x^2}', { font_size = 38, color = m.YELLOW })
):arrange(m.DOWN, 0.35, { aligned_edge = m.LEFT }):move_to(m.vec(LEFT_EDGE, 2.3, 0), m.LEFT)

scene:play(m.FadeIn(recip), m.Write(recip_eq:get(1)))
scene:play(m.ChangeValue(x, 2, { run_time = 2.5 }))
scene:play(m.ChangeValue(h, 0.25, { run_time = 1.5 }))
scene:play(m.Write(recip_eq:get(2)))
scene:play(m.Write(recip_eq:get(3)))
scene:wait(1.5)
scene:play(fade_out({ recip, recip_eq:get(1), recip_eq:get(2), recip_eq:get(3) }))

-- Part 4: the unit circle (radius 2.3 units) and sin(theta).
local R = 2.3
local c4 = m.vec(-2.6, -0.9, 0)
local theta = m.ValueTracker(0.35)
local dtheta = m.ValueTracker(0)
local circle = m.Circle({ radius = R, arc_center = c4, color = m.GREY_B, stroke_width = 3 })
local axes4 = m.VGroup(
  m.Line(c4 + m.vec(-R - 0.3, 0, 0), c4 + m.vec(R + 0.3, 0, 0), { color = m.GREY_C, stroke_width = 2 }),
  m.Line(c4 + m.vec(0, -R - 0.3, 0), c4 + m.vec(0, R + 0.3, 0), { color = m.GREY_C, stroke_width = 2 })
)
local function on_circle(a) return c4 + m.vec(R * math.cos(a), R * math.sin(a), 0) end
local unit = m.always_redraw(function()
  local a, d = theta:get_value(), dtheta:get_value()
  local p = on_circle(a)
  local g = m.VGroup(
    m.Line(c4, p, { color = m.WHITE, stroke_width = 3 }),
    m.Arc({ radius = 0.5, start_angle = 0, angle = a, arc_center = c4, color = m.WHITE, stroke_width = 2 }),
    m.Line(m.vec(p[1], c4[2], 0), p, { color = m.GREEN, stroke_width = 5 }),
    m.Dot(p, { color = m.YELLOW, radius = 0.07 }),
    m.Tex('\\theta', { font_size = 32 }):move_to(c4 + m.vec(0.75 * math.cos(a / 2), 0.75 * math.sin(a / 2), 0)),
    m.Tex('\\sin\\theta', { font_size = 32, color = m.GREEN }):next_to(m.vec(p[1], (c4[2] + p[2]) / 2, 0), m.RIGHT, 0.1)
  )
  if d > 1e-3 then
    local q = on_circle(a + d)
    local corner4 = m.vec(q[1], p[2], 0)
    g:add(m.Arc({ radius = R, start_angle = a, angle = d, arc_center = c4, color = m.YELLOW, stroke_width = 6 }))
    g:add(m.Line(p, corner4, { color = m.GREY_A, stroke_width = 2 }))
    g:add(m.Line(corner4, q, { color = m.RED, stroke_width = 5 }))
    g:add(m.Dot(q, { color = m.YELLOW, radius = 0.06 }))
    -- The labels fade out as the nudge becomes too small to label.
    local fade = math.min(1, (d - 0.05) / 0.15)
    if fade > 0 then
      g:add(m.Tex('d\\theta', { font_size = 30, color = m.YELLOW })
        :move_to(on_circle(a + d / 2) + m.vec(math.cos(a + d / 2), math.sin(a + d / 2), 0) * 0.35):set_opacity(fade))
      g:add(m.Tex('d(\\sin\\theta)', { font_size = 28, color = m.RED })
        :next_to(m.vec(q[1], (p[2] + q[2]) / 2, 0), m.LEFT, 0.1):set_opacity(fade))
    end
  end
  return g
end)
local sin_eq = m.always_redraw(function()
  local a, d = theta:get_value(), dtheta:get_value()
  local rows = m.VGroup(
    m.Tex(string.format('\\theta = %.2f', a), { font_size = 34 }),
    m.Tex(string.format('d\\theta = %.3f', d), { font_size = 34, color = m.YELLOW })
  )
  if d > 1e-3 then
    rows:add(m.Tex(string.format('\\frac{d(\\sin\\theta)}{d\\theta} = %.3f', (math.sin(a + d) - math.sin(a)) / d),
      { font_size = 34, color = m.RED }))
  end
  rows:add(m.Tex(string.format('\\cos\\theta = %.3f', math.cos(a)), { font_size = 34, color = m.BLUE }))
  return rows:arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT }):move_to(m.vec(1.6, 0.6, 0), m.LEFT)
end)
local sin_result = m.Tex('\\frac{d}{d\\theta} \\sin\\theta = \\cos\\theta', { font_size = 38, color = m.YELLOW })
  :move_to(m.vec(1.6, -2.4, 0), m.LEFT)

scene:play(m.Create(axes4), m.Create(circle), { run_time = 1.2 })
scene:play(m.FadeIn(unit), m.FadeIn(sin_eq))
scene:play(m.ChangeValue(theta, 0.8, { run_time = 1.5 }))
scene:play(m.ChangeValue(dtheta, 0.35, { run_time = 1.5 }))
scene:wait(1)
scene:play(m.ChangeValue(dtheta, 0.01, { run_time = 2.5 }))
scene:play(m.Write(sin_result))
scene:play(m.ChangeValue(theta, 1.4, { run_time = 2.5 }))
scene:wait(1.5)

scene:install()

-- Flat shading keeps text and 2D shapes in their true colours; box.lua
-- shades the cube's faces itself.
local conf = pipeline.conf
function pipeline.conf(t)
  conf(t)
  t.view.shading = 'flat'
end
