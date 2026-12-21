-- "Grid lines remain parallel and evenly spaced": the video's editing shows a
-- plain [3 1; 0 2] transformation of the grid (no matrix or basis vectors on
-- screen) with that sentence, then cuts back to FormalDefinitionOfLinear's
-- header over its transformed grid (t_matrix [[1, 1], [-0.5, 1]]).
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local T_MATRIX = { { 3, 0 }, { 1, 2 } }
local FORMAL_T_MATRIX = { { 1, 1 }, { -0.5, 1 } }

return function(scene)
  scene:section('Grid lines parallel and evenly spaced', { source = 332 })
  local header = scene.linearity_header
  scene:setup_linear_transformation({ show_basis_vectors = false })
  scene:apply_transposed_matrix(T_MATRIX, { run_time = 2 })
  scene:wait()
  local words = m.TexText('Grid lines remain ', 'parallel', ' and ', 'evenly spaced')
  words[2]:set_color(m.YELLOW)
  words[4]:set_color(m.GREEN)
  words:set_width(11.4)
  words:move_to(m.UP * 0.33)
  words:add_background_rectangle()
  scene:play(m.Write(words, { run_time = 2 }))
  scene:wait(3)
  scene:clear()
  scene:setup_linear_transformation({
    show_basis_vectors = false, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_HEIGHT, secondary_line_ratio = 1 },
  })
  scene.plane:fade()
  if header then scene:add_foreground_mobject(header) end
  scene:apply_transposed_matrix(FORMAL_T_MATRIX, { run_time = 2 })
  scene:wait()
end
