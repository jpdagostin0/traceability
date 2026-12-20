-- ThisSeriesOrdering: this series puts dot products at chapter 7.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('This series pushed them back', { source = 27 })
  scene:clear()
  -- RandolphScene's Randolph is about 2.2 tall in the video (measured).
  local randy = m.Randolph({ height = 2.2 }):to_corner(m.DL)
  -- 2016 manim rotated about the origin: Randolph ends in the lower right.
  randy:flip(m.UP, { about_point = m.ORIGIN })
  local title = m.TexText('Essence of linear algebra')
  title:scale(1.2):set_color(m.BLUE)
  title:to_corner(m.UL)
  local line = m.Line(m.LEFT * (m.FRAME_WIDTH / 2), m.RIGHT * (m.FRAME_WIDTH / 2), { color = m.WHITE })
  line:next_to(title, m.DOWN, m.SMALL_BUFF)
  line:to_edge(m.LEFT, 0)
  local chapters = m.VGroup()
  for _, s in ipairs({
    'Chapter 1: Vectors, what even are they?',
    'Chapter 2: Linear combinations, span and bases',
    'Chapter 3: Matrices as linear transformations',
    'Chapter 4: Matrix multiplication as composition',
    'Chapter 5: The determinant',
    'Chapter 6: Inverse matrices, column space and null space',
    'Chapter 7: Dot products and duality',
    'Chapter 8: Cross products via transformations',
    'Chapter 9: Change of basis',
    'Chapter 10: Eigenvectors and eigenvalues',
    'Chapter 11: Abstract vector spaces',
  }) do
    chapters:add(m.TexText(s, { font_size = 36 }))
  end
  chapters:arrange(m.DOWN, m.SMALL_BUFF, { aligned_edge = m.LEFT })
  chapters:set_height(0.75 * m.FRAME_HEIGHT)
  chapters:next_to(line, m.DOWN, m.SMALL_BUFF)
  chapters:to_edge(m.RIGHT)

  scene:add(title, randy)
  scene:play(m.ShowCreation(line))
  scene:play(m.FadeIn(chapters, { lag_ratio = 0.5, run_time = 3 }),
    m.ApplyMethod(randy, function(r) r:change_mode('sassy') end))
  scene:play(m.ApplyMethod(randy, function(r) r:look(m.UL) end))
  scene:play(chapters[7]:animate():set_color(m.PINK))
  scene:wait(6)
end
