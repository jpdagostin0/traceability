-- VectorRemainsOnSpan: (1, -1) stays on its own span, as if scaled.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Remains on its span', { source = 114 })
  C.example_scene(scene)
  local vector = m.Vector({ 1, -1 }, { color = m.YELLOW })
  local line = C.span_line({ 1, -1 }, 4)
  local words = m.VGroup(C.boxed(m.TexText('Vector remains on')), C.boxed(m.TexText('its own span')))
  words:arrange(m.DOWN, 0.1)
  words:next_to(m.ORIGIN, m.DL)
  scene:add_vector(vector)
  scene:play(m.Create(line))
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix)
  scene:play(m.Write(words))
  scene:wait()
  for k, pair in ipairs({ { 2, 1 }, { -2, 2 }, { 1, 2 } }) do
    local target = vector:copy():scale(pair[1], { about_point = m.ORIGIN })
    scene:play(m.Transform(vector, target, { run_time = pair[2] }))
    local _ = k
  end
  scene:wait()
end
