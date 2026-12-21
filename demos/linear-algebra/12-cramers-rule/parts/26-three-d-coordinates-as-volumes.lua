-- ThreeDCoordinatesAsVolumes with ParallelepipedForYCoordinate and
-- ParallelepipedForXCoordinate beside it: z, y and x as determinants with
-- one column swapped for the input, i.e. signed volumes.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local View = require 'parts.space'

return function(scene, ctx)
  scene:section('Coordinates as volumes', { source = 444 })
  scene:clear()
  local view = View.new(scene, { center = { -3.6, -1.2, 0 }, scale = 1.15 })
  view.pp[3]:set_value(1)

  local colors = { C.X_COLOR, C.Y_COLOR, C.Z_COLOR }
  local coords = m.VGroup(m.Tex('x'), m.Tex('y'), m.Tex('z'))
  coords:set_color_by_gradient(unpack(colors))
  local matrix = m.IntegerMatrix({ { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } })
  matrix:set_column_colors(unpack(colors))
  local det_text = m.get_det_text(matrix)
  local equals = m.Tex('=')
  equals:next_to(det_text[1], m.LEFT)
  local columns = matrix:get_columns()

  local coord_column = coords:copy()
  for i = 1, 3 do coord_column[i]:move_to(columns[3][i]) end
  coord_column:set_color(m.WHITE)
  coord_column[3]:set_color(m.BLUE)
  local x, y, z = coords[1], coords[2], coords[3]
  for _, c in ipairs({ x, y, z }) do c:next_to(equals, m.LEFT) end
  local group = m.VGroup(x, y, z, equals, det_text, matrix, coord_column)
  -- The video: the render on the left, the determinant on the right.
  group:to_edge(m.RIGHT)
  group:set_y(0)

  scene:play(m.LaggedStart(
    m.FadeIn(z), m.FadeIn(equals), m.FadeIn(det_text), m.FadeIn(matrix.brackets),
    m.FadeIn(m.VGroup(columns[1], columns[2])), m.FadeIn(coord_column), { lag_ratio = 0.2 }
  ))
  view:turn(2)
  -- The input takes j-hat's place: the volume is y.
  coord_column:generate_target()
  coord_column.target:move_to(columns[2])
  coord_column.target:set_color_by_gradient(m.WHITE, C.Y_COLOR, m.WHITE)
  scene:play(
    m.MoveToTarget(coord_column, { path_arc = math.pi }),
    m.FadeOut(columns[2]),
    m.FadeIn(columns[3]),
    m.FadeInFromDown(y),
    m.FadeOut(z, { shift = m.UP }),
    view:set(view.pp[3], 0),
    view:set(view.pp[2], 1)
  )
  view:turn(4)
  coord_column.target = coord_column:copy()
  coord_column.target:move_to(columns[1])
  coord_column.target:set_color_by_gradient(C.X_COLOR, m.WHITE, m.WHITE)
  scene:play(
    m.MoveToTarget(coord_column, { path_arc = math.pi }),
    m.FadeOut(columns[1]),
    m.FadeIn(columns[2]),
    m.FadeInFromDown(x),
    m.FadeOut(y, { shift = m.UP }),
    view:set(view.pp[2], 0),
    view:set(view.pp[1], 1)
  )
  view:turn(4)

  scene:section('Signed volume', { source = 458 })
  -- Signed, by the right-hand rule: the order of the columns matters.
  local signed = m.TexText('Signed volume:', 'right-hand rule')
  signed:arrange(m.DOWN, m.SMALL_BUFF, { aligned_edge = m.LEFT })
  signed:next_to(group, m.DOWN, m.LARGE_BUFF, m.LEFT)
  view:turn(2, m.Write(signed))
  view:turn(8)
end
