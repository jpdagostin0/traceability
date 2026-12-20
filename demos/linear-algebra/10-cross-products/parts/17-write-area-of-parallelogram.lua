-- WriteAreaOfParallelogram: "Area of parallelogram = 2.5", over the 3D shot.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Its area is 2.5', { source = 318 })
  local words = m.TexText('Area of ', 'parallelogram', ' $=$ ', '$2.5$')
  words:set_color_by_tex('parallelogram', m.BLUE)
  words:set_color_by_tex('$2.5$', m.BLUE)
  words:to_edge(m.UP)
  local result = words[4]
  local shown = m.VGroup(words[1], words[2], words[3])
  local backing = m.BackgroundRectangle(words)
  m.VGroup(backing, shown, result):fix_in_frame()
  scene:add(backing)
  scene:play(m.Write(shown))
  scene:wait()
  scene:play(m.Write(result, { run_time = 1 }))
  scene:wait()
  C.ctx.area_words = m.VGroup(backing, shown, result)
end
