-- NextVideo: linear combinations, span and bases come next.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video', { source = 567 })
  scene:clear()
  local title = m.TexText('Next video: Linear combinations, span, and bases')
  if title:get_width() > m.FRAME_WIDTH - 1 then title:set_width(m.FRAME_WIDTH - 1) end
  title:to_edge(m.UP)
  -- The screen shows the next video: a linear combination 1.25 v + 0.38 w
  -- on a faded plane (a still).
  local rect = m.Screen({ height = 6, color = m.BLUE, content = function()
    local plane = m.NumberPlane({ x_range = { -5, 5, 1 }, y_range = { -3, 3, 1 } }):fade(0.6)
    local o = plane:c2p(0, 0)
    local v = m.Vector(plane:c2p(1, 2) - o, { color = m.MAROON_C, stroke_width = 3 }):shift(o)
    local w = m.Vector(plane:c2p(2, -1) - o, { color = m.BLUE, stroke_width = 3 }):shift(o):fade(0.6)
    local sv = m.Vector(plane:c2p(1.25, 2.5) - o, { color = m.MAROON_C, stroke_width = 3 }):shift(o)
    local sw = m.Vector(plane:c2p(0.76, -0.38) - o, { color = m.BLUE, stroke_width = 3 }):shift(plane:c2p(1.25, 2.5))
    local sum = m.Vector(plane:c2p(2.01, 2.12) - o, { color = m.PINK, stroke_width = 3 }):shift(o)
    local lv = m.Tex('1.25\\vec{\\textbf{v}}', { font_size = 32 }):next_to(sv:get_center(), m.LEFT, 0.15)
    local lw = m.Tex('0.38\\vec{\\textbf{w}}', { font_size = 32 }):next_to(sw:get_center(), m.UP, 0.15)
    v:fade(1)
    return m.VGroup(plane, w, sv, sw, sum, lv, lw)
  end })
  rect:next_to(title, m.DOWN)

  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
