-- A linear transformation of the plane, after 3Blue1Brown's "Essence of
-- linear algebra", chapter 3: the grid and the basis vectors i-hat and
-- j-hat move together, and where i-hat and j-hat land are the columns of
-- the matrix.
local m = require 'manim'

local A = { { 1, 3 }, { -2, 0 } }

local scene = m.Scene({
  title = 'Linear transformation',
  description = 'A grid with the basis vectors i-hat and j-hat is moved by a 2 by 2 matrix; the vectors land on the columns of the matrix.',
})

local background = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 } })
background:fade(0.75)
local plane = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 } })
local i_hat = m.Vector({ 1, 0 }, { color = m.GREEN })
local j_hat = m.Vector({ 0, 1 }, { color = m.RED })
local i_label = m.Tex('\\hat{\\imath}', { color = m.GREEN }):next_to(i_hat:get_end(), m.DOWN)
local j_label = m.Tex('\\hat{\\jmath}', { color = m.RED }):next_to(j_hat:get_end(), m.LEFT)

local matrix = m.Matrix(A):to_corner(m.UL)
local box = m.BackgroundRectangle(matrix, { buff = m.SMALL_BUFF })
local columns = m.Text('$\\hat{\\imath} \\to (1, -2)$, $\\hat{\\jmath} \\to (3, 0)$', { font_size = 32 })
columns:next_to(matrix, m.DOWN, m.MED_LARGE_BUFF):align_to(matrix, m.LEFT)

scene:add(background)
scene:play(m.Create(plane, { run_time = 2, lag_ratio = 0.05 }))
scene:play(m.GrowArrow(i_hat), m.GrowArrow(j_hat))
scene:play(m.Write(i_label), m.Write(j_label))
scene:wait(0.5)
scene:play(m.FadeOut(i_label), m.FadeOut(j_label), m.FadeIn(box), m.Write(matrix))
scene:play(
  m.ApplyMatrix(A, plane),
  m.ApplyMatrix(A, i_hat),
  m.ApplyMatrix(A, j_hat),
  { run_time = 3 }
)
scene:play(m.Indicate(i_hat), m.Indicate(j_hat))
scene:play(m.FadeIn(columns, { shift = m.UP * 0.5 }))
scene:wait(1)

scene:install()
