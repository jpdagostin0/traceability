-- NextVideo: next video: inverse matrices, column space and null space.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video', { source = 582 })
  scene:clear()
  local title = m.TexText('Next video: Inverse matrices, column space and null space')
  title:set_width(m.FRAME_WIDTH - 2)
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  -- The screen showed chapter 7's system of equations in the video.
  local function hex(c) return string.format('#%06X', c) end
  local x, y, z = hex(m.X_COLOR), hex(m.Y_COLOR), hex(m.Z_COLOR)
  local lines = m.VGroup()
  for _, row in ipairs({ { '2', '5', '3', '-3' }, { '4', '0', '8', '0' }, { '1', '3', '0', '2' } }) do
    lines:add(m.Tex(string.format('%s\\textcolor{%s}{x}+%s\\textcolor{%s}{y}+%s\\textcolor{%s}{z}=%s',
      row[1], x, row[2], y, row[3], z, row[4])))
  end
  lines:arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
  lines:scale(0.8)
  lines:move_to(rect)
  scene:add(lines)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
end
