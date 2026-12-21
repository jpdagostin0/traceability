-- AddVectorsCoordinateByCoordinate: adding vectors entry by entry.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Coordinate by coordinate', { source = 180 })
  -- The video composites this over AddTwoFunctions' final frame, the sum
  -- large at the bottom right of the graph.
  local v1 = m.Matrix({ 'x_1', 'y_1', 'z_1' })
  local v2 = m.Matrix({ 'x_2', 'y_2', 'z_2' })
  local v_sum = m.Matrix({ 'x_1 + x_2', 'y_1 + y_2', 'z_1 + z_2' })
  for _, v in ipairs({ v1, v2, v_sum }) do
    v:get_entries()[1]:set_color(m.X_COLOR)
    v:get_entries()[2]:set_color(m.Y_COLOR)
    v:get_entries()[3]:set_color(m.Z_COLOR)
  end
  local plus, equals = m.Tex('+'), m.Tex('=')
  local eq = m.VGroup(v1, plus, v2, equals, v_sum):arrange(m.RIGHT)
  eq:set_width(6.5)
  eq:move_to(m.vec(0.45 + 3.25, -2.1, 0))

  scene:add(v1, plus, v2)
  scene:wait()
  scene:play(m.Write(equals), m.Write(v_sum:get_brackets()))
  scene:play(m.Transform(v1:get_entries():copy(), v_sum:get_entries()),
    m.Transform(v2:get_entries():copy(), v_sum:get_entries():copy()))
  scene:wait()
end
