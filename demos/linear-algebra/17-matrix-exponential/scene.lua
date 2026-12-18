-- Matrix exponentials
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix" (scenes in _2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The system v' = A v as a vector field whose flow is v(t) = e^{At} v(0).
-- First A = [[0, -1], [1, 0]]: the field is perpendicular to position, the
-- flow is rotation, e^{At} = [[cos t, -sin t], [sin t, cos t]]. Then
-- A = [[-0.25, -1], [1, -0.25]]: e^{At} = e^{-t/4} R(t), a spiral.

local m = require 'manim'
--- `mob` on a dark backing, drawn over the plots and grids added later.
local function boxed(mob, buff)
  return mob:add_background_rectangle({ buff = buff or 0.15, fill_opacity = 0.85 }):set_z_index(10)
end

local scene = m.Scene({ title = 'Matrix exponentials' })

-- Flow of A = a I + b J (J the quarter turn): e^{At} = e^{at} R(bt).
local function flow(a, b, p, t)
  local s, c, r = math.sin(b * t), math.cos(b * t), math.exp(a * t)
  return r * (c * p[1] - s * p[2]), r * (s * p[1] + c * p[2])
end

local plane = m.NumberPlane({ x_range = { -9, 9, 1 }, y_range = { -6, 6, 1 } })
plane:fade(0.55)

--- The field v -> A v on a grid, arrows shortened to fit their cell.
local function field(a, b)
  local g = m.VGroup()
  for x = -5, 5 do
    for y = -3, 3 do
      if x ~= 0 or y ~= 0 then
        local vx, vy = a * x - b * y, b * x + a * y
        local len = math.sqrt(vx * vx + vy * vy)
        local k = math.min(0.42, 0.42 * len / 3) / len
        local col = m.interpolate_color(m.BLUE_D, m.YELLOW, math.min(1, len / 5.5))
        g:add(m.Arrow({ x, y, 0 }, { x + k * vx, y + k * vy, 0 },
          { buff = 0, color = col, stroke_width = 2.5, tip_length = 0.12, max_tip_length_to_length_ratio = 0.45 }))
      end
    end
  end
  return g
end

-- Particles on three rings, each with a short trail.
local starts = {}
local ring_colors = { m.TEAL, m.GREEN, m.GOLD }
for ring = 1, 3 do
  for k = 0, 7 do
    local ang = k * math.pi / 4 + ring * 0.3
    starts[#starts + 1] = { p = { ring * 1.1 * math.cos(ang), ring * 1.1 * math.sin(ang) }, color = ring_colors[ring] }
  end
end
local function particles(a, b, tracker)
  return m.always_redraw(function()
    local t = tracker:get_value()
    local g = m.VGroup()
    for _, s in ipairs(starts) do
      local trail = {}
      for i = 0, 10 do
        local u = math.max(0, t - 0.6 * (10 - i) / 10)
        local x, y = flow(a, b, s.p, u)
        trail[#trail + 1] = { x, y, 0 }
      end
      if t > 0.02 then
        g:add(m.VMobject(trail, { color = s.color, stroke_width = 3, opacity = 0.6 }))
      end
      local x, y = flow(a, b, s.p, t)
      g:add(m.Dot({ x, y, 0 }, { color = s.color, radius = 0.09 }))
    end
    return g
  end)
end

-- One highlighted vector and the matrix applied to it.
local t1 = m.ValueTracker(0)
local t2 = m.ValueTracker(0)
local rot_field = field(0, 1)
local spiral_field = field(-0.25, 1)
local rot_dots = particles(0, 1, t1)
local spiral_dots = particles(-0.25, 1, t2)
local probe = m.always_redraw(function()
  local x, y = flow(0, 1, { 3, 1 }, t1:get_value())
  return m.VGroup(
    m.Arrow({ 0, 0, 0 }, { x, y, 0 }, { buff = 0, color = m.WHITE, stroke_width = 5 }),
    m.Arrow({ x, y, 0 }, { x - 0.5 * y, y + 0.5 * x, 0 }, { buff = 0, color = m.PINK, stroke_width = 4, tip_length = 0.18 })
  )
end)

local system = boxed(m.VGroup(
  m.Tex("\\frac{d}{dt}\\vec v(t) = A\\,\\vec v(t)", { font_size = 36 }),
  m.Tex('A = \\begin{bmatrix} 0 & -1 \\\\ 1 & 0 \\end{bmatrix}', { font_size = 36 })
):arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT }))
system:to_corner(m.UL, 0.3)
local perp = boxed(m.Tex('\\text{velocity } A\\vec v \\text{ is perpendicular to } \\vec v', { font_size = 30, color = m.PINK }), 0.08)
perp:to_corner(m.DL, 0.3)
local solution = boxed(m.VGroup(
  m.Tex('\\vec v(t) = e^{At}\\,\\vec v(0)', { font_size = 36 }),
  m.Tex('e^{At} = \\begin{bmatrix} \\cos t & -\\sin t \\\\ \\sin t & \\cos t \\end{bmatrix}', { font_size = 34 })
):arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT }))
solution:to_corner(m.UR, 0.3)

local system2 = boxed(m.VGroup(
  m.Tex("\\frac{d}{dt}\\vec v(t) = A\\,\\vec v(t)", { font_size = 36 }),
  m.Tex('A = \\begin{bmatrix} -\\tfrac14 & -1 \\\\ 1 & -\\tfrac14 \\end{bmatrix}', { font_size = 36 })
):arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT }))
system2:to_corner(m.UL, 0.3)
local solution2 = boxed(m.Tex('e^{At} = e^{-t/4}\\begin{bmatrix} \\cos t & -\\sin t \\\\ \\sin t & \\cos t \\end{bmatrix}',
  { font_size = 34 }))
solution2:to_corner(m.UR, 0.3)

-- 0-4: the plane, the system and its field.
scene:play(m.Create(plane, { run_time = 1, lag_ratio = 0.05 }))
scene:play(m.FadeIn(system), m.FadeIn(rot_field, { run_time = 1.5 }))
-- 2.5-5: a vector and its velocity.
scene:play(m.FadeIn(probe), m.FadeIn(perp))
scene:wait(0.5)
-- 5-14: the flow is a rotation.
scene:play(m.FadeIn(rot_dots, { run_time = 0.5 }))
scene:play(m.ChangeValue(t1, math.pi, { run_time = 4, rate_func = m.linear }), m.FadeIn(solution, { run_time = 1 }))
scene:play(m.ChangeValue(t1, 2 * math.pi, { run_time = 4, rate_func = m.linear }))
-- 14-16: another matrix.
scene:play(m.FadeOut(rot_dots), m.FadeOut(probe), m.FadeOut(perp), m.FadeOut(rot_field), m.FadeOut(system),
  m.FadeOut(solution), { run_time = 0.8 })
scene:play(m.FadeIn(spiral_field), m.FadeIn(system2), { run_time = 1 })
-- 16-26: it spirals in.
scene:play(m.FadeIn(spiral_dots, { run_time = 0.5 }))
scene:play(m.ChangeValue(t2, 2 * math.pi, { run_time = 8, rate_func = m.linear }), m.FadeIn(solution2, { run_time = 1 }))
scene:wait(2)

scene:install()
