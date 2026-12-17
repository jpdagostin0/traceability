-- Higher order derivatives
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (Essence of
-- Calculus, chapter 10; scenes in _2017/eoc/footnote.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- f(x) = 0.1 x (x - 4)(x - 8) + 4. First its tangent slides along the graph;
-- then two equal steps dx show the second difference d(df), the amount the
-- second step's rise exceeds the first, and d(df) / dx^2 approaches f''.
-- Finally f, f' and f'' are stacked as position, velocity and acceleration of
-- a point moving along a track.
local m = require 'manim'

local scene = m.Scene({ title = 'Higher order derivatives' })

-- The reader shows the render in a tall column and a 2D scene keeps a fixed
-- height, so the layout is stacked inside a frame 10 units tall and about 8
-- wide.
local FRAME_HEIGHT = 10
function pipeline.conf(t)
  t.camera = { { time = 0, focus = { 0, 0, 0 }, yaw = 0, pitch = 0,
    radius = FRAME_HEIGHT / (2 * math.tan(math.pi / 8)) } }
end
local function fmt(v, places) return m.format_number(v, places or 2) end
local function line(y, tex, opts)
  return m.Tex(tex, opts or { font_size = 32 }):move_to({ 0, y, 0 })
end

local function f(x) return 0.1 * x * (x - 4) * (x - 8) + 4 end
local function df(x) return 0.1 * (3 * x * x - 24 * x + 32) end
local function ddf(x) return 0.6 * x - 2.4 end

-- Part 1: the slope, and how it changes.
local axes = m.Axes({ x_range = { 0, 9, 1 }, y_range = { 0, 9, 1 }, x_length = 6.6, y_length = 5.6 })
axes:move_to({ 0.2, 2.0, 0 })
axes.x_axis:add_numbers({ 2, 4, 6, 8 }, { font_size = 22 })
axes.y_axis:add_numbers({ 2, 4, 6, 8 }, { font_size = 22, direction = m.LEFT })
local graph = axes:plot(f, { color = m.BLUE, stroke_width = 5 })
local graph_label = m.Tex('f(x)', { font_size = 32, color = m.BLUE }):move_to(axes:c2p(3.6, 7.4))

local x = m.ValueTracker(1)
local tangent = m.always_redraw(function()
  local v = x:get_value()
  local p = axes:c2p(v, f(v))
  local d = m.normalize(axes:c2p(v + 1, f(v) + df(v)) - axes:c2p(v, f(v)))
  return m.VGroup(
    m.Line(p - d * 1.4, p + d * 1.4, { color = m.YELLOW, stroke_width = 4 }),
    m.Dot(p, { color = m.YELLOW }),
    line(-1.9, "x = " .. fmt(v), { font_size = 32, color = m.YELLOW }),
    line(-2.75, "f'(x) = " .. fmt(df(v)) .. ",\\quad f''(x) = " .. fmt(ddf(v)), { font_size = 32, color = m.YELLOW })
  )
end)

scene:play(m.Create(axes))
scene:play(m.Create(graph, { run_time = 1.5 }), m.Write(graph_label))
scene:play(m.FadeIn(tangent))
scene:play(m.ChangeValue(x, 8, { run_time = 4 }))
scene:play(m.ChangeValue(x, 6, { run_time = 1.5 }))
scene:play(m.FadeOut(tangent))
scene:remove(unpack(tangent:get_family()))

-- Two steps of size dx from x0 = 6; the dashed line continues the first
-- step's slope, and the green gap is the second difference d(df).
local x0 = 6
local h = m.ValueTracker(1)
local steps = m.always_redraw(function()
  local dx = h:get_value()
  local a, b, c = x0, x0 + dx, x0 + 2 * dx
  local fa, fb, fc = f(a), f(b), f(c)
  local guess = 2 * fb - fa
  local g = m.VGroup(
    m.Line(axes:c2p(a, fa), axes:c2p(b, fa), { color = m.WHITE, stroke_width = 3 }),
    m.Line(axes:c2p(b, fa), axes:c2p(b, fb), { color = m.RED, stroke_width = 4 }),
    m.Line(axes:c2p(b, fb), axes:c2p(c, fb), { color = m.WHITE, stroke_width = 3 }),
    m.Line(axes:c2p(c, fb), axes:c2p(c, guess), { color = m.RED, stroke_width = 4 }),
    m.DashedLine(axes:c2p(a, fa), axes:c2p(c, guess), { color = m.GREY_A, stroke_width = 2 }),
    m.Line(axes:c2p(c, guess), axes:c2p(c, fc), { color = m.GREEN, stroke_width = 6 }),
    m.Dot(axes:c2p(a, fa), { color = m.YELLOW, radius = 0.06 }),
    m.Dot(axes:c2p(b, fb), { color = m.YELLOW, radius = 0.06 }),
    m.Dot(axes:c2p(c, fc), { color = m.YELLOW, radius = 0.06 })
  )
  if dx > 0.45 then
    g:add(m.Tex('d(df)', { font_size = 28, color = m.GREEN }):next_to(axes:c2p(c, (guess + fc) / 2), m.RIGHT, 0.12))
  end
  local second = fc - 2 * fb + fa
  g:add(line(-1.9, 'dx = ' .. fmt(dx) .. ':\\quad df_1 = ' .. fmt(fb - fa, 3) .. ',\\ df_2 = ' .. fmt(fc - fb, 3),
    { font_size = 30 }))
  g:add(line(-2.75, 'd(df) = df_2 - df_1 = ' .. fmt(second, 4), { font_size = 30, color = m.GREEN }))
  g:add(line(-3.65, '\\dfrac{d(df)}{dx^2} = ' .. fmt(second / (dx * dx), 3) ..
    "\\quad\\to\\quad f''(6) = 1.2", { font_size = 30, color = m.GREEN }))
  return g
end)

scene:play(m.FadeIn(steps))
scene:wait(2)
scene:play(m.ChangeValue(h, 0.12, { run_time = 4 }))
scene:wait(1.5)
scene:play(m.FadeOut(steps), m.FadeOut(axes), m.FadeOut(graph), m.FadeOut(graph_label))
scene:remove(unpack(steps:get_family()))

-- Part 2: f, f' and f'' as position, velocity and acceleration.
local function panel(y, y_range, fn, color, tex)
  local ax = m.Axes({ x_range = { 0, 9, 1 }, y_range = y_range, x_length = 5.9, y_length = 2.3 })
  ax:move_to({ 0.75, y, 0 })
  ax.span = { y_range[1], y_range[2] }
  local plot = ax:plot(fn, { color = color, stroke_width = 4 })
  local label = m.Tex(tex, { font_size = 30, color = color }):next_to(ax.y_axis, m.LEFT, 0.25)
  return ax, plot, label
end
local pa, pf, pl = panel(1.75, { 0, 9, 3 }, f, m.BLUE, 's = f')
local va, vf, vl = panel(-0.95, { -2, 6, 2 }, df, m.YELLOW, "v = f'")
local aa, af, al = panel(-3.65, { -3, 3, 1 }, ddf, m.GREEN, "a = f''")
local panels = m.VGroup(pa, pf, pl, va, vf, vl, aa, af, al)

-- The track: position s maps to the horizontal coordinate.
local TRACK_Y = 4.15
local function track_x(s) return -2.2 + s * 5.9 / 9 end
local track = m.VGroup(m.Line({ -2.4, TRACK_Y - 0.2, 0 }, { 3.9, TRACK_Y - 0.2, 0 }, { color = m.GREY_B, stroke_width = 2 }))
for s = 0, 9, 3 do
  track:add(m.Line({ track_x(s), TRACK_Y - 0.3, 0 }, { track_x(s), TRACK_Y - 0.1, 0 }, { color = m.GREY_B, stroke_width = 2 }))
end

local t = m.ValueTracker(0)
local motion = m.always_redraw(function()
  local v = t:get_value()
  local px = track_x(f(v))
  local p = { px, TRACK_Y, 0 }
  local g = m.VGroup(m.Dot(p, { color = m.BLUE, radius = 0.12 }))
  local vel, acc = df(v), ddf(v)
  if math.abs(vel) > 0.05 then
    g:add(m.Arrow(p, { px + 0.25 * vel, TRACK_Y, 0 }, { buff = 0, color = m.YELLOW, stroke_width = 4, max_tip_length_to_length_ratio = 0.4 }))
  end
  if math.abs(acc) > 0.05 then
    g:add(m.Arrow({ px, TRACK_Y + 0.28, 0 }, { px + 0.4 * acc, TRACK_Y + 0.28, 0 },
      { buff = 0, color = m.GREEN, stroke_width = 4, max_tip_length_to_length_ratio = 0.4 }))
  end
  for _, item in ipairs({ { pa, f, m.BLUE }, { va, df, m.YELLOW }, { aa, ddf, m.GREEN } }) do
    local ax, fn, color = item[1], item[2], item[3]
    g:add(m.DashedLine(ax:c2p(v, ax.span[1]), ax:c2p(v, ax.span[2]), { color = m.GREY_B, stroke_width = 1.5 }))
    g:add(m.Dot(ax:c2p(v, fn(v)), { color = color, radius = 0.07 }))
  end
  g:add(m.Tex('t = ' .. fmt(v, 1), { font_size = 30 }):move_to({ -3.1, TRACK_Y - 0.05, 0 }))
  return g
end)

scene:play(m.Create(panels, { run_time = 2 }), m.Create(track))
scene:play(m.FadeIn(motion))
scene:play(m.ChangeValue(t, 9, { run_time = 9, rate_func = m.linear }))
scene:play(m.ChangeValue(t, 4, { run_time = 2 }))
scene:wait(2)

scene:install()
