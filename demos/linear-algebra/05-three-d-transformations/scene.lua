-- Three-dimensional linear transformations
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (Essence of Linear Algebra, chapter 5; scenes in _2016/eola/footnote.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Segments, following the chapter's sections:
--   0 - 7 s      space with i-hat, j-hat, k-hat and the unit cube
--   7 - 21 s     A = [1 0 0; 1 1 -1; 0 1 1] moves the floor grid, the cube
--                and v = (1, 1, 1); the camera circles to show depth
--   21 - 33 s    a quarter turn about the z-axis, then A: the product A R
local m = require 'manim'

local scene = m.ThreeDScene({ title = 'Three-dimensional linear transformations' })
scene:set_camera_orientation({ phi = 65 * m.DEGREES, theta = -50 * m.DEGREES, zoom = 1.25, focus = { 0, 0, 0.5 } })

local A = { { 1, 0, 0 }, { 1, 1, -1 }, { 0, 1, 1 } }
local R = { { 0, -1, 0 }, { 1, 0, 0 }, { 0, 0, 1 } }

--- The fixed floor grid and z-axis, faded, so the moved space has a reference.
local function reference()
  local g = m.VGroup()
  for k = -4, 4 do
    g:add(m.Line({ k, -4, 0 }, { k, 4, 0 }, { color = m.GREY_D, stroke_width = 1.5 }))
    g:add(m.Line({ -4, k, 0 }, { 4, k, 0 }, { color = m.GREY_D, stroke_width = 1.5 }))
  end
  g:add(m.Line({ 0, 0, -3 }, { 0, 0, 3.5 }, { color = m.GREY_C, stroke_width = 1.5 }))
  return g
end

--- The floor grid that moves with the transformation.
local function floor_grid()
  local g = m.VGroup()
  for k = -2, 2 do
    local axis = k == 0
    local color = axis and m.WHITE or m.BLUE_D
    local width = axis and 3 or 2
    g:add(m.Line({ k, -2, 0 }, { k, 2, 0 }, { color = color, stroke_width = width }))
    g:add(m.Line({ -2, k, 0 }, { 2, k, 0 }, { color = color, stroke_width = width }))
  end
  return g
end

--- The edges of the unit cube spanned by i-hat, j-hat and k-hat.
local function cube()
  local g = m.VGroup()
  local corners = {}
  for x = 0, 1 do for y = 0, 1 do for z = 0, 1 do corners[#corners + 1] = { x, y, z } end end end
  for a = 1, #corners do
    for b = a + 1, #corners do
      local p, q = corners[a], corners[b]
      local d = math.abs(p[1] - q[1]) + math.abs(p[2] - q[2]) + math.abs(p[3] - q[3])
      if d == 1 then g:add(m.Line(p, q, { color = m.YELLOW, stroke_width = 2.5 })) end
    end
  end
  return g
end

--- i-hat, j-hat and k-hat.
local function basis()
  return m.Arrow3D(m.ORIGIN, { 1, 0, 0 }, { color = m.GREEN }),
    m.Arrow3D(m.ORIGIN, { 0, 1, 0 }, { color = m.RED }),
    m.Arrow3D(m.ORIGIN, { 0, 0, 1 }, { color = m.BLUE })
end

--- TeX fixed on screen. No dark backing: in a 3D scene a fixed-in-frame
--- BackgroundRectangle is drawn over the text rather than behind it.
--- Fixed-in-frame positions are in scene units at the focus, so with the
--- zoom of 1.25 the frame spans y = +-3.2.
local function caption(parts, y, buff)
  local group = m.VGroup()
  for _, part in ipairs(parts) do
    group:add(m.Tex(part[1], { color = part[2] or m.WHITE, font_size = 24 }))
  end
  group:arrange(m.RIGHT, buff or 0.07)
  group:move_to({ 0, y, 0 })
  group:fix_in_frame()
  return group
end

local function column(a, b, c)
  return string.format('\\begin{bmatrix} %s \\\\ %s \\\\ %s \\end{bmatrix}', a, b, c)
end

-- 1. Space, its basis and the unit cube.
scene:add(reference())
local grid = floor_grid()
local box = cube()
local i, j, k = basis()
scene:play(m.Create(grid, { run_time = 1.5, lag_ratio = 0.05 }))
scene:play(m.GrowArrow(i), m.GrowArrow(j), m.GrowArrow(k))
local i_label = m.Tex('\\hat\\imath', { color = m.GREEN, font_size = 40 }):move_to({ 1.35, -0.1, 0.1 })
local j_label = m.Tex('\\hat\\jmath', { color = m.RED, font_size = 40 }):move_to({ -0.1, 1.35, 0.1 })
local k_label = m.Tex('\\hat k', { color = m.BLUE, font_size = 40 }):move_to({ 0, 0, 1.4 })
scene:play(m.FadeIn(i_label), m.FadeIn(j_label), m.FadeIn(k_label))
scene:play(m.Create(box))
scene:wait(1.5)
scene:play(m.FadeOut(i_label), m.FadeOut(j_label), m.FadeOut(k_label))

-- 2. The transformation A; v = (1, 1, 1), the cube's far corner, follows.
local v = m.Arrow3D(m.ORIGIN, { 1, 1, 1 }, { color = m.PINK })
scene:play(m.GrowArrow(v))
-- One TeX per column keeps the colours apart.
local matrix = caption({
  { 'A = \\Bigg[' }, { column(1, 1, 0):gsub('bmatrix', 'matrix'), m.GREEN },
  { column(0, 1, 1):gsub('bmatrix', 'matrix'), m.RED }, { column(0, -1, 1):gsub('bmatrix', 'matrix'), m.BLUE },
  { '\\Bigg]' },
}, 2.8, 0.18)
scene:play(m.FadeIn(matrix))
local moved = { grid, box, i, j, k, v }
local anims = {}
for _, mob in ipairs(moved) do anims[#anims + 1] = m.ApplyMatrix(A, mob) end
anims[#anims + 1] = { run_time = 3 }
scene:play(unpack(anims))
local v_out = caption({ { 'A' }, { column(1, 1, 1), m.PINK }, { '=' }, { column(1, 1, 2), m.PINK } }, -2.8)
scene:play(m.FadeIn(v_out))
scene:move_camera({ theta = 40 * m.DEGREES, run_time = 6 })
scene:wait(1)
scene:play(m.FadeOut(grid), m.FadeOut(box), m.FadeOut(i), m.FadeOut(j), m.FadeOut(k), m.FadeOut(v),
  m.FadeOut(matrix), m.FadeOut(v_out))

-- 3. Composition: a quarter turn about the z-axis, then A.
grid, box = floor_grid(), cube()
i, j, k = basis()
scene:play(m.FadeIn(grid), m.FadeIn(box), m.GrowArrow(i), m.GrowArrow(j), m.GrowArrow(k))
local steps = caption({ { 'R:\\ \\text{turn about } z' }, { '\\text{then}' }, { 'A' } }, 2.8)
scene:play(m.FadeIn(steps))
anims = {}
for _, mob in ipairs({ grid, box, i, j, k }) do anims[#anims + 1] = m.ApplyMatrix(R, mob) end
anims[#anims + 1] = { run_time = 2 }
scene:play(unpack(anims))
anims = {}
for _, mob in ipairs({ grid, box, i, j, k }) do anims[#anims + 1] = m.ApplyMatrix(A, mob) end
anims[#anims + 1] = { run_time = 2.5 }
scene:play(unpack(anims))
local product = caption({
  { 'A R =' }, { '\\begin{bmatrix} 0 & -1 & 0 \\\\ 1 & -1 & -1 \\\\ 1 & 0 & 1 \\end{bmatrix}', m.YELLOW },
}, -2.8)
scene:play(m.FadeIn(product))
scene:move_camera({ theta = -50 * m.DEGREES, run_time = 4 })
scene:wait(1)

scene:install()
