-- PaperTitle: the title of Wigner's paper.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The unreasonable effectiveness', 5)
  local the = m.Text('The', { font_size = 60 })
  local part = m.Text('Unreasonable Effectiveness', { font_size = 60 })
  local line1 = m.VGroup(the, part):arrange(m.RIGHT, 0.2)
  local title = m.VGroup(line1, m.Text('of Mathematics in the', { font_size = 60 }),
    m.Text('Natural Sciences', { font_size = 60 }))
  title:arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT })
  for i = 2, 3 do title[i]:align_to(line1, m.LEFT) end
  title:to_corner(m.UL)
  scene:play(m.Write(title, { run_time = 3, lag_ratio = 0.1 }))
  scene:wait()
  -- FlashUnder: a flash along the underline.
  local under = m.Line(part:get_corner(m.DL), part:get_corner(m.DR)):shift(0.1 * m.DOWN)
  scene:play(
    m.ApplyMethod(part, function(p) p:set_color(m.BLUE) end),
    m.ShowPassingFlash(under, { time_width = 1.5, run_time = 2, color = m.BLUE })
  )
  scene:wait()
end
