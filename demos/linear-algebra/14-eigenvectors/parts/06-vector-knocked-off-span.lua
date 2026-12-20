-- VectorKnockedOffSpan: a vector's span, and the vector knocked off it.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Knocked off its span', { source = 96 })
  C.example_scene(scene)
  local vector = m.Vector({ 2, 1 }, { color = m.YELLOW })
  local line = C.span_line({ 2, 1 }, 4)
  vector:scale(0.7, { about_point = m.ORIGIN })
  -- Lower on the line than manim's 0.75: the reader's larger text would
  -- otherwise run under the matrix.
  local span_label = C.boxed(m.TexText('Span')):scale(0.85)
  span_label:move_to(line:point_from_proportion(0.68), m.DR):shift(m.LEFT * m.MED_SMALL_BUFF)
  local top_words = C.boxed(m.TexText('Vector gets knocked')):scale(0.85)
  local off = C.boxed(m.TexText('off')):scale(0.85)
  off:next_to(span_label, m.LEFT, 0.15)
  top_words:next_to(m.VGroup(off, span_label), m.UP, 0.1, m.RIGHT)
  scene:add_vector(vector)
  scene:wait()
  scene:play(m.Create(line), m.Write(span_label))
  scene:add_foreground_mobject(span_label)
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix)
  scene:play(m.Write(top_words), m.Write(off))
  scene:wait()
end
