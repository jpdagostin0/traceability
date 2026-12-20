-- ManyPrerequisites: transformations, determinants, linear systems and change of basis.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Many prerequisites', { source = 51 })
  scene:clear()
  local title = m.TexText('Many prerequisites')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT * m.FRAME_X_RADIUS, m.RIGHT * m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(h_line))
  local rects = {}
  for k, word in ipairs({ 'Linear transformations', 'Determinants', 'Linear systems', 'Change of basis' }) do
    local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
    rect:set_width(m.FRAME_X_RADIUS - 2)
    local word_mob = m.TexText(word)
    word_mob:next_to(rect, m.UP, m.MED_SMALL_BUFF)
    rects[k] = m.VGroup(rect, word_mob)
  end
  local grid = m.VGroup(unpack(rects))
  grid:arrange_in_grid({ n_rows = 2, n_cols = 2, buff = 0.4 })
  grid:set_height(m.FRAME_HEIGHT - 1.5)
  grid:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.Write(rects[1]))
  scene:wait()
  scene:play(m.FadeIn(rects[2]), m.FadeIn(rects[3]), m.FadeIn(rects[4]))
  scene:wait()
end
