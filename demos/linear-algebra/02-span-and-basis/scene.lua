-- Linear combinations, span, and basis vectors
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (Essence of Linear Algebra, chapter 2; scenes in _2016/eola/chapter2.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Segments, following the chapter's sections:
--   0 - 11.5 s     coordinates as scalars: (3, -2) = 3 i-hat + (-2) j-hat
--   11.5 - 29.5 s  a v + b w for changing a and b; the tips cover the plane
--   29.5 - 40.3 s  w on the line through v: every combination stays on it
local m = require 'manim'

local scene = m.Scene({ title = 'Linear combinations and span' })
-- A 10 unit tall frame; the action stays within x = +-3.6 so a narrow
-- render beside the text still shows it.
scene:set_camera_orientation({ zoom = 0.8 })

local V_COLOR, W_COLOR, SPAN_COLOR = m.YELLOW, m.PINK, m.TEAL_C

local plane = m.NumberPlane({ x_range = { -9, 9, 1 }, y_range = { -6, 6, 1 } })

--- TeX on a dark backing so it reads over the grid.
local function boxed(mob)
  local back = m.BackgroundRectangle(mob, { buff = 0.12, fill_opacity = 0.85 })
  -- Drawn just before the text rather than under the grid.
  back:set_z_index(0)
  return m.VGroup(back, mob)
end

--- TeX pieces in their own colours, side by side, on one backing
--- (the typesetter has no \color, so each colour is its own Tex).
local function row(parts, font_size)
  local group = m.VGroup()
  for _, part in ipairs(parts) do
    group:add(m.Tex(part[1], { color = part[2] or m.WHITE, font_size = font_size or 36 }))
  end
  group:arrange(m.RIGHT, 0.12)
  return boxed(group)
end

local function column(a, b)
  return string.format('\\begin{bmatrix} %s \\\\ %s \\end{bmatrix}', a, b)
end

-- 1. Coordinates are scalars for i-hat and j-hat.
local i_hat = m.Vector({ 1, 0 }, { color = m.GREEN })
local j_hat = m.Vector({ 0, 1 }, { color = m.RED })
local i_label = boxed(m.Tex('\\hat\\imath', { color = m.GREEN, font_size = 40 })):next_to({ 0.5, 0 }, m.DOWN, 0.2)
local j_label = boxed(m.Tex('\\hat\\jmath', { color = m.RED, font_size = 40 })):next_to({ 0, 0.5 }, m.LEFT, 0.2)
local i3 = m.Vector({ 3, 0 }, { color = m.GREEN })
local j2 = m.Vector({ 0, -2 }, { color = m.RED })
local j2_moved = m.Vector({ 0, -2 }, { color = m.RED, start = { 3, 0 } })
local i3_label = boxed(m.Tex('3\\hat\\imath', { color = m.GREEN, font_size = 36 })):next_to({ 1.5, 0 }, m.UP, 0.2)
local j2_label = boxed(m.Tex('-2\\hat\\jmath', { color = m.RED, font_size = 36 })):next_to({ 3, -1 }, m.LEFT, 0.2)
local sum = m.Vector({ 3, -2 }, { color = V_COLOR })
local coords_eq = row({
  { column(3, -2), V_COLOR }, { '=' }, { '3\\,\\hat\\imath', m.GREEN }, { '+' }, { '(-2)\\,\\hat\\jmath', m.RED },
}, 36)
coords_eq:move_to({ -0.6, 2.6 })

scene:play(m.Create(plane, { run_time = 2, lag_ratio = 0.05 }))
scene:play(m.GrowArrow(i_hat), m.GrowArrow(j_hat))
scene:play(m.FadeIn(i_label), m.FadeIn(j_label))
scene:wait(0.5)
scene:play(m.FadeOut(i_label), m.FadeOut(j_label), m.Transform(i_hat, i3), m.Transform(j_hat, j2), { run_time = 1.5 })
scene:play(m.FadeIn(i3_label), j_hat:animate():shift({ 3, 0 }))
scene:play(m.FadeIn(j2_label), m.GrowArrow(sum))
scene:play(m.Write(coords_eq))
scene:wait(1.5)
scene:play(m.FadeOut(i_hat), m.FadeOut(j_hat), m.FadeOut(i3_label), m.FadeOut(j2_label), m.FadeOut(sum),
  m.FadeOut(coords_eq))

--- A combination a v + b w drawn tip to tail with the sum, live: `coeffs(t)`
--- gives a and b at scene time t, from `t0` on. The sum's tips since `t0`
--- stay behind as dots.
local function combination(v, w, coeffs, t0)
  return m.always_redraw(function()
    local t = pipeline.timeline.getTime()
    local a, b = coeffs(t)
    local av = { a * v[1], a * v[2] }
    local tip = { av[1] + b * w[1], av[2] + b * w[2] }
    local group = m.VGroup()
    local steps = math.floor((t - t0) * 12)
    for k = 0, steps do
      local ak, bk = coeffs(t0 + k / 12)
      group:add(m.Dot({ ak * v[1] + bk * w[1], ak * v[2] + bk * w[2] }, { radius = 0.045, color = m.WHITE }))
    end
    group:add(m.Vector(av, { color = V_COLOR }))
    group:add(m.Vector({ b * w[1], b * w[2] }, { color = W_COLOR, start = av }))
    group:add(m.Vector(tip, { color = m.WHITE, stroke_width = 4 }))
    -- Rounded first, so that -0.001 does not print as -0.00.
    local ra, rb = math.floor(a * 100 + 0.5) / 100, math.floor(b * 100 + 0.5) / 100
    local readout = row({
      { string.format('%.2f', ra) .. '\\,\\vec v', V_COLOR }, { rb < 0 and '-' or '+' },
      { string.format('%.2f', math.abs(rb)) .. '\\,\\vec w', W_COLOR },
    }, 36)
    readout:move_to({ 0, 3.3 })
    group:add(readout)
    return group
  end)
end

-- 2. Every combination of v = (2, 1) and w = (-1, 1): the plane.
local v = { 2, 1 }
local w = { -1, 1 }
local v_arrow = m.Vector(v, { color = V_COLOR })
local w_arrow = m.Vector(w, { color = W_COLOR })
local v_label = boxed(m.Tex('\\vec v', { color = V_COLOR, font_size = 40 })):next_to(v_arrow:get_end(), m.RIGHT, 0.15)
local w_label = boxed(m.Tex('\\vec w', { color = W_COLOR, font_size = 40 })):next_to(w_arrow:get_end(), m.LEFT, 0.15)
scene:play(m.GrowArrow(v_arrow), m.GrowArrow(w_arrow))
scene:play(m.FadeIn(v_label), m.FadeIn(w_label))
scene:wait(0.5)
scene:play(m.FadeOut(v_label), m.FadeOut(w_label))
local free_t0 = scene:duration()
local FREE = 10
local function free(t)
  local u = math.max(0, math.min(1, (t - free_t0) / FREE))
  return math.cos(2 * math.pi * 3 * u), 1.2 * math.cos(2 * math.pi * 2 * u + 0.5)
end
local free_combo = combination(v, w, free, free_t0)
scene:remove(v_arrow, w_arrow)
scene:add(free_combo)
scene:wait(FREE)
scene:remove(free_combo)

-- Every combination with a, b in steps of 1/2: a lattice that fills the
-- plane, and finer steps fill it more densely.
local lattice = m.VGroup()
for i = -8, 8 do
  for j = -8, 8 do
    local a, b = i / 2, j / 2
    local x, y = a * v[1] + b * w[1], a * v[2] + b * w[2]
    if math.abs(x) <= 4.4 and math.abs(y) <= 4.6 then
      lattice:add(m.Dot({ x, y }, { radius = 0.05, color = SPAN_COLOR }))
    end
  end
end
local plane_label = boxed(m.TexText('span of $\\vec v$ and $\\vec w$: the plane', { color = SPAN_COLOR, font_size = 34 }))
plane_label:move_to({ 0, 3.3 })
local v_again = m.Vector(v, { color = V_COLOR })
local w_again = m.Vector(w, { color = W_COLOR })
scene:add(v_again, w_again)
scene:play(m.FadeIn(lattice, { lag_ratio = 0.02, run_time = 2 }), m.FadeIn(plane_label))
scene:wait(1.5)
scene:play(m.FadeOut(lattice), m.FadeOut(plane_label), m.FadeOut(w_again))

-- 3. w on the line through v: the combinations stay on that line.
local w2 = { -1, -0.5 }
local w2_arrow = m.Vector(w2, { color = W_COLOR })
local line = m.Line({ -9, -4.5 }, { 9, 4.5 }, { color = SPAN_COLOR, stroke_width = 5 })
local span_label = boxed(m.TexText('span of $\\vec v$ and $\\vec w$', { color = SPAN_COLOR, font_size = 34 }))
span_label:move_to({ 1.6, -2.2 })
scene:play(m.FadeIn(w2_arrow))
local line_t0 = scene:duration()
local LINE = 8
local function on_line(t)
  local u = math.max(0, math.min(1, (t - line_t0) / LINE))
  return math.cos(2 * math.pi * 2 * u), 1.4 * math.sin(2 * math.pi * 3 * u)
end
local line_combo = combination(v, w2, on_line, line_t0)
scene:remove(v_again, w2_arrow)
scene:add(line_combo)
scene:wait(LINE * 0.6)
scene:play(m.Create(line, { run_time = 1.2 }))
scene:play(m.FadeIn(span_label))
-- The combination keeps moving to the end of its 8 s, then rests.
scene:wait(LINE * 0.4 - 2.2)
scene:wait(2)

scene:install()
