-- Square matrices so far: 2x2 matrices take the plane to itself and 3x3
-- matrices take space to itself. The video shows clips of the earlier
-- chapters here (no Scene class in footnote2.py); this part redraws them
-- with the same LinearTransformationScene and a 3D grid.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local A2 = { { 3, 1 }, { 1, 2 } }
local A3 = { { 1, 0, 1 }, { 1, 1, 0 }, { 0, 1, 1 } }

local function matrix_card(rows, label)
  local matrix = m.Matrix(rows, { font_size = 36 })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  local words = m.TexText(label, { font_size = 36, color = m.YELLOW })
  local card = m.VGroup(matrix, words):arrange(m.DOWN, 0.2)
  card:add_background_rectangle({ fill_opacity = 0.85, buff = 0.15 })
  card:to_corner(m.UL, 0.3)
  return card
end

return function(scene)
  scene:section('2D to 2D: 2x2 matrices', { source = 15 })
  scene:clear()
  C.flat(scene)
  local lts = scene:setup_linear_transformation({ clear = false })
  local card = matrix_card(A2, '2D $\\to$ 2D')
  scene:add_foreground_mobject(card)
  scene:play(m.FadeIn(card))
  lts:apply_matrix(A2)
  scene:wait(1)

  scene:section('3D to 3D: 3x3 matrices', { source = 21 })
  scene:clear()
  C.space(scene, { zoom = 1, focus = { 0, 0, 0.3 } })
  local axes = C.axes(4)
  local lattice = C.lattice(1)
  local basis = C.basis(true)
  local card3 = matrix_card(A3, '3D $\\to$ 3D'):fix_in_frame()
  scene:add(axes)
  scene:play(m.FadeIn(lattice), m.FadeIn(basis), m.FadeIn(card3))
  scene:begin_ambient_camera_rotation(0.06)
  scene:play(m.ApplyMatrix(A3, lattice), m.ApplyMatrix(A3, basis), { run_time = 4 })
  scene:wait(2)
  scene:stop_ambient_camera_rotation()
end
