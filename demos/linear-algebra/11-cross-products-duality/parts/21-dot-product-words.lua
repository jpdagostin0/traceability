-- DotProductWords: p . (x, y, z) = (length of projection) x (length of
-- p), written over the 3D view.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Length of projection times length of p', { source = 606 })
  local view = C.ctx.view
  local p_tex = '$' .. C.vect_tex('p') .. '$'
  local lhs = m.Tex(C.ctex(C.vect_tex('p'), C.P_COLOR) .. '\\cdot\\begin{bmatrix}x\\\\y\\\\z\\end{bmatrix}')
  local equals = m.Tex('=')
  local words1 = m.TexText('(Length of projection)')
  local times = m.Tex('\\times')
  local words2 = m.TexText('(Length of', p_tex, ')', { arg_separator = ' ' })
  words2[2]:set_color(C.P_COLOR)
  local row = m.VGroup(lhs, equals, words1, times, words2)
  row:arrange(m.RIGHT, 0.15)
  row:set_width(m.FRAME_WIDTH - 1)
  row:to_edge(m.UP, 0.3)
  local backing = m.BackgroundRectangle(row)
  scene:add(backing, lhs)
  view:play({}, 1, { m.Write(equals) })
  view:play({}, 1, { m.Write(words1) })
  view:wait(1)
  view:play({}, 1, { m.Write(times), m.Write(words2) })
  view:wait(2)
  C.ctx.words = m.VGroup(backing, row)
end
