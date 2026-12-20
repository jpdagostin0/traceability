-- TwoKeyIdeas: what to remember from the previous chapter: e^{st}, and
-- functions in physics as sums of exponentials.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Two key ideas', { source = 77 })
  scene:clear()
  local title = m.Text('Key ideas from the last chapter', { font_size = 60 }):to_edge(m.UP)
  local underline = m.Line(title:get_corner(m.DL), title:get_corner(m.DR), { stroke_width = 2 }):shift(0.1 * m.DOWN)
  scene:add(title, underline)
  local ideas = m.VGroup(
    m.VGroup(m.TexText('1)'), m.TexText('How to think about'), L.tex('e^{{s}{t}}', { font_size = 60 })),
    m.VGroup(m.TexText('2)'), m.TexText('Often, for functions in physics,'),
      L.tex('f({t}) = \\sum_{n=1}^N c_n e^{s_n {t}}', { display = true }))
  )
  for _, idea in ipairs(ideas.submobjects) do idea:arrange(m.RIGHT, 0.25) end
  ideas:arrange(m.DOWN, 1.0, { aligned_edge = m.LEFT })
  ideas:to_edge(m.LEFT)
  scene:play(m.LaggedStartMap(m.FadeIn, m.VGroup(ideas[1][1], ideas[2][1]), { lag_ratio = 0.5 }))
  scene:wait()
  for _, idea in ipairs(ideas.submobjects) do
    scene:play(m.Write(m.VGroup(idea[2], idea[3])))
    scene:wait()
  end
end
