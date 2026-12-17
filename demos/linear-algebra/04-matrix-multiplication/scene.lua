-- Matrix multiplication as composition
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (Essence of Linear Algebra, chapter 4; scenes in _2016/eola/chapter4.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Segments, following the chapter's sections:
--   0 - 14 s     a rotation, then a shear; where i-hat and j-hat end up
--   14 - 21 s    the composite matrix applied in one motion: the same plane
--   21 - 34 s    M1 then M2 for M1 = [1 -2; 1 0], M2 = [0 2; 1 0]
--   34 - 46.5 s  the shear first, then the rotation: a different result
local m = require 'manim'
local lt = require 'lt'

local scene = m.Scene({ title = 'Matrix multiplication as composition' })
-- A 10 unit tall frame; the action stays within x = +-3.6 so a narrow
-- render beside the text still shows it.
scene:set_camera_orientation({ zoom = 0.8 })

local ROTATION = { { 0, -1 }, { 1, 0 } }
local SHEAR = { { 1, 1 }, { 0, 1 } }

local function bmatrix(a, b, c, d)
  return string.format('\\begin{bmatrix} %s & %s \\\\ %s & %s \\end{bmatrix}', a, b, c, d)
end

local function column(a, b)
  return string.format('\\begin{bmatrix} %s \\\\ %s \\end{bmatrix}', a, b)
end

scene:add(lt.background())

--- A fresh grid with i-hat and j-hat, faded in.
local function start()
  local g = lt.grid()
  local i, j = lt.basis()
  scene:play(m.FadeIn(g), m.GrowArrow(i), m.GrowArrow(j), { run_time = 0.8 })
  return g, i, j
end

--- Applies a matrix to the grid and the basis vectors.
local function apply(rows, g, i, j, run_time)
  scene:play(m.ApplyMatrix(rows, g), m.ApplyMatrix(rows, i), m.ApplyMatrix(rows, j), { run_time = run_time or 2 })
end

--- Labels for where i-hat and j-hat landed.
local function landing(i_to, j_to, i_dir, j_dir)
  local il = lt.boxed(m.Tex(column(i_to[1], i_to[2]), { color = m.GREEN, font_size = 28 }))
  il:next_to(i_to, i_dir or m.RIGHT, 0.15)
  local jl = lt.boxed(m.Tex(column(j_to[1], j_to[2]), { color = m.RED, font_size = 28 }))
  jl:next_to(j_to, j_dir or m.LEFT, 0.15)
  return il, jl
end

-- 1. A rotation, then a shear.
local g, i, j = start()
local steps = lt.row({ { '\\text{rotation}', m.TEAL_C }, { '\\text{then}' }, { '\\text{shear}', m.PINK } }, 34)
steps:move_to({ 0, 3.4 })
scene:play(m.FadeIn(steps))
apply(ROTATION, g, i, j)
scene:wait(0.6)
apply(SHEAR, g, i, j)
local il, jl = landing({ 1, 1 }, { -1, 0 }, m.RIGHT, m.DOWN)
scene:play(m.FadeIn(il), m.FadeIn(jl))
local product = lt.row({
  { bmatrix(1, 1, 0, 1), m.PINK }, { bmatrix(0, -1, 1, 0), m.TEAL_C }, { '=' },
  { column(1, 1), m.GREEN }, { column(-1, 0), m.RED },
}, 30)
product:move_to({ 0, -3.4 })
-- The two columns of the product are written as one matrix's columns.
scene:play(m.Write(product, { run_time = 1.5 }))
scene:wait(2.5)
scene:play(m.FadeOut(g), m.FadeOut(i), m.FadeOut(j), m.FadeOut(il), m.FadeOut(jl), m.FadeOut(steps))

-- 2. The composite in one motion lands on the same grid.
local composite = lt.row({ { '\\text{composite:}', m.YELLOW }, { bmatrix(1, -1, 1, 0) } }, 34)
composite:move_to({ 0, 3.4 })
g, i, j = start()
scene:play(m.FadeIn(composite))
apply({ { 1, -1 }, { 1, 0 } }, g, i, j, 2.5)
il, jl = landing({ 1, 1 }, { -1, 0 }, m.RIGHT, m.DOWN)
scene:play(m.FadeIn(il), m.FadeIn(jl))
scene:wait(1.5)
scene:play(m.FadeOut(g), m.FadeOut(i), m.FadeOut(j), m.FadeOut(il), m.FadeOut(jl), m.FadeOut(composite),
  m.FadeOut(product))

-- 3. A numerical example: M1 = [1 -2; 1 0], then M2 = [0 2; 1 0].
local M1 = { { 1, -2 }, { 1, 0 } }
local M2 = { { 0, 2 }, { 1, 0 } }
local names = lt.row({
  { 'M_1 =', m.TEAL_C }, { bmatrix(1, -2, 1, 0), m.TEAL_C }, { '\\quad' }, { 'M_2 =', m.PINK }, { bmatrix(0, 2, 1, 0), m.PINK },
}, 30)
names:move_to({ 0, 3.4 })
g, i, j = start()
scene:play(m.FadeIn(names))
apply(M1, g, i, j)
local il1, jl1 = landing({ 1, 1 }, { -2, 0 }, m.RIGHT, m.DOWN)
scene:play(m.FadeIn(il1), m.FadeIn(jl1))
scene:wait(1)
scene:play(m.FadeOut(il1), m.FadeOut(jl1))
apply(M2, g, i, j)
local il2, jl2 = landing({ 2, 1 }, { 0, -2 }, m.RIGHT, m.RIGHT)
scene:play(m.FadeIn(il2), m.FadeIn(jl2))
local numeric = lt.row({
  { 'M_2 M_1 =' }, { bmatrix(0, 2, 1, 0), m.PINK }, { bmatrix(1, -2, 1, 0), m.TEAL_C }, { '=' },
  { bmatrix(2, 0, 1, -2), m.YELLOW },
}, 30)
numeric:move_to({ 0, -3.4 })
scene:play(m.Write(numeric, { run_time = 1.5 }))
scene:wait(2.5)
scene:play(m.FadeOut(g), m.FadeOut(i), m.FadeOut(j), m.FadeOut(il2), m.FadeOut(jl2), m.FadeOut(names),
  m.FadeOut(numeric))

-- 4. The other order: shear first, then rotation.
g, i, j = start()
steps = lt.row({ { '\\text{shear}', m.PINK }, { '\\text{then}' }, { '\\text{rotation}', m.TEAL_C } }, 34)
steps:move_to({ 0, 3.4 })
scene:play(m.FadeIn(steps))
apply(SHEAR, g, i, j)
scene:wait(0.6)
apply(ROTATION, g, i, j)
il, jl = landing({ 0, 1 }, { -1, 1 }, m.RIGHT, m.LEFT)
scene:play(m.FadeIn(il), m.FadeIn(jl))
local other = lt.row({
  { bmatrix(0, -1, 1, 0), m.TEAL_C }, { bmatrix(1, 1, 0, 1), m.PINK }, { '=' }, { bmatrix(0, -1, 1, 1), m.YELLOW },
  { '\\neq' }, { bmatrix(1, -1, 1, 0) },
}, 30)
other:move_to({ 0, -3.4 })
scene:play(m.Write(other, { run_time = 1.5 }))
scene:wait(3)

scene:install()
