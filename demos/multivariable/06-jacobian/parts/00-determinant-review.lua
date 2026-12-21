-- The screen at the start: ExampleDeterminantAnimation's plane with the unit
-- square in the left half (still until the matrix plays), and on the board
-- the title and the determinant of [[3, 1], [0, 2]] computed as
-- 3*2 - 1*0 = 6. The board has no manim source (the video's handwriting):
-- rebuilt from the video.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'
local lts = require 'parts.lts'

return function(scene)
  scene:section('The Jacobian determinant', { source = 0 })
  B.ctx.lts = lts.setup(scene, { show_coordinates = true, unit_square = true })
  lts.save(B.ctx.lts)

  local w1 = m.TexText('Jacobian', { color = B.WHITE })
  local w2 = m.TexText('Determinant', { color = B.WHITE })
  w1:set_width(1.8)
  w2:set_width(2.6)
  B.at(w1, 0.2, 3.6)
  B.at(w2, 2.5, 3.6)
  w2:align_to(w1, m.DOWN)
  local u1 = m.Underline(w1, { color = B.GREEN, stroke_width = 2 })
  local u2 = m.Underline(w2, { color = B.GREEN, stroke_width = 2 })
  B.hud(u1)
  B.hud(u2)
  scene:wait(1)
  B.write(scene, 2, w1, w2)
  B.draw(scene, 0.6, u1, u2)

  scene:section('Determinant review', { source = 19 })
  local det = B.tex('\\det', B.GREEN)
  local lp, rp = B.tex('\\Bigg(', B.GREEN), B.tex('\\Bigg)', B.GREEN)
  local G = B.GREEN
  local mat = B.matrix({ { '3', '1' }, { '0', '2' } }, { { G, G }, { G, G } }, G, { h_buff = 0.95, v_buff = 0.75 })
  for _, entry in ipairs(mat:get_entries().submobjects) do entry:scale(0.8) end
  local e = mat:get_mob_matrix()
  local brackets = mat:get_brackets()
  local group = m.VGroup(det, lp, mat, rp)
  group:arrange(m.RIGHT, 0.1)
  group:set_width(3.3)
  B.at(group, 0.22, 1.45)
  B.till(scene, 22)
  B.write(scene, 1, det, lp)
  -- "3 0 1 2": down the columns.
  B.till(scene, 25)
  B.write(scene, 2.5, brackets[1], e[1][1], e[2][1], e[1][2], e[2][2], brackets[2], rp)

  scene:section('Multiply the diagonals', { source = 31 })
  local down = B.loop(e[1][1]:get_center(), e[2][2]:get_center())
  B.draw(scene, 1, down)
  local terms = m.Tex('=', '3 \\cdot 2', '-', '1 \\cdot 0', { color = B.WHITE, font_size = 72 })
  terms:set_width(2.9)
  B.at(terms, 3.92, 1.42)
  B.till(scene, 33)
  B.write(scene, 2, terms[1], terms[2])
  scene:section('Subtract the other diagonal', { source = 38 })
  local up = B.loop(e[2][1]:get_center(), e[1][2]:get_center())
  B.draw(scene, 1, up)
  B.write(scene, 2, terms[3], terms[4])
  local six = B.tex('= 6', B.WHITE)
  six:set_height(0.42)
  B.at(six, 4.09, 0.42)
  B.till(scene, 44)
  B.write(scene, 1.5, six)
  B.ctx.terms, B.ctx.six = terms, six
end
