-- ApplyTwoSuccessiveTransforms: the right matrix's transformation (the
-- quarter turn about the y axis), then the left one's (the example matrix),
-- with the product written over the picture. (An empty class in
-- footnote.py: the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Two transformations in a row', { source = 214 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 0.85 })
  local axes = S.axes()
  local lattice = S.lattice({ opacity = 0.4 })
  local basis = S.basis()
  scene:add(axes, lattice, basis)
  local second = m.Matrix(S.EXAMPLE, { font_size = 36 }):set_color(m.PINK)
  local first = m.Matrix(S.ROTATE_Y, { font_size = 36 })
  first:set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  local product = m.VGroup(second, first):arrange(m.RIGHT, 0.1)
  product:to_corner(m.UL, 0.4)
  local first_word = m.TexText('First', { font_size = 36 }):next_to(first, m.DOWN)
  local second_word = m.TexText('Second', { color = m.PINK, font_size = 36 }):next_to(second, m.DOWN)
  S.hud(product)
  S.hud(first_word)
  S.hud(second_word)
  -- A backing keeps the transformed lattice from running through the HUD.
  local backing = S.hud(m.BackgroundRectangle(m.VGroup(product, first_word, second_word),
    { buff = 0.15, fill_opacity = 0.85 }))
  scene:add(backing)
  scene:play(m.FadeIn(product))
  scene:begin_ambient_camera_rotation(0.04)
  scene:play(m.FadeIn(first_word))
  S.apply(scene, S.ROTATE_Y, { lattice, basis }, { run_time = 3 })
  scene:wait()
  scene:play(m.FadeIn(second_word))
  S.apply(scene, S.EXAMPLE, { lattice, basis }, { run_time = 3 })
  scene:wait(2)
  scene:stop_ambient_camera_rotation()
end
