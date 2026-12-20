-- ListAxioms: the eight axioms for vector addition and scaling.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local U, V, W = C.vec_tex('u'), C.vec_tex('v'), C.vec_tex('w')
local COLORS = { [V] = m.YELLOW, [W] = m.MAROON_B, [U] = m.PINK, a = m.BLUE, b = m.GREEN }

return function(scene)
  scene:section('Rules for addition and scaling', { source = 749 })
  scene:clear()
  local title = m.TexText('Rules for vectors addition and scaling')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  scene:add(title, h_line)

  local sets = {
    { '1. \\,', U, '+', '(', V, '+', W, ')=(', U, '+', V, ')+', W },
    { '2. \\,', V, '+', W, '=', W, '+', V },
    { '3. \\,', '\\text{There is a vector }', '\\textbf{0}', '\\text{ such that }', '\\textbf{0}+', V, '=', V,
      '\\text{ for all }', V },
    { '4. \\,', '\\text{For every vector }', V, '\\text{ there is a vector }', '-', V, '\\text{ so that }', V, '+',
      '(-', V, ')=\\textbf{0}' },
    { '5. \\,', 'a', '(', 'b', V, ')=(', 'a', 'b', ')', V },
    { '6. \\,', '1', V, '=', V },
    { '7. \\,', 'a', '(', V, '+', W, ')', '=', 'a', V, '+', 'a', W },
    { '8. \\,', '(', 'a', '+', 'b', ')', V, '=', 'a', V, '+', 'b', V },
  }
  local axioms = m.VGroup()
  for _, parts in ipairs(sets) do
    local tex = m.Tex(unpack(parts))
    for i, p in ipairs(parts) do if COLORS[p] then tex[i]:set_color(COLORS[p]) end end
    axioms:add(tex)
  end
  axioms:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  axioms:set_width(m.FRAME_WIDTH - 1)
  axioms:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF)

  scene:play(m.FadeIn(axioms, { lag_ratio = 0.5, run_time = 5 }))
  scene:wait()
  scene:section('Axioms', { source = 756 })
  local axioms_word = m.TexText('“Axioms”', { color = m.YELLOW })
  axioms_word:scale(2)
  axioms_word:shift(m.RIGHT * m.FRAME_X_RADIUS / 2 + m.DOWN * m.FRAME_Y_RADIUS / 2)
  axioms_word:add_background_rectangle()
  scene:play(m.Write(axioms_word, { run_time = 3 }))
  scene:wait()
end
