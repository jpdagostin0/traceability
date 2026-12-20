-- FinalSlide: the formal definition of linear (additivity and scaling), and
-- why the visual one is equivalent.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('The formal definition', { source = 648 })
  scene:clear()
  -- One paragraph filling FRAME_HEIGHT - 2 as in the source: lines of ~70
  -- characters keep the text large enough to read in the reader pane.
  local intro = m.TexText('Technically, the definition of “linear” is as follows: A transformation \\\\'
    .. 'L is linear if it satisfies these two properties:')
  local props = m.Tex('L(\\vec{\\textbf{v}} + \\vec{\\textbf{w}}) = L(\\vec{\\textbf{v}}) + L(\\vec{\\textbf{w}})'
    .. '\\qquad \\text{“Additivity”} \\\\ L(c\\vec{\\textbf{v}}) = c L(\\vec{\\textbf{v}})'
    .. '\\qquad \\text{“Scaling”}', { display = true })
  local outro = m.TexText('I’ll talk about these properties later on, but I’m a big believer in \\\\'
    .. 'first understanding things visually. Once you do, it becomes much \\\\'
    .. 'more intuitive why these two properties make sense. So for now, you \\\\'
    .. 'can feel fine thinking of linear transformations as those which keep \\\\'
    .. 'grid lines parallel and evenly spaced (and which fix the origin in \\\\'
    .. 'place), since this visual definition is actually equivalent to the two \\\\'
    .. 'properties above.')
  local text = m.VGroup(intro, props, outro):arrange(m.DOWN, 0.5)
  text:set_width(m.FRAME_WIDTH - 1)
  if text:get_height() > m.FRAME_HEIGHT - 2 then text:set_height(m.FRAME_HEIGHT - 2) end
  text:to_edge(m.UP)
  scene:add(text)
  scene:wait(10)
end
