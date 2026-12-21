-- DeterminantIsVolumeOfParallelepiped: the determinant is the volume of the parallelepiped.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Determinant = volume', { source = 378 })
  -- Composited small in the upper left over the 3D footage in the video.
  for _, mob in ipairs(scene.mobjects) do
    if mob.letters_word then scene:remove(mob) end
  end
  local matrix = m.Matrix({ { 1, 0, 0.5 }, { 0.5, 1, 0 }, { 1, 0, 1 } })
  matrix:shift(m.LEFT * 3)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  local det_text = m.get_det_text(matrix)
  local eq = m.Tex('=')
  eq:next_to(det_text, m.RIGHT)
  local words = m.TexText('Volume of this \\\\', 'parallelepiped')
  words[2]:set_color_by_gradient(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  words:next_to(eq, m.RIGHT)
  m.VGroup(matrix, det_text, eq, words):scale(0.6):to_corner(m.UL)
  scene:play(m.Write(matrix))
  scene:wait()
  scene:play(m.Write(det_text), m.Write(words), m.Write(eq))
  scene:wait()
end
