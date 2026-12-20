-- ChangeToEigenBasis, first half: the eigenvectors of the opening example span the plane; use them as a basis.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Eigenvectors that span the plane', { source = 882 })
  C.example_scene(scene, { show_basis_vectors = false, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_HEIGHT, secondary_line_ratio = 0 } })
  scene.plane:fade(0.5)
  local x_vectors = C.fan(scene, { 1, 0 }, C.range(7, 1, -1), m.YELLOW, m.X_COLOR)
  local v_vectors = C.fan(scene, { -1, 1 }, C.range(4, 1, -1), m.MAROON_B, m.YELLOW)
  scene:remove(x_vectors, v_vectors)
  scene:play(m.Create(x_vectors, { run_time = 2 }))
  scene:play(m.Create(v_vectors, { run_time = 2 }))
  scene:wait()
  -- Applied there and back.
  scene:apply_transposed_matrix(scene.t_matrix, { path_arc = 0, run_time = 1.5 })
  scene:apply_inverse_transpose(scene.t_matrix, { path_arc = 0, run_time = 1.5 })
  local xs, vs = x_vectors.submobjects, v_vectors.submobjects
  local x_vector, v_vector = xs[#xs], vs[#vs]
  local words = C.boxed(m.TexText('Eigenvectors span space'))
  local new_words = C.boxed(m.TexText('Use eigenvectors as basis'))
  for _, w in ipairs({ words, new_words }) do w:next_to(m.ORIGIN, m.DL, m.MED_SMALL_BUFF):shift_onto_screen() end
  scene:play(m.Write(words))
  local fades = {}
  for k = 1, #xs - 1 do fades[#fades + 1] = m.FadeOut(xs[k]) end
  for k = 1, #vs - 1 do fades[#fades + 1] = m.FadeOut(vs[k]) end
  scene:play(unpack(fades))
  scene.moving_vectors = { x_vector, v_vector }
  scene:wait()
  scene:play(m.Transform(words, new_words))
  scene:wait()
  scene.b1, scene.b2, scene.to_fade = x_vector, v_vector, { words }
end
