-- Transformations and the Jacobian
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) multivariable calculus
-- videos for Khan Academy, "The Jacobian determinant" and the local
-- linearity videos before it (scenes in
-- _2015/ka_playgrounds/jacobian_animations.py and transform_article.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A linear map turns the unit square into a parallelogram of area det A.
-- Then the plane moves under f(x, y) = (x + sin y, y + sin x); zooming in
-- on a point, the bent grid looks straight again, a little square becomes a
-- parallelogram spanned by the Jacobian's columns, and its area changes by
-- det J. Finally the camera tilts to show det J as a surface over the plane.
local m = require 'manim'

local sin, cos, floor = math.sin, math.cos, math.floor

local scene = m.ThreeDScene({ title = 'Transformations and the Jacobian' })
local TOP = { phi = 0, theta = -90 * m.DEGREES, zoom = 0.85, focus = { 0, 0, 0 } }
scene:set_camera_orientation(TOP)

local A = { { 3, 1 }, { 0, 2 } }
local lin = m.ValueTracker(0) -- identity (0) to A (1)
local warp = m.ValueTracker(0) -- identity (0) to f (1)
local px = m.ValueTracker(-2) -- the point zoomed in on is (px, 1)
local PY = 1
local H = 0.3 -- side of the little square
local thin = m.ValueTracker(1) -- line widths follow the camera's frame height

--- The image of (x, y) partway through the linear map and the warp.
local function F(x, y, l, w)
  local ax = x + l * ((A[1][1] - 1) * x + A[1][2] * y)
  local ay = y + l * (A[2][1] * x + (A[2][2] - 1) * y)
  return { ax + w * sin(ay), ay + w * sin(ax), 0 }
end

local function mapped_line(x0, y0, x1, y1, n, l, w, opts)
  local pts = {}
  for i = 0, n do
    local s = i / n
    pts[#pts + 1] = F(x0 + (x1 - x0) * s, y0 + (y1 - y0) * s, l, w)
  end
  return m.VMobject(pts, opts)
end

local background = m.always_redraw(function()
  local g, sw = m.VGroup(), thin:get_value()
  for k = -6, 6 do
    g:add(m.Line({ k, -6, 0 }, { k, 6, 0 }, { color = m.GREY_D, stroke_width = sw }))
    g:add(m.Line({ -6, k, 0 }, { 6, k, 0 }, { color = m.GREY_D, stroke_width = sw }))
  end
  return g
end)

local grid = m.always_redraw(function()
  local l, w, th = lin:get_value(), warp:get_value(), thin:get_value()
  local g = m.VGroup()
  local n = w > 0 and 60 or 1
  for k = -5, 5 do
    local c = k == 0 and m.WHITE or m.BLUE_D
    local sw = (k == 0 and 2.5 or 1.6) * th
    g:add(mapped_line(k, -5, k, 5, n, l, w, { color = c, stroke_width = sw }))
    g:add(mapped_line(-5, k, 5, k, n, l, w, { color = c, stroke_width = sw }))
  end
  return g
end)

-- The unit square (first section) or the little square at the point.
local square_size = m.ValueTracker(1)
local square = m.always_redraw(function()
  local l, w, h = lin:get_value(), warp:get_value(), square_size:get_value()
  -- Slides from the origin to the point while it shrinks.
  local s = (1 - h) / (1 - H)
  local x0, y0 = s * px:get_value(), s * PY
  local pts = {}
  local corners = { { x0, y0 }, { x0 + h, y0 }, { x0 + h, y0 + h }, { x0, y0 + h } }
  for c = 1, 4 do
    local a, b = corners[c], corners[c % 4 + 1]
    for i = 0, 7 do
      local s = i / 8
      pts[#pts + 1] = F(a[1] + (b[1] - a[1]) * s, a[2] + (b[2] - a[2]) * s, l, w)
    end
  end
  return m.VMobject(pts, { closed = true, color = m.YELLOW, stroke_width = 2.5 * thin:get_value(), fill_color = m.YELLOW,
    fill_opacity = 0.45 })
end)

-- Basis vectors under the linear map.
local basis = m.always_redraw(function()
  local l = lin:get_value()
  local i, j = F(1, 0, l, 0), F(0, 1, l, 0)
  return m.VGroup(
    m.Arrow3D({ 0, 0, 0 }, i, { color = m.GREEN, stroke_width = 5, tip_length = 0.3 }),
    m.Arrow3D({ 0, 0, 0 }, j, { color = m.RED, stroke_width = 5, tip_length = 0.3 })
  )
end)

-- A dense grid of 9 + 9 short lines around the point.
local dense = m.always_redraw(function()
  local w, x0 = warp:get_value(), px:get_value()
  local g = m.VGroup()
  for k = 0, 8 do
    local o = -0.4 + 0.1 * k
    local c = k == 4 and m.WHITE or m.TEAL_B
    local sw = 3.5 * thin:get_value()
    g:add(mapped_line(x0 + o, PY - 0.4, x0 + o, PY + 0.4, 16, 0, w, { color = c, stroke_width = sw }))
    g:add(mapped_line(x0 - 0.4, PY + o, x0 + 0.4, PY + o, 16, 0, w, { color = c, stroke_width = sw }))
  end
  return g
end)

-- The Jacobian's columns at the point, scaled by the square's side.
local columns = m.always_redraw(function()
  local x0 = px:get_value()
  local p = F(x0, PY, 0, 1)
  local c1 = { p[1] + H, p[2] + H * cos(x0), 0 }
  local c2 = { p[1] + H * cos(PY), p[2] + H, 0 }
  return m.VGroup(
    m.Arrow3D(p, c1, { color = m.GREEN, stroke_width = 1.6, tip_length = 0.06 }),
    m.Arrow3D(p, c2, { color = m.RED, stroke_width = 1.6, tip_length = 0.06 })
  )
end)

-- Labels stay narrow (one or two short lines) so they fit the reader's
-- portrait-shaped render as well as a wide one.
local function label(...)
  local g = m.VGroup()
  for _, tex in ipairs({ ... }) do g:add(m.Tex(tex, { font_size = 30 })) end
  g:arrange(m.DOWN, 0.15)
  g:to_edge(m.UP, 0.3):fix_in_frame()
  return g
end
local lin_label = label('A = \\begin{bmatrix} 3 & 1 \\\\ 0 & 2 \\end{bmatrix}', '\\det A = 3\\cdot 2 - 1\\cdot 0 = 6')
local f_label = label('f(x, y) = \\big(x + \\sin y,\\ y + \\sin x\\big)')
local j_label = label('J(x, y) = \\begin{bmatrix} 1 & \\cos y \\\\ \\cos x & 1 \\end{bmatrix}')
local det1 = label('\\det J(-2, 1) = 1 - \\cos(-2)\\cos 1', '\\approx 1.225')
local det2 = label('\\det J(0, 1) = 1 - \\cos 0 \\cos 1', '\\approx 0.460')
local det_surface_label = label('z = \\det J(x, y) = 1 - \\cos x \\cos y')

-- Section 1: a linear map and its determinant.
scene:add(background)
scene:play(m.FadeIn(grid), m.FadeIn(square), m.FadeIn(basis), { run_time = 1 })
scene:play(m.FadeIn(lin_label))
scene:play(m.ChangeValue(lin, 1, { run_time = 2.5 }))
scene:wait(1.5)
scene:play(m.ChangeValue(lin, 0, { run_time = 1.5 }), m.FadeOut(lin_label))
scene:remove(basis)

-- Section 2: the nonlinear map, and what it looks like up close.
local P1 = F(-2, PY, 0, 1)
scene:play(m.ChangeValue(square_size, H, { run_time = 1 }), m.FadeIn(f_label))
scene:add(dense)
scene:play(m.ChangeValue(warp, 1, { run_time = 3 }))
scene:wait(0.5)
local ZOOM_THIN = 0.85 / 5
scene:move_camera({ zoom = 5, focus = { P1[1] + 0.15, P1[2] + 0.15, 0 }, run_time = 2.5,
  added_anims = { m.FadeOut(f_label), m.FadeIn(j_label), m.ChangeValue(thin, ZOOM_THIN, { run_time = 2.5 }) } })
scene:add(columns)
scene:wait(1)
scene:play(m.FadeOut(j_label), m.FadeIn(det1))
scene:wait(1.5)

-- Section 3: the same at (0, 1), where areas shrink.
local P2 = F(0, PY, 0, 1)
scene:remove(columns)
scene:move_camera({ zoom = 0.85, focus = { 0, 0, 0 }, run_time = 2,
  added_anims = { m.FadeOut(det1), m.ChangeValue(thin, 1, { run_time = 2 }) } })
scene:play(m.ChangeValue(warp, 0, { run_time = 1.5 }))
scene:play(m.ChangeValue(px, 0, { run_time = 1.5 }))
scene:play(m.ChangeValue(warp, 1, { run_time = 2 }))
scene:move_camera({ zoom = 5, focus = { P2[1] + 0.15, P2[2] + 0.15, 0 }, run_time = 2.5,
  added_anims = { m.ChangeValue(thin, ZOOM_THIN, { run_time = 2.5 }) } })
scene:add(columns)
scene:play(m.FadeIn(det2))
scene:wait(1.5)

-- Section 4: det J as a surface over the (unwarped) input plane.
local surface = m.Surface(function(u, v) return { u, v, 1 - cos(u) * cos(v) } end, {
  u_range = { -4, 4 }, v_range = { -4, 4 }, resolution = { 48, 48 },
  color = m.interpolate_color(m.BLUE_E, m.BLACK, 0.3), opacity = 0.9,
})
-- Where det J = 1 (cos x cos y = 0), drawn on the surface: areas keep their size.
local ones = m.VGroup()
for _, c in ipairs({ -math.pi / 2, math.pi / 2 }) do
  ones:add(m.Line({ c, -4, 1 }, { c, 4, 1 }, { color = m.YELLOW, stroke_width = 3 }))
  ones:add(m.Line({ -4, c, 1 }, { 4, c, 1 }, { color = m.YELLOW, stroke_width = 3 }))
end
local d1 = 1 - cos(-2) * cos(1)
local d2 = 1 - cos(0) * cos(1)
local markers = m.VGroup(
  m.Line({ -2, 1, 0 }, { -2, 1, d1 }, { color = m.WHITE, stroke_width = 3 }),
  m.Dot({ -2, 1, d1 }, { color = m.GREEN, radius = 0.12 }),
  m.Line({ 0, 1, 0 }, { 0, 1, d2 }, { color = m.WHITE, stroke_width = 3 }),
  m.Dot({ 0, 1, d2 }, { color = m.RED, radius = 0.12 }),
  m.Tex('1.225', { color = m.GREEN, font_size = 48 }):move_to({ -2, 1, d1 + 0.6 }),
  m.Tex('0.460', { color = m.RED, font_size = 48 }):move_to({ 0, 1, d2 + 0.6 })
)

scene:remove(columns)
scene:move_camera({ zoom = 0.85, focus = { 0, 0, 0 }, run_time = 2,
  added_anims = { m.FadeOut(det2), m.ChangeValue(warp, 0), m.ChangeValue(thin, 1) } })
scene:remove(dense)
scene:move_camera({ phi = 62 * m.DEGREES, theta = -70 * m.DEGREES, zoom = 0.85, focus = { 0, 0, 0.6 },
  run_time = 3, added_anims = { m.Create(surface, { run_time = 3 }), m.FadeIn(det_surface_label),
    m.FadeOut(grid), m.FadeOut(square) } })
scene:play(m.Create(ones, { lag_ratio = 0.05 }), { run_time = 1.5 })
scene:play(m.FadeIn(markers))
scene:begin_ambient_camera_rotation(0.12)
scene:wait(5)
scene:stop_ambient_camera_rotation()

scene:install()
