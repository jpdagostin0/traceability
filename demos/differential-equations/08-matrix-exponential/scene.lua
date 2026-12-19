-- The matrix exponential
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (scenes in _2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Romeo and Juliet's coupled system x' = -y, y' = x, shown as two love meters
-- and as a point circling in the state plane. Then the partial sums of the
-- series e^{pi J} = sum (pi J)^k / k! carry a vector along a spiral that
-- settles on -v. Then e^{tJ} turns the whole plane, its columns marking where
-- the basis vectors go. Last, a gallery of flows (saddle, shear, damped
-- rotation, growing spiral): particles follow the field v' = Av and a unit
-- square rides along as e^{At}, with the eigenvalues beside it.

local m = require 'manim'
local sin, cos, exp, sqrt, floor = math.sin, math.cos, math.exp, math.sqrt, math.floor
local PI = math.pi

local scene = m.Scene({ title = 'The matrix exponential', fit = 'contain' })
scene:describe('Two love meters rise and fall while a dot circles in a plane; a zigzag path of partial sums ' ..
  'closes in on a point; a grid turns half a revolution; then arrows of four vector fields with dots ' ..
  'flowing along them and a square stretched by each flow.')

local X_COLOR, Y_COLOR = m.PINK, m.BLUE
local COL1, COL2 = m.GREEN, m.RED

--- e^{At} for a 2x2 matrix A (rows), by scaling and squaring its series.
local function expm(A, t)
  local a, b, c, d = A[1][1] * t, A[1][2] * t, A[2][1] * t, A[2][2] * t
  local n = math.max(math.abs(a) + math.abs(b), math.abs(c) + math.abs(d))
  local sq = 0
  while n > 0.5 do n = n / 2; sq = sq + 1 end
  local f = 2 ^ -sq
  a, b, c, d = a * f, b * f, c * f, d * f
  local ra, rb, rc, rd = 1, 0, 0, 1   -- sum
  local pa, pb, pc, pd = 1, 0, 0, 1   -- current term
  for k = 1, 14 do
    pa, pb, pc, pd = (pa * a + pb * c) / k, (pa * b + pb * d) / k, (pc * a + pd * c) / k, (pc * b + pd * d) / k
    ra, rb, rc, rd = ra + pa, rb + pb, rc + pc, rd + pd
  end
  for _ = 1, sq do
    ra, rb, rc, rd = ra * ra + rb * rc, ra * rb + rb * rd, rc * ra + rd * rc, rc * rb + rd * rd
  end
  return ra, rb, rc, rd
end

-- The state plane on the right.
local U = 0.72
local plane = m.NumberPlane({
  x_range = { -4.5, 4.5, 1 }, y_range = { -4.5, 4.5, 1 }, x_length = 9 * U, y_length = 9 * U,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.45 },
})
plane:move_to({ 3.4, -0.35, 0 })
local O = plane:c2p(0, 0)
local function P(x, y) return { O[1] + U * x, O[2] + U * y, 0 } end
local x_axis_label = m.Tex('x', { font_size = 32, color = X_COLOR }):next_to(P(4.5, 0), m.RIGHT, 0.1)
local y_axis_label = m.Tex('y', { font_size = 32, color = Y_COLOR }):next_to(P(0, 4.5), m.RIGHT, 0.1)
local axis_labels = m.VGroup(x_axis_label, y_axis_label)

local LEFT_X = -4.1

--- A 2x2 matrix of numbers with two decimals, centred at `center`: static
--- brackets around phantom entries, and one cached Tex per number (a TeX
--- string per frame would be typeset anew every frame).
local function num(v)
  if math.abs(v) < 0.005 then v = 0 end
  return string.format('%.2f', v)
end
local BRACKETS = m.Tex([[\begin{bmatrix} \phantom{-0.00} & \phantom{-0.00} \\ \phantom{-0.00} & \phantom{-0.00} \end{bmatrix}]],
  { font_size = 36 })
local function number_matrix(a, b, c, d, center, c1, c2)
  local br = BRACKETS:copy():move_to(center)
  local w, h = br:get_width(), br:get_height()
  local g = m.VGroup(br)
  for i, e in ipairs({ { a, -1, 1, c1 }, { b, 1, 1, c2 }, { c, -1, -1, c1 }, { d, 1, -1, c2 } }) do
    g:add(m.Tex(num(e[1]), { font_size = 36, color = e[4] }):move_to({ center[1] + e[2] * w * 0.22, center[2] + e[3] * h * 0.22, 0 }))
  end
  return g
end

------------------------------------------------------------------------------
-- 1. Romeo and Juliet.
local system = m.VGroup(
  m.Tex([[\frac{dx}{dt} = -y]], { font_size = 40 }),
  m.Tex([[\frac{dy}{dt} = \phantom{-}x]], { font_size = 40 })
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT })
system:move_to({ LEFT_X, 2.6, 0 })
system[1]:set_color(X_COLOR)
system[2]:set_color(Y_COLOR)

local R0 = 2.5
local love = m.ValueTracker(0)
local METER_Y, METER_SCALE = -1.0, 0.8
local meters_static = m.VGroup()
for i, info in ipairs({ { -5.6, 'Juliet', 'x', X_COLOR }, { -2.6, 'Romeo', 'y', Y_COLOR } }) do
  local cx = info[1]
  meters_static:add(m.Rectangle({ width = 0.9, height = 2 * R0 * METER_SCALE + 0.3, stroke_color = m.GREY_B,
    stroke_width = 2 }):move_to({ cx, METER_Y, 0 }))
  meters_static:add(m.Line({ cx - 0.55, METER_Y, 0 }, { cx + 0.55, METER_Y, 0 }, { color = m.GREY_B, stroke_width = 2 }))
  meters_static:add(m.Text(info[2], { font_size = 26, color = info[4] }):next_to({ cx, METER_Y - R0 * METER_SCALE - 0.15, 0 }, m.DOWN, 0.15))
  meters_static:add(m.Tex(info[3], { font_size = 34, color = info[4] }):next_to({ cx + 0.45, METER_Y + R0 * METER_SCALE, 0 }, m.RIGHT, 0.12))
end
local love_words = m.Text('love for the other', { font_size = 22, color = m.GREY_B })
love_words:move_to({ -4.1, METER_Y + R0 * METER_SCALE + 0.55, 0 })

local function rj_state(t) return R0 * cos(t), R0 * sin(t) end
local meters = m.always_redraw(function()
  local x, y = rj_state(love:get_value())
  local g = m.VGroup()
  for i, v in ipairs({ x, y }) do
    local cx = i == 1 and -5.6 or -2.6
    local h = v * METER_SCALE
    if math.abs(h) > 0.01 then
      g:add(m.Rectangle({ width = 0.7, height = math.abs(h), fill_color = i == 1 and X_COLOR or Y_COLOR,
        fill_opacity = 0.85, stroke_width = 0 }):move_to({ cx, METER_Y + h / 2, 0 }))
    end
  end
  return g
end)
local state = m.always_redraw(function()
  local t = love:get_value()
  local x, y = rj_state(t)
  local trail = {}
  for i = 0, 40 do
    local u = t * i / 40
    local px, py = rj_state(u)
    trail[#trail + 1] = P(px, py)
  end
  local g = m.VGroup()
  if t > 0.02 then g:add(m.VMobject(trail, { color = m.YELLOW, stroke_width = 3, stroke_opacity = 0.7 })) end
  g:add(m.Arrow(P(0, 0), P(x, y), { buff = 0, color = m.WHITE, stroke_width = 4 }))
  g:add(m.Arrow(P(x, y), P(x - 0.6 * y, y + 0.6 * x), { buff = 0, color = m.YELLOW, stroke_width = 4, tip_length = 0.18 }))
  g:add(m.DashedLine(P(x, 0), P(x, y), { color = X_COLOR, stroke_width = 2 }))
  g:add(m.DashedLine(P(0, y), P(x, y), { color = Y_COLOR, stroke_width = 2 }))
  g:add(m.Dot(P(x, y), { color = m.YELLOW, radius = 0.08 }))
  return g
end)
local perp = m.Tex([[\text{velocity} \perp \text{position}]], { font_size = 28, color = m.YELLOW })
perp:next_to(plane, m.UP, 0.12):align_to(plane, m.LEFT)

scene:play(m.Create(plane, { lag_ratio = 0.02 }), m.FadeIn(axis_labels), m.Write(system), { run_time = 1.5 })
scene:play(m.FadeIn(meters_static), m.FadeIn(love_words), m.FadeIn(meters), m.FadeIn(state), { run_time = 1 })
scene:play(m.FadeIn(perp), { run_time = 0.5 })
-- 3 - 11: a full cycle.
scene:play(m.ChangeValue(love, 2 * PI, { rate_func = m.linear }), { run_time = 8 })
scene:wait(0.5)

------------------------------------------------------------------------------
-- 2. The series, partial sum by partial sum: e^{pi J} v with v = (1, 0).
scene:play(m.FadeOut(meters_static), m.FadeOut(love_words), m.FadeOut(meters), m.FadeOut(state), m.FadeOut(perp),
  m.FadeOut(system), { run_time = 0.8 })

local series = m.VGroup(
  m.Tex([[e^{\pi J} = \sum_{k=0}^{\infty} \frac{(\pi J)^k}{k!}]], { font_size = 40 }),
  m.Tex([[J = \begin{bmatrix} 0 & -1 \\ 1 & 0 \end{bmatrix}]], { font_size = 36 })
):arrange(m.DOWN, 0.3)
series:move_to({ LEFT_X, 2.45, 0 })

-- Partial sums S_N v, v = (1, 0): (cos and sin Taylor polynomials of pi).
local partial = {}
do
  local cx, sy, term = 0, 0, 1
  for k = 0, 14 do
    if k > 0 then term = term * PI / k end
    local r = k % 4
    if r == 0 then cx = cx + term elseif r == 1 then sy = sy + term elseif r == 2 then cx = cx - term else sy = sy - term end
    partial[k] = { cx, sy }
  end
end
local terms = m.ValueTracker(0)
local sums_path = m.always_redraw(function()
  local n = floor(terms:get_value() + 1e-6)
  local frac = terms:get_value() - n
  local g = m.VGroup()
  local pts = { P(0, 0) }
  for k = 0, n do pts[#pts + 1] = P(partial[k][1], partial[k][2]) end
  if n < 14 and frac > 0 then
    local a, b = partial[n], partial[n + 1]
    pts[#pts + 1] = P(a[1] + (b[1] - a[1]) * frac, a[2] + (b[2] - a[2]) * frac)
  end
  for i = 1, #pts - 1 do
    local color = i == 1 and m.GREY_A or m.interpolate_color(m.TEAL, m.YELLOW, math.min(1, (i - 1) / 8))
    g:add(m.Arrow(pts[i], pts[i + 1], { buff = 0, color = color, stroke_width = 3, tip_length = 0.14,
      max_tip_length_to_length_ratio = 0.35 }))
  end
  local tip = pts[#pts]
  g:add(m.Dot(tip, { color = m.YELLOW, radius = 0.08 }))
  return g
end)
local target = m.Dot(P(-1, 0), { color = m.RED, radius = 0.1 })
local target_label = m.Tex('-v', { font_size = 30, color = m.RED }):next_to(P(-1, 0), m.DOWN, 0.15)
local v_label = m.Tex('v', { font_size = 30 }):next_to(P(1, 0), m.DR, 0.08)

local sum_matrix = m.always_redraw(function()
  local n = floor(terms:get_value() + 1e-6)
  local c, s = partial[n][1], partial[n][2]
  local mat = number_matrix(c, -s, s, c, { LEFT_X + 0.55, -0.4, 0 })
  local label = m.Tex('S_{' .. n .. '} =', { font_size = 36 }):next_to(mat, m.LEFT, 0.2)
  return m.VGroup(label, mat)
end)
local sum_def = m.Tex([[S_N = \sum_{k=0}^{N} \frac{(\pi J)^k}{k!}]], { font_size = 32, color = m.GREY_A })
sum_def:move_to({ LEFT_X, 0.75, 0 })
local minus_i = m.Tex([[e^{\pi J} = -I]], { font_size = 44, color = m.RED })
minus_i:move_to({ LEFT_X, -2.3, 0 })

scene:play(m.FadeIn(series), m.FadeIn(sum_def), m.FadeIn(sum_matrix), m.FadeIn(sums_path), m.FadeIn(v_label), { run_time = 1 })
scene:play(m.ChangeValue(terms, 3, { rate_func = m.linear }), { run_time = 3 })
scene:play(m.ChangeValue(terms, 14, { rate_func = m.linear }), m.FadeIn(target), m.FadeIn(target_label), { run_time = 4 })
scene:play(m.Write(minus_i), { run_time = 1 })
scene:wait(1)

------------------------------------------------------------------------------
-- 3. e^{tJ} turns the plane: its columns are where the basis vectors land.
scene:play(m.FadeOut(sums_path), m.FadeOut(sum_matrix), m.FadeOut(sum_def), m.FadeOut(target), m.FadeOut(target_label),
  m.FadeOut(v_label), m.FadeOut(series), m.FadeOut(minus_i), { run_time = 0.8 })

local turn = m.ValueTracker(0)
local function transformed_grid(a, b, c, d, opacity)
  local g = m.VGroup()
  local function map(x, y) return P(a * x + b * y, c * x + d * y) end
  for k = -4, 4 do
    local color = k == 0 and m.WHITE or m.BLUE_C
    local w = k == 0 and 2.5 or 1.5
    g:add(m.Line(map(k, -4), map(k, 4), { color = color, stroke_width = w, stroke_opacity = opacity }))
    g:add(m.Line(map(-4, k), map(4, k), { color = color, stroke_width = w, stroke_opacity = opacity }))
  end
  return g
end
local function square_and_columns(a, b, c, d)
  return m.VGroup(
    m.Polygon(P(0, 0), P(a, c), P(a + b, c + d), P(b, d), { fill_color = m.YELLOW, fill_opacity = 0.25,
      stroke_color = m.YELLOW, stroke_width = 2 }),
    m.Arrow(P(0, 0), P(a, c), { buff = 0, color = COL1, stroke_width = 5 }),
    m.Arrow(P(0, 0), P(b, d), { buff = 0, color = COL2, stroke_width = 5 })
  )
end
local rot_grid = m.always_redraw(function()
  local t = turn:get_value()
  local c, s = cos(t), sin(t)
  local g = transformed_grid(c, -s, s, c, 0.8)
  g:add(square_and_columns(c, -s, s, c))
  return g
end)
local rot_formula = m.Tex([[e^{tJ} = \begin{bmatrix} \cos t & -\sin t \\ \sin t & \cos t \end{bmatrix}]], { font_size = 36 })
rot_formula:move_to({ LEFT_X, 2.4, 0 })
local rot_matrix = m.always_redraw(function()
  local t = turn:get_value()
  local c, s = cos(t), sin(t)
  local mat = number_matrix(c, -s, s, c, { LEFT_X, -0.7, 0 }, COL1, COL2)
  local label = m.Tex('t = ' .. string.format('%.2f', t), { font_size = 32 }):next_to(mat, m.UP, 0.25)
  return m.VGroup(label, mat)
end)

scene:play(plane:animate():set_opacity(0.25), m.FadeIn(rot_grid), m.FadeIn(rot_formula), m.FadeIn(rot_matrix), { run_time = 1 })
scene:play(m.ChangeValue(turn, PI, { rate_func = m.linear }), { run_time = 4.5 })
scene:play(m.Indicate(rot_matrix, { color = m.RED }), { run_time = 1 })
scene:wait(0.6)
scene:play(m.FadeOut(rot_grid), m.FadeOut(rot_formula), m.FadeOut(rot_matrix), plane:animate():set_opacity(1), { run_time = 0.8 })

------------------------------------------------------------------------------
-- 4. A gallery of flows: the eigenvalues decide.
local FLOWS = {
  { A = { { 0, 1 }, { 1, 0 } }, T = 1.4, name = 'saddle', eig = [[\lambda = 1,\ -1]],
    note = [[\text{one direction grows, one decays}]] },
  { A = { { 0, 1 }, { 0, 0 } }, T = 3.2, name = 'shear', eig = [[\lambda = 0,\ 0]], note = [[e^{At} = I + At]] },
  { A = { { -0.3, -1 }, { 1, -0.3 } }, T = 3.2, name = 'damped rotation', eig = [[\lambda = -0.3 \pm i]],
    note = [[\text{decay times rotation}]] },
  { A = { { 0.15, -1 }, { 1, 0.15 } }, T = 3.2, name = 'growing spiral', eig = [[\lambda = 0.15 \pm i]],
    note = [[\text{growth times rotation}]] },
}

local function field(A)
  local g = m.VGroup()
  for x = -4, 4 do
    for y = -4, 4 do
      if x ~= 0 or y ~= 0 then
        local vx, vy = A[1][1] * x + A[1][2] * y, A[2][1] * x + A[2][2] * y
        local len = sqrt(vx * vx + vy * vy)
        if len > 1e-6 then
          local k = math.min(0.42, 0.42 * len / 2.5) / len
          local col = m.interpolate_color(m.BLUE_D, m.TEAL_B, math.min(1, len / 5))
          g:add(m.Arrow(P(x, y), P(x + k * vx, y + k * vy), { buff = 0, color = col, stroke_width = 2.5,
            tip_length = 0.1, max_tip_length_to_length_ratio = 0.45 }))
        end
      end
    end
  end
  return g
end

local starts = {}
for i = 0, 11 do
  local ang = i * PI / 6 + 0.2
  starts[#starts + 1] = { 3.6 * cos(ang), 3.6 * sin(ang) }
  starts[#starts + 1] = { 1.8 * cos(ang + 0.26), 1.8 * sin(ang + 0.26) }
end
local function inside(x, y) return math.abs(x) <= 4.5 and math.abs(y) <= 4.5 end

local function flow_view(A, clock, T)
  return m.always_redraw(function()
    local t = clock:get_value() * T
    local g = m.VGroup()
    for _, s in ipairs(starts) do
      local trail = {}
      local last
      for i = 0, 10 do
        local u = math.max(0, t - 0.9 * (10 - i) / 10)
        local a, b, c, d = expm(A, u)
        local x, y = a * s[1] + b * s[2], c * s[1] + d * s[2]
        if inside(x, y) then trail[#trail + 1] = P(x, y); last = { x, y } else break end
      end
      if t > 0.02 and #trail >= 2 then
        g:add(m.VMobject(trail, { color = m.YELLOW, stroke_width = 2.5, stroke_opacity = 0.65 }))
      end
      if last and #trail == 11 then g:add(m.Dot(P(last[1], last[2]), { color = m.YELLOW, radius = 0.06 })) end
    end
    local a, b, c, d = expm(A, t)
    g:add(square_and_columns(a, b, c, d))
    return g
  end)
end

for i, f in ipairs(FLOWS) do
  local A = f.A
  local function fmt(v)
    if v == floor(v) then return tostring(v) end
    return string.format('%g', v)
  end
  local hud = m.VGroup(
    m.Text(f.name, { font_size = 32, color = m.YELLOW }),
    m.Tex('A = \\begin{bmatrix} ' .. fmt(A[1][1]) .. ' & ' .. fmt(A[1][2]) .. ' \\\\ ' .. fmt(A[2][1]) .. ' & ' ..
      fmt(A[2][2]) .. ' \\end{bmatrix}', { font_size = 36 }),
    m.Tex(f.eig, { font_size = 34, color = m.TEAL_B }),
    m.Tex(f.note, { font_size = 28, color = m.GREY_A })
  ):arrange(m.DOWN, 0.3)
  hud:move_to({ LEFT_X, 0.6, 0 })
  local clock = m.ValueTracker(0)
  local arrows = field(A)
  local view = flow_view(A, clock, f.T)
  local tag = i == 1 and m.Tex([[\frac{d\vec v}{dt} = A\vec v, \quad \vec v(t) = e^{At}\vec v(0)]], { font_size = 32 }) or nil
  if tag then tag:move_to({ LEFT_X, 3.3, 0 }) end
  local anims = { m.FadeIn(arrows), m.FadeIn(hud), m.FadeIn(view), { run_time = 0.8 } }
  if tag then table.insert(anims, 1, m.FadeIn(tag)) end
  scene:play(unpack(anims))
  scene:play(m.ChangeValue(clock, 1, { rate_func = m.linear }), { run_time = 3.6 })
  scene:wait(0.4)
  if i < #FLOWS then
    scene:play(m.FadeOut(arrows), m.FadeOut(hud), m.FadeOut(view), { run_time = 0.6 })
  end
end
scene:wait(1.5)

scene:install()
