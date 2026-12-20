-- ChangeOfBasisPreview: one vector, two languages: (-1, 2) in the
-- standard basis and in another one (stand-in pi creatures).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local function scale_basis_vectors(scene, vector, sum_color)
  local i_hat, j_hat = scene.i_hat, scene.j_hat
  i_hat:save_state()
  j_hat:save_state()
  scene:play(m.ApplyMethod(i_hat, function(v) v:scale(vector[1], { about_point = v:get_start() }) end))
  scene:play(m.ApplyMethod(j_hat, function(v) v:scale(vector[2], { about_point = v:get_start() }) end))
  scene:play(m.ApplyMethod(j_hat, function(v) v:shift(i_hat:get_end() - v:get_start()) end))
  local sum_vect = m.Vector(j_hat:get_end(), { color = sum_color })
  scene:play(m.Create(sum_vect))
  scene:wait(2)
  scene:play(m.FadeOut(sum_vect), m.Restore(i_hat), m.Restore(j_hat))
  scene:wait()
end

return function(scene)
  scene:section('Change of basis preview', { source = 771 })
  scene:clear()
  scene:setup_linear_transformation({
    include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_WIDTH, faded_line_ratio = 0 },
  })
  local vector = { -1, 2 }
  local randy = m.Randolph()
  local pinky = m.Mortimer({ color = m.PINK })
  randy:to_corner(m.DL)
  pinky:to_corner(m.DR)
  scene.plane:fade()
  scene:add_foreground_mobject(randy, pinky)
  local coords = m.Matrix(vector)
  coords:add_background_rectangle()
  scene:add_foreground_mobject(coords)
  coords:move_to(randy:get_corner(m.UR), m.DL)
  coords:generate_target()
  coords.target:move_to(pinky:get_corner(m.UL), m.DR)
  randy:change_mode('speaking')
  scene:play(m.Write(coords))
  scale_basis_vectors(scene, vector, m.PINK)
  pinky:change_mode('speaking')
  scene:apply_transposed_matrix({ { 2, 1 }, { -1, 1 } }, { added_anims = { m.MoveToTarget(coords) } })
  randy:change_mode('erm')
  scene:play(
    m.ApplyMethod(scene.i_hat, function(v) v:set_color(m.YELLOW) end),
    m.ApplyMethod(scene.j_hat, function(v) v:set_color(m.MAROON_B) end)
  )
  scale_basis_vectors(scene, vector, m.PINK)
end
