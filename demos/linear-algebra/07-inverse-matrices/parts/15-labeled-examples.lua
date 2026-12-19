-- SquishExmapleWithWords, FullRankExmapleWithWords, SquishExmapleDet, FullRankExmapleDet: A squishes space or keeps it 2D: determinant zero or not.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- LabeledExample: the linear system with a title under the equation.
local function labeled_example(scene, cfg)
  local equation = C.linear_system(scene)
  local title = m.TexText(cfg.title)
  title:next_to(equation, m.DOWN, 1)
  title:add_background_rectangle()
  title:shift_onto_screen()
  scene:add_foreground_mobject(title)
  if cfg.show_square then scene:add_unit_square() end
  scene:wait()
  scene:apply_transposed_matrix(cfg.t_matrix)
  scene:wait()
end

local squish = { { -2, -1 }, { 2, 1 } }
local full = { { 3, 0 }, { 2, 1 } }

return function(scene)
  scene:section('Squishing to a lower dimension', { source = 205 })
  labeled_example(scene, { title = '$A$ squishes things to a lower dimension', t_matrix = squish })
  scene:section('Keeping things 2D', { source = 213 })
  labeled_example(scene, { title = '$A$ keeps things 2D', t_matrix = full })
  scene:section('Zero determinant', { source = 220 })
  labeled_example(scene, { title = '$\\det(A) = 0$', t_matrix = squish, show_square = true })
  scene:section('Nonzero determinant', { source = 225 })
  labeled_example(scene, { title = '$\\det(A) \\ne 0$', t_matrix = full, show_square = true })
end
