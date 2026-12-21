-- TraditionalOrdering: dot products usually come right after vectors.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Traditional ordering', { source = 20 })
  scene:clear()
  -- RandolphScene's Randolph is about 2.2 tall in the video (measured).
  local randy = m.Randolph({ height = 2.2 }):to_corner(m.DL)
  local title = m.TexText('Traditional ordering:')
  title:set_color(m.YELLOW)
  title:scale(1.2)
  title:to_corner(m.UL)
  local topics = m.VGroup()
  for _, s in ipairs({ 'Topic 1: Vectors', 'Topic 2: Dot products', '$\\vdots$', '(everything else)', '$\\vdots$' }) do
    topics:add(m.TexText(s))
  end
  topics:arrange(m.DOWN, m.SMALL_BUFF, { aligned_edge = m.LEFT })
  scene:add(randy)
  scene:play(m.Write(title, { run_time = 1 }), m.FadeIn(topics, { run_time = 3, lag_ratio = 0.5 }))
  scene:play(topics[2]:animate():set_color(m.PINK))
  scene:wait()
end
