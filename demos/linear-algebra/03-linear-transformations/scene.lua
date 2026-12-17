-- Linear transformations and matrices
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (Essence of Linear Algebra, chapter 3; scenes in _2016/eola/chapter3.py
-- of github.com/3b1b/videos, by Grant Sanderson). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Segments, following the chapter's sections:
--   0 - 6.5 s     a transformation that is not linear: grid lines curve
--   6.5 - 21 s    a linear one, A = [1 -1; 1 2]: v = -i + 2j follows i and j
--   21 - 28.5 s   a quarter turn
--   28.5 - 36 s   a shear
local m = require 'manim'
local lt = require 'lt'

local scene = m.Scene({ title = 'Linear transformations' })
-- A 10 unit tall frame; the action stays within x = +-3.6 so a narrow
-- render beside the text still shows it.
scene:set_camera_orientation({ zoom = 0.8 })

local background = lt.background()
scene:add(background)

-- 1. Not linear: the origin stays put, but grid lines bend.
local grid = lt.grid()
scene:play(m.Create(grid, { run_time = 1.5, lag_ratio = 0.05 }))
grid:prepare_for_nonlinear_transform(40)
local warp_label = lt.boxed(m.TexText('not linear: lines curve', { color = m.YELLOW, font_size = 34 })):move_to({ 0, 3.4 })
local function warp(p)
  return { p[1] + 0.45 * math.sin(0.8 * p[2]), p[2] + 0.45 * math.sin(0.8 * p[1]), 0 }
end
scene:play(m.ApplyPointwiseFunction(warp, grid, { run_time = 2.5 }), m.FadeIn(warp_label))
scene:wait(1.5)
scene:play(m.FadeOut(grid), m.FadeOut(warp_label))

-- 2. A linear transformation, followed through i-hat and j-hat.
local A = { { 1, -1 }, { 1, 2 } }
grid = lt.grid()
local i_hat, j_hat = lt.basis()
local v = m.Vector({ -1, 2 }, { color = m.YELLOW })
local v_label = lt.boxed(m.Tex('\\vec v = -\\hat\\imath + 2\\hat\\jmath', { color = m.YELLOW, font_size = 32 }))
v_label:next_to(v:get_end(), m.UP, 0.15)
local i_label = lt.boxed(m.Tex('\\hat\\imath', { color = m.GREEN, font_size = 36 })):next_to({ 1, 0 }, m.DR, 0.05)
local j_label = lt.boxed(m.Tex('\\hat\\jmath', { color = m.RED, font_size = 36 })):next_to({ 0, 1 }, m.LEFT, 0.1)
scene:play(m.FadeIn(grid), m.GrowArrow(i_hat), m.GrowArrow(j_hat))
scene:play(m.FadeIn(i_label), m.FadeIn(j_label))
scene:play(m.GrowArrow(v), m.FadeIn(v_label))
scene:wait(1)
scene:play(m.FadeOut(i_label), m.FadeOut(j_label), m.FadeOut(v_label))
scene:play(m.ApplyMatrix(A, grid), m.ApplyMatrix(A, i_hat), m.ApplyMatrix(A, j_hat), m.ApplyMatrix(A, v),
  { run_time = 3 })
local i_new = lt.boxed(m.Tex('\\hat\\imath \\mapsto \\begin{bmatrix} 1 \\\\ 1 \\end{bmatrix}', { color = m.GREEN, font_size = 30 }))
i_new:next_to({ 1, 1 }, m.RIGHT, 0.15)
local j_new = lt.boxed(m.Tex('\\hat\\jmath \\mapsto \\begin{bmatrix} -1 \\\\ 2 \\end{bmatrix}', { color = m.RED, font_size = 30 }))
j_new:next_to({ -1, 2 }, m.RIGHT, 0.2)
scene:play(m.FadeIn(i_new), m.FadeIn(j_new))
local result = lt.row({
  { '\\begin{bmatrix} 1 & -1 \\\\ 1 & 2 \\end{bmatrix}' },
  { '\\begin{bmatrix} -1 \\\\ 2 \\end{bmatrix}', m.YELLOW }, { '=' },
  { '-1', m.YELLOW }, { '\\begin{bmatrix} 1 \\\\ 1 \\end{bmatrix}', m.GREEN }, { '+' },
  { '2', m.YELLOW }, { '\\begin{bmatrix} -1 \\\\ 2 \\end{bmatrix}', m.RED }, { '=' },
  { '\\begin{bmatrix} -3 \\\\ 3 \\end{bmatrix}', m.YELLOW },
}, 28)
result:move_to({ 0, -3.4 })
scene:play(m.Write(result, { run_time = 1.5 }))
scene:play(m.Indicate(v))
scene:wait(2)
scene:play(m.FadeOut(grid), m.FadeOut(i_hat), m.FadeOut(j_hat), m.FadeOut(v), m.FadeOut(i_new), m.FadeOut(j_new),
  m.FadeOut(result))

--- Shows one named matrix acting on a fresh grid and basis.
local function example(name, rows, tex)
  local g = lt.grid()
  local i, j = lt.basis()
  local label = lt.row({ { name, m.YELLOW }, { tex } }, 34)
  label:move_to({ 0, 3.3 })
  scene:play(m.FadeIn(g), m.GrowArrow(i), m.GrowArrow(j), m.FadeIn(label))
  scene:play(m.ApplyMatrix(rows, g), m.ApplyMatrix(rows, i), m.ApplyMatrix(rows, j), { run_time = 3 })
  scene:wait(2.5)
  scene:play(m.FadeOut(g), m.FadeOut(i), m.FadeOut(j), m.FadeOut(label))
end

-- 3. A quarter turn and a shear.
example('\\text{rotation by } 90^\\circ:', { { 0, -1 }, { 1, 0 } },
  '\\begin{bmatrix} 0 & -1 \\\\ 1 & 0 \\end{bmatrix}')
example('\\text{shear:}', { { 1, 1 }, { 0, 1 } }, '\\begin{bmatrix} 1 & 1 \\\\ 0 & 1 \\end{bmatrix}')

scene:install()
