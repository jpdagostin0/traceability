-- ThreeDToTwoDInputWords, ThreeDToTwoDInput, ThreeDToTwoDSideBySide and
-- ThreeDToTwoDOutput: space pressed onto the plane by a 2x3 matrix, then the
-- output plane with where i-hat, j-hat and k-hat land. The 3D input and the
-- side-by-side are not in footnote2.py; this part redraws them as space
-- squishing onto the floor, seen from above at the end so it becomes the
-- 2D output.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('3d input', { source = 180 })
  scene:clear()
  C.flat(scene)
  local words = m.TexText('3d input')
  words:scale(2)
  scene:play(m.Write(words))
  scene:wait(0.5)

  scene:section('Space with three basis vectors', { source = 182 })
  scene:clear()
  C.space(scene, { theta = -70 * m.DEGREES, zoom = 1.2, focus = { 0, 0, 0 } })
  local lattice = C.lattice(1)
  local basis = C.basis(true)
  local card = m.Matrix(C.M23)
  card:set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  card:add_background_rectangle({ buff = 0.15, fill_opacity = 0.85 })
  card:to_corner(m.UL, 0.3):fix_in_frame()
  scene:play(m.FadeIn(lattice), m.FadeIn(basis), m.FadeIn(card))
  scene:begin_ambient_camera_rotation(0.08)
  scene:wait(2)

  scene:section('Squished onto the plane', { source = 185 })
  scene:move_camera({ zoom = 0.75, run_time = 3,
    added_anims = { m.ApplyMatrix(C.M23_3D, lattice), m.ApplyMatrix(C.M23_3D, basis) } })
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 }, run_time = 1 })

  scene:section('Output in 2d', { source = 189 })
  -- The video splits the frame here: the 3D input space (lattice and
  -- basis) on the left, the 2D output plane with L(i-hat), L(j-hat) and
  -- L(k-hat) on the right (in front, on black).
  scene:clear()
  local theta, zoom = -70 * m.DEGREES, 0.95
  C.space(scene, { theta = theta, zoom = zoom, focus = C.focus_right_of(-3.6, theta, zoom) })
  local lattice3 = C.lattice(1)
  local basis3 = C.basis(true)
  scene:add(C.axes(3), lattice3, basis3)
  local panel, at = C.input_panel({ 3.6, 0, 0 }, 0.55, 6.4, 8)
  panel:remove(panel.i_hat, panel.j_hat)
  local backing = m.Rectangle({ width = 7.2, height = 3 * m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 1 }):move_to({ 3.6, 0, 0 })
  panel:add_to_back(backing)
  local outputs = m.VGroup()
  for k, spec in ipairs({ { { 3, 1 }, m.X_COLOR, 'L(\\hat\\imath)', m.UR }, { { 1, 2 }, m.Y_COLOR, 'L(\\hat\\jmath)', m.LEFT },
    { { -2, -2 }, m.Z_COLOR, 'L(\\hat k)', m.RIGHT } }) do
    local arrow = m.Arrow(at(0, 0), at(spec[1][1], spec[1][2]), { buff = 0, color = spec[2], stroke_width = 5, tip_length = 0.2 })
    local label = m.Tex(spec[3], { color = spec[2], font_size = 40 }):next_to(arrow:get_end(), spec[4], 0.1)
    outputs:add(arrow, label)
  end
  local in_title = C.hud_title('3d input', { font_size = 72 }):move_to({ -3.6, 3.3, 0 })
  local title = C.hud_title('Output in 2d'):move_to({ 3.6, 3.4, 0 })
  local subwords = m.TexText('(only showing basis vectors,', '\\\\ full 3d grid would be a mess)')
  subwords:scale(0.75)
  subwords:next_to(title, m.DOWN)
  subwords:add_background_rectangle()
  card:move_to({ 1.9, -2.6, 0 })
  local hud = m.VGroup(panel, outputs, in_title, title)
  hud:fix_in_frame()
  subwords:fix_in_frame()
  scene:add(hud, card)
  scene:begin_ambient_camera_rotation(0.05)
  scene:play(m.Write(subwords))
  -- (The vectors and their labels used to be written in here: 4.5 s.)
  scene:wait(4.5)
end
