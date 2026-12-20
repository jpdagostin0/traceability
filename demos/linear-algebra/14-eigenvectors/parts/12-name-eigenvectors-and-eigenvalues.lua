-- NameEigenvectorsAndEigenvalues: the vectors that stay on their span are eigenvectors; their stretch factors are eigenvalues.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Only these stay on their span', { source = 179 })
  C.example_scene(scene, { show_basis_vectors = false })
  C.remove_matrix(scene)
  local x_vectors = C.fan(scene, { 1, 0 }, C.range(math.floor(m.FRAME_X_RADIUS) + 1, 1, -1), m.YELLOW, m.X_COLOR)
  scene:remove(x_vectors)
  local sneak_vectors = C.fan(scene, { -1, 1 }, C.range(math.floor(m.FRAME_Y_RADIUS), 0.5, -0.5), m.MAROON_B, m.YELLOW)
  scene:remove(sneak_vectors)

  local function labels(n, color, angle)
    local words = C.boxed(m.TexText('Stretched by ' .. n))
    words:next_to(m.vec(0, -0.2, 0), m.DOWN)
    words:next_to(words:get_center(), m.LEFT, 1.5)
    local eigen_word = C.boxed(m.TexText('Eigenvectors'))
    eigen_word:move_to(words)
    local val = C.boxed(m.TexText('with eigenvalue ' .. n))
    val:set_color(color)
    val:next_to(words, m.DOWN, m.SMALL_BUFF, m.RIGHT)
    if angle then
      m.VGroup(words, eigen_word, val):rotate(angle, { about_point = m.ORIGIN })
    end
    words.target, words.eigen_val_words = eigen_word, val
    return words
  end
  local x_words = labels(3, m.X_COLOR)
  local sneak_words = labels(2, m.YELLOW, -math.pi / 4)

  local non_eigen = m.Vector({ 1, 1 }, { color = m.PINK })
  local non_eigen_span = C.span_line({ 1, 1 }, m.FRAME_Y_RADIUS, m.RED)
  non_eigen_span:fade(0.5)
  local non_eigen_words = C.boxed(C.text('Knocked off \\\\ its own span'))
  non_eigen_words:scale(0.7)
  non_eigen_words:next_to(non_eigen:get_end(), m.RIGHT)

  for _, vectors in ipairs({ x_vectors, sneak_vectors }) do scene:play(m.Create(vectors, { run_time = 1 })) end
  scene:wait()
  for _, words in ipairs({ x_words, sneak_words }) do
    scene:play(m.Write(words, { run_time = 1.5 }))
    scene:add_foreground_mobject(words)
    scene:wait()
  end
  scene:play(m.GrowArrow(non_eigen))
  scene:play(m.Create(non_eigen_span), m.Write(non_eigen_words))
  scene:add(non_eigen)
  scene:add_vector(non_eigen, { animate = false })
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix, { path_arc = 0, added_anims = { m.FadeOut(non_eigen_words) } })
  scene:wait(2)
  scene:play(m.FadeOut(non_eigen), m.FadeOut(non_eigen_span))
  scene:section('Eigenvectors and eigenvalues', { source = 202 })
  scene:play(m.Transform(x_words, x_words.target), m.Transform(sneak_words, sneak_words.target))
  scene:wait()
  for _, words in ipairs({ x_words, sneak_words }) do
    scene:play(m.Write(words.eigen_val_words), { run_time = 2 })
    scene:wait()
  end
end
