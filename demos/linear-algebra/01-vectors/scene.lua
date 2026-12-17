-- Vectors
--
-- Adapted from 3Blue1Brown's "Vectors" (Essence of Linear Algebra,
-- chapter 1; scenes in _2016/eola/chapter1.py of github.com/3b1b/videos,
-- by Grant Sanderson). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Three segments follow the chapter's sections:
--   0 - 9.5 s  a vector as an arrow from the origin and its coordinates
--   9.5 - 19 s adding two vectors tip to tail
--   19 - 29 s  scaling a vector by 1.5 and by -1.5
local m = require 'manim'

local scene = m.Scene({ title = 'Vectors' })
-- A 10 unit tall frame: everything that matters stays within x = +-3.6, so
-- a narrow, tall render beside the text still shows it.
scene:set_camera_orientation({ zoom = 0.8 })

local V_COLOR, W_COLOR, SUM_COLOR = m.YELLOW, m.MAROON_B, m.PINK

local plane = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 } })
plane.x_axis:add_numbers({ -6, -4, -2, 2, 4, 6 }, { font_size = 22 })
plane.y_axis:add_numbers({ -3, -2, -1, 1, 2, 3 }, { direction = m.LEFT, font_size = 22 })

--- TeX on a dark backing so it reads over the grid.
local function boxed(mob)
  local back = m.BackgroundRectangle(mob, { buff = 0.12, fill_opacity = 0.85 })
  -- Drawn just before the text rather than under the grid.
  back:set_z_index(0)
  return m.VGroup(back, mob)
end

--- TeX pieces in their own colours, side by side, on one backing
--- (the typesetter has no \\color, so each colour is its own Tex).
local function row(parts, font_size)
  local group = m.VGroup()
  for _, part in ipairs(parts) do
    group:add(m.Tex(part[1], { color = part[2] or m.WHITE, font_size = font_size or 36 }))
  end
  group:arrange(m.RIGHT, 0.12)
  return boxed(group)
end

--- A column vector in TeX.
local function column(a, b)
  return string.format('\\begin{bmatrix} %s \\\\ %s \\end{bmatrix}', a, b)
end

-- 1. A vector and its coordinates.
local v = m.Vector({ -2, 3 }, { color = V_COLOR })
local x_step = m.Line({ 0, 0 }, { -2, 0 }, { color = m.GREEN, stroke_width = 6 })
local y_step = m.Line({ -2, 0 }, { -2, 3 }, { color = m.RED, stroke_width = 6 })
local x_label = boxed(m.Tex('-2', { color = m.GREEN, font_size = 36 })):next_to(x_step, m.DOWN, 0.15)
local y_label = boxed(m.Tex('3', { color = m.RED, font_size = 36 })):next_to(y_step, m.LEFT, 0.15)
local coords = row({ { '\\vec v =', V_COLOR }, { column('-2', '3') } }, 40)
coords:move_to({ 2.2, 2.6 })
local origin_dot = m.Dot(m.ORIGIN, { color = m.WHITE })

scene:play(m.Create(plane, { run_time = 2, lag_ratio = 0.05 }))
scene:play(m.FadeIn(origin_dot, { scale = 2 }))
scene:play(m.GrowArrow(v))
scene:play(m.Create(x_step), m.FadeIn(x_label))
scene:play(m.Create(y_step), m.FadeIn(y_label))
scene:play(m.Write(coords))
scene:wait(1.5)
scene:play(m.FadeOut(v), m.FadeOut(x_step), m.FadeOut(y_step), m.FadeOut(x_label), m.FadeOut(y_label),
  m.FadeOut(coords), m.FadeOut(origin_dot))

-- 2. Addition, tip to tail.
local a = m.Vector({ 1, 2 }, { color = V_COLOR })
local b = m.Vector({ 2, -1 }, { color = W_COLOR })
local a_label = boxed(m.Tex('\\vec v', { color = V_COLOR, font_size = 40 })):next_to(a:get_end(), m.LEFT, 0.25)
local b_label = boxed(m.Tex('\\vec w', { color = W_COLOR, font_size = 40 })):next_to(b:get_center(), m.UR, 0.05)
local sum = m.Vector({ 3, 1 }, { color = SUM_COLOR })
local sum_label = boxed(m.Tex('\\vec v + \\vec w', { color = SUM_COLOR, font_size = 40 }))
sum_label:next_to(sum:get_end(), m.DOWN, 0.4)
local add_eq = row({
  { column(1, 2), V_COLOR }, { '+' }, { column(2, -1), W_COLOR }, { '=' },
  { column('1 + 2', '2 + (-1)') }, { '=' }, { column(3, 1), SUM_COLOR },
}, 30)
add_eq:move_to({ 0, -2.9 })

scene:play(m.GrowArrow(a), m.FadeIn(a_label))
scene:play(m.GrowArrow(b), m.FadeIn(b_label))
scene:wait(0.5)
-- Move w so that it starts where v ends.
scene:play(b:animate():shift({ 1, 2 }), b_label:animate():shift({ 1, 2 }), { run_time = 1.5 })
scene:play(m.GrowArrow(sum), m.FadeIn(sum_label))
scene:play(m.Write(add_eq, { run_time = 1.5 }))
scene:wait(2)
scene:play(m.FadeOut(a), m.FadeOut(b), m.FadeOut(a_label), m.FadeOut(b_label), m.FadeOut(sum),
  m.FadeOut(sum_label), m.FadeOut(add_eq))

-- 3. Scaling by 1.5, then by -1.5.
local s = m.Vector({ 2, 1 }, { color = V_COLOR })
local s_label = boxed(m.Tex('\\vec v', { color = V_COLOR, font_size = 40 })):next_to(s:get_end(), m.UP, 0.15)
local twice = m.Vector({ 3, 1.5 }, { color = V_COLOR })
local twice_label = boxed(m.Tex('1.5\\,\\vec v', { color = V_COLOR, font_size = 40 })):next_to(twice:get_center(), m.UL, 0.05)
local flipped = m.Vector({ -3, -1.5 }, { color = V_COLOR })
local flipped_label = boxed(m.Tex('-1.5\\,\\vec v', { color = V_COLOR, font_size = 40 }))
flipped_label:next_to(flipped:get_end(), m.DOWN, 0.15):shift({ 0.5, 0 })
local scale_eq = boxed(m.VGroup(
  m.Tex('1.5 \\cdot ' .. column(2, 1) .. ' = ' .. column(3, 1.5), { color = V_COLOR, font_size = 32 }),
  m.Tex('-1.5 \\cdot ' .. column(2, 1) .. ' = ' .. column(-3, -1.5), { color = V_COLOR, font_size = 32 })
):arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT }))
scale_eq:move_to({ -1.35, 2.9 })
local ghost = m.Vector({ 2, 1 }, { color = V_COLOR }):set_opacity(0.35)

scene:play(m.GrowArrow(s), m.FadeIn(s_label))
scene:wait(0.5)
scene:add(ghost)
scene:play(m.Transform(s, twice), m.Transform(s_label, twice_label), { run_time = 1.5 })
scene:wait(1)
scene:play(m.Transform(s, flipped), m.Transform(s_label, flipped_label), { run_time = 2 })
scene:play(m.Write(scale_eq, { run_time = 1.5 }))
scene:wait(2.5)

scene:install()
