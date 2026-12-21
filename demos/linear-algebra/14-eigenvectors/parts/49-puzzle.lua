-- The puzzle left on screen at the end of the video (not in the source file:
-- a text slide added in editing, rebuilt here with its wording and layout).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local function paragraph(lines)
  local g = m.VGroup()
  for _, l in ipairs(lines) do g:add(m.TexText(l)) end
  g:arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT })
  return g
end

--- The slide: paragraphs left-aligned in a centred column, formulas in yellow.
local function puzzle()
  local Y = m.YELLOW
  local p1 = paragraph({ 'Take the following matrix:' })
  local a = m.Tex('A = \\begin{bmatrix} 0 & 1 \\\\ 1 & 1 \\end{bmatrix}', { color = Y })
  local p2 = paragraph({
    'Start computing its first few powers by hand: $A^2$, $A^3$, etc.',
    'What pattern do you see? Can you explain why this',
    'pattern shows up? This might make you curious to know if',
    'there’s an efficient way to compute arbitrary powers of this',
    'matrix, $A^n$ for any number $n$.',
  })
  local p3 = paragraph({ 'Given that two eigenvectors of this matrix are' })
  local vs = m.Tex('\\vec{\\textbf{v}}_1 = \\begin{bmatrix} 2 \\\\ 1+\\sqrt{5} \\end{bmatrix}'
    .. '\\qquad \\vec{\\textbf{v}}_2 = \\begin{bmatrix} 2 \\\\ 1-\\sqrt{5} \\end{bmatrix},', { color = Y })
  local p4 = paragraph({
    'see if you can figure out a way to compute $A^n$ by first',
    'changing to an eigenbasis, compute the new representation',
    'of $A^n$ in that basis, then converting back to our standard',
    'basis. What does this formula tell you?',
  })
  local column = m.VGroup(p1, a, p2, p3, vs, p4)
  column:arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT })
  column:set_width(8)
  column:move_to(m.ORIGIN)
  a:set_x(0)
  vs:set_x(0)
  return column
end

return function(scene)
  scene:section('A puzzle', { source = 989 })
  scene:clear()
  local slide = puzzle()
  scene:play(m.FadeIn(slide))
  -- The first caption here is long: this stretch runs longer than the video's.
  scene:wait(5.6)
  scene:section('The prompt', { source = 994.5 })
  -- The video keeps the slide up to its end.
  scene:wait(4)
end
