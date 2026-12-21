-- NameCoordinateSystem: numbers to vectors is a "coordinate system", and
-- i-hat, j-hat are its "basis vectors".
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Coordinate system and basis vectors', { source = 77 })
  scene:clear()
  local vector = m.Vector({ 3, 2 }, { color = m.YELLOW }) -- 2016 Vector() was YELLOW
  local coords = m.Matrix({ 3, 2 })
  local arrow = m.Tex('\\Rightarrow')
  vector:next_to(arrow, m.RIGHT, 0)
  coords:next_to(arrow, m.LEFT, m.MED_LARGE_BUFF)
  local group = m.VGroup(coords, arrow, vector)
  group:shift(m.UP * 2)
  local coordinate_system = m.TexText('“Coordinate system”')
  coordinate_system:next_to(arrow, m.UP, m.LARGE_BUFF)

  local i_hat, j_hat = m.Vector({ 1, 0 }), m.Vector({ 0, 1 })
  i_hat:set_color(m.X_COLOR)
  j_hat:set_color(m.Y_COLOR)
  local i_label = m.Tex('\\hat{\\imath}'):set_color(m.X_COLOR)
  i_label:next_to(i_hat, m.DOWN)
  local j_label = m.Tex('\\hat{\\jmath}'):set_color(m.Y_COLOR)
  j_label:next_to(j_hat, m.LEFT)
  local basis_group = m.VGroup(i_hat, j_hat, i_label, j_label)
  basis_group:shift(m.DOWN)
  local basis_words = m.TexText('“Basis vectors”')
  basis_words:shift(m.UP * basis_group:get_bottom()[2] + m.DOWN * m.MED_SMALL_BUFF - m.UP * basis_words:get_top()[2])

  scene:play(m.Write(coords))
  scene:play(m.Write(arrow), m.ShowCreation(vector))
  scene:wait()
  scene:play(m.Write(coordinate_system))
  scene:wait(2)
  scene:play(m.Write(basis_group))
  scene:play(m.Write(basis_words))
  scene:wait()
end
