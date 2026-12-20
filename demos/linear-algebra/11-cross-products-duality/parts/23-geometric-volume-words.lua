-- GeometricVolumeWords: the volume is (area of parallelogram) x
-- (component of (x, y, z) perpendicular to v and w), written under the 3D
-- view as it shows each factor; then the projection onto the line
-- perpendicular to v and w.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Area of the parallelogram', { source = 620 })
  local view = C.ctx.view
  local v_tex = '$' .. C.vect_tex('v') .. '$'
  local w_tex = '$' .. C.vect_tex('w') .. '$'
  local words = m.VGroup(
    m.TexText('(Area of', 'parallelogram', ')$\\times$', { arg_separator = ' ' }),
    m.TexText('(Component of $(x, y, z)$', 'perpendicular to', v_tex, 'and', w_tex, ')', { arg_separator = ' ' })
  )
  words[1][2]:set_color(m.BLUE)
  words[2][3]:set_color(m.ORANGE)
  words[2][5]:set_color(C.W_COLOR)
  words:arrange(m.RIGHT, 0.2)
  words:set_width(m.FRAME_WIDTH - 1)
  words:to_edge(m.DOWN, m.SMALL_BUFF)
  local backing = m.BackgroundRectangle(words)
  scene:add(backing)
  view:play({ box = 0.3 }, 1, { m.Write(words[1]) })
  view:wait(2)
  scene:section('The perpendicular component', { source = 624 })
  view:play({ perp = 1 }, 2, { m.Write(words[2]) })
  view:wait(2)
  for _, u in ipairs({ { 1.2, 0.4, 1.7 }, { -0.6, -0.4, 1.7 }, { 0.4, -1.0, 1.7 } }) do
    view:play({ u = u }, 2)
  end

  scene:section('Project onto a perpendicular line', { source = 634 })
  view:play({ box = 0, perp = 0, line = 1 }, 2)
  view:play({ proj = 1 }, 2)
  view:wait(3)
  scene:section('Times the area', { source = 643 })
  view:play({ para = 1 }, 1, { m.Indicate(words[1]) })
  view:wait(2)
  C.ctx.words = m.VGroup(backing, words)
end
