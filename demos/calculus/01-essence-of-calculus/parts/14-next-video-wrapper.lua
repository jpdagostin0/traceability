-- NextVideoWrapper: a frame for the next chapters' preview.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next: derivatives', { source = 868 })
  scene:clear()
  local rect = m.Rectangle({ height = 9, width = 16, color = m.WHITE })
  rect:set_height(1.5 * m.FRAME_HEIGHT / 2)
  local titles = {}
  for k, entry in ipairs({ { 2, 'The paradox of the derivative' }, { 3, 'Derivative formulas through geometry' } }) do
    titles[k] = m.TexText('Chapter ' .. entry[1] .. ':', entry[2], { arg_separator = ' ' }):to_edge(m.UP)
  end
  rect:next_to(m.VGroup(titles[1], titles[2]), m.DOWN)
  scene:add(titles[1])
  scene:play(m.Create(rect))
  scene:wait(3)
  scene:play(m.Transform(titles[1], titles[2]))
  scene:wait(3)
end
