-- OpeningQuote: Deligne on the difficulty of a proof.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

-- 2016 OldTexText set the quote as a paragraph wrapped at LaTeX's text width
-- (left-aligned lines); the lines are rebuilt here where LaTeX broke them.
return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  local sep = { arg_separator = '' }
  local lines = m.VGroup(
    m.TexText('From [Grothendieck], I have also learned not to take glory', sep),
    m.TexText('in the ', 'difficulty of a proof:', ' difficulty means we have not', sep),
    m.TexText('understood. The idea is to be able to ', 'paint a landscape', ' in', sep),
    m.TexText('which the proof is obvious.', sep))
  lines[2]:set_color_by_tex('difficulty of a proof:', m.RED)
  lines[3]:set_color_by_tex('paint a landscape', m.GREEN)
  lines:arrange(m.DOWN, 0.18, { aligned_edge = m.LEFT })
  lines:set_width(m.FRAME_WIDTH - 2)
  lines:to_edge(m.UP)
  local author = m.TexText('-Pierre Deligne')
  author:set_color(m.YELLOW)
  author:next_to(lines, m.DOWN, 0.5)
  scene:play(m.FadeIn(lines))
  scene:wait(4)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait()
end
