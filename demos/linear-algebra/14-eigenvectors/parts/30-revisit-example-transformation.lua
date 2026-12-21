-- RevisitExampleTransformation: det(A - lambda I) = (3 - lambda)(2 - lambda) for the opening example, its roots 2 and 3, and the line A - 2I squishes to zero.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Back to the first example', { source = 566 })
  C.example_scene(scene)
  C.introduce_matrix(scene)
  local seeking = C.boxed(m.TexText('Seeking eigenvalue'))
  local lamb = m.Tex('\\lambda', { color = C.LAMBDA })
  local words = m.VGroup(seeking, lamb):arrange(m.RIGHT, 0.2)
  words:next_to(scene.matrix, m.DOWN, m.LARGE_BUFF)
  scene:play(m.Write(words))
  scene:wait()
  local anims, movers = C.lambda_to_diag(scene, lamb:copy())
  scene:add(unpack(movers))
  scene:play(unpack(anims))
  scene:add_foreground_mobject(unpack(movers))
  scene:wait()
  scene:section('Its determinant', { source = 581 })
  C.show_determinant(scene, { to_fade = { words },
    roots = { '\\lambda', '=2', '\\text{ or }', '\\lambda', '=3' }, root_colors = { C.LAMBDA, nil, nil, C.LAMBDA } })

  -- show_diagonally_altered_transform
  scene:section('Plug in lambda = 2', { source = 609 })
  -- Waits pace the steps to the video's narration.
  scene:wait()
  for _, entry in ipairs(scene.diag_entries) do
    local l = entry[3]
    local two = m.Tex('2', { color = C.LAMBDA }):move_to(l):set_z_index(100)
    scene:play(m.Transform(l, two))
  end
  scene:play(m.Restore(scene.plane), m.Restore(scene.i_hat), m.Restore(scene.j_hat))
  scene:wait(4)
  local xy = m.Matrix({ 'x', 'y' })
  xy:set_color(m.YELLOW)
  local zero = m.Matrix({ 0, 0 })
  for _, a in ipairs({ xy, zero }) do
    a:set_height(scene.matrix:get_height())
    a:add_background_rectangle()
  end
  xy:next_to(scene.matrix, m.RIGHT)
  local equals = C.boxed(m.Tex('=')):next_to(xy, m.RIGHT)
  zero:next_to(equals, m.RIGHT)
  scene:play(m.Write(xy), m.Write(equals), m.Write(zero))
  scene:add_foreground_mobject(xy, equals, zero)
  scene:wait(6)
  local vectors = C.fan(scene, { -1, 1 }, { 4, 3, 2, 1 }, m.MAROON_B, m.YELLOW)
  scene:remove(vectors)
  for _, v in ipairs(vectors.submobjects) do v:save_state() end
  scene:play(m.Create(vectors, { lag_ratio = 0.5, run_time = 2 }))
  scene:wait(3)
  scene:apply_transposed_matrix(C.minus_lambda(scene.t_matrix, 2))
  scene:wait()
  local restores = { m.Restore(scene.plane), m.Restore(scene.i_hat), m.Restore(scene.j_hat),
    m.FadeOut(xy), m.FadeOut(equals), m.FadeOut(zero) }
  for _, v in ipairs(vectors.submobjects) do restores[#restores + 1] = m.Restore(v) end
  scene:play(unpack(restores))

  -- show_unaltered_transform
  scene:section('The unaltered matrix', { source = 635 })
  local anims2 = {}
  for _, entry in ipairs(scene.diag_entries) do
    local target = entry[1]:copy():move_to(entry)
    anims2[#anims2 + 1] = m.Transform(entry[1], target)
    anims2[#anims2 + 1] = m.FadeOut(entry[2])
    anims2[#anims2 + 1] = m.FadeOut(entry[3])
  end
  local brace = m.Brace(scene.matrix, m.DOWN)
  local brace_text = C.boxed(brace:get_text('Unaltered matrix'))
  anims2[#anims2 + 1] = m.Transform(scene.lambda_equals_two, brace_text)
  anims2[#anims2 + 1] = m.GrowFromCenter(brace)
  scene:play(unpack(anims2))
  scene:add_foreground_mobject(brace)
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix)
  scene:wait()
end
