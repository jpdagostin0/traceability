-- LinearlyDependentColumns: columns (2, 1) and (-2, -1) squish the plane onto
-- a line.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.columns'

return function(scene)
  scene:section('Linearly dependent columns', { source = 561 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })
  local title = m.TexText('Linearly dependent')
  local subtitle = m.TexText('columns')
  title:add_background_rectangle()
  subtitle:add_background_rectangle()
  subtitle:next_to(title, m.DOWN)
  local group = m.VGroup(title, subtitle)
  group:shift(m.UP):to_edge(m.LEFT)
  group:set_color(m.YELLOW)
  lt:add_foreground_mobject(group)
  C.move_matrix_columns(scene, lt, { { 2, 1 }, { -2, -1 } })
end
