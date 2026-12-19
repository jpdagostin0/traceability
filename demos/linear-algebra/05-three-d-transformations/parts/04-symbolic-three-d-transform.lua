-- SymbolicThreeDTransform: L(v) takes a three-dimensional input vector to a
-- three-dimensional output vector.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

local CONFIG = {
  input_coords = { 2, 6, -1 },
  output_coords = { 3, 2, 0 },
  title = 'Three-dimensional transformation',
}

return function(scene)
  scene:section('A 3D transformation', { source = 52 })
  scene:clear()
  S.flat_camera(scene)
  local in_vect = m.Matrix(CONFIG.input_coords)
  local out_vect = m.Matrix(CONFIG.output_coords)
  in_vect:set_color(m.BLUE)
  out_vect:set_color(m.GREEN)
  local func = m.Tex('L(\\vec{\\textbf{v}})')
  local point = m.VectorizedPoint(func:get_center())
  in_vect:next_to(func, m.LEFT, 1)
  out_vect:next_to(func, m.RIGHT, 1)
  local in_words = m.TexText('Input', { color = m.BLUE_C })
  in_words:next_to(in_vect, m.DOWN)
  local out_words = m.TexText('Output', { color = m.GREEN_C })
  out_words:next_to(out_vect, m.DOWN)

  local title = m.TexText(CONFIG.title)
  title:to_edge(m.UP)
  scene:add(title)

  scene:play(m.Write(func))
  scene:play(m.Write(in_vect), m.Write(in_words))
  scene:wait()
  scene:add(in_vect:copy())
  scene:play(m.Transform(in_vect, point, { lag_ratio = 0.5 }))
  scene:play(m.Transform(in_vect, out_vect, { lag_ratio = 0.5 }))
  scene:add(out_words)
  scene:wait()
end
