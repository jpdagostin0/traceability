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
  local card = m.Matrix(C.M23, { font_size = 36 })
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
  scene:clear()
  C.flat(scene)
  local lts = scene:setup_linear_transformation({
    clear = false,
    show_basis_vectors = false,
    foreground_plane_kwargs = { background_line_style = { stroke_color = m.GREY }, faded_line_ratio = 0 },
  })
  local title = m.TexText('Output in 2d')
  title:to_edge(m.UP, m.SMALL_BUFF)
  local subwords = m.TexText('(only showing basis vectors,', '\\\\ full 3d grid would be a mess)')
  subwords:scale(0.75)
  subwords:next_to(title, m.DOWN)
  title:add_background_rectangle()
  subwords:add_background_rectangle()
  scene:add(title, card)
  local vectors = {}
  for k, spec in ipairs({ { { 3, 1 }, m.X_COLOR }, { { 1, 2 }, m.Y_COLOR }, { { -2, -2 }, m.Z_COLOR } }) do
    vectors[k] = lts:add_vector(spec[1], { color = spec[2], run_time = 0.5 })
  end
  for k, tex in ipairs({ 'L(\\hat\\imath)', 'L(\\hat\\jmath)', 'L(\\hat k)' }) do
    lts:label_vector(vectors[k], tex)
  end
  scene:play(m.Write(subwords))
end
