-- ScaleVectorByCoordinates: scaling a vector entry by entry.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Scaling coordinate by coordinate', { source = 200 })
  -- Composited over ScaleFunction's final frame in the video, large and
  -- below the graph's right half.
  local two, dot, equals = m.Tex('2'), m.Tex('\\cdot'), m.Tex('=')
  local v1 = m.Matrix({ 'x', 'y', 'z' })
  v1:get_entries():set_color_by_gradient(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  local rows, two_targets, letters = {}, m.VGroup(), m.VGroup()
  for i, entry in ipairs(v1:get_entries().submobjects) do
    local t = m.Tex('2')
    local letter = entry:copy()
    rows[i] = { m.VGroup(t, letter):arrange(m.RIGHT, 0.1) }
    two_targets:add(t)
    letters:add(letter)
  end
  local v2 = m.MobjectMatrix(rows)
  local eq = m.VGroup(two, dot, v1, equals, v2):arrange(m.RIGHT)
  eq:set_height(3)
  eq:move_to(m.vec(3.3, -1.9, 0))

  scene:add(two, dot, v1)
  scene:play(m.Write(equals), m.Write(v2:get_brackets()))
  scene:play(m.Transform(m.VGroup(two:copy(), two:copy(), two:copy()), two_targets),
    m.Transform(v1:get_entries():copy(), letters))
  scene:wait()
end
