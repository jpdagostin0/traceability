-- ToolsOfLinearAlgebra: the tools of linear algebra apply to all of them.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('The tools of linear algebra', { source = 708 })
  scene:clear()
  local words = m.VGroup(m.TexText('Linear transformations'), m.TexText('Null space'), m.TexText('Eigenvectors'),
    m.TexText('Dot products'), m.TexText('$\\vdots$'))
  words:arrange(m.DOWN, m.MED_SMALL_BUFF, { aligned_edge = m.LEFT })
  words[5]:next_to(words[4], m.DOWN)
  scene:play(m.FadeIn(words, { lag_ratio = 0.5, run_time = 3 }))
  scene:wait()
end
