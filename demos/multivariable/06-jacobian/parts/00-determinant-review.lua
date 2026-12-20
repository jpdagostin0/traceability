-- Blackboard: the determinant of [[3, 1], [0, 2]] computed as 3*2 - 1*0 = 6.
-- No manim source (the video's handwriting): rebuilt from the captions.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene)
  scene:section('The Jacobian determinant', { source = 0 })
  scene:clear()
  local title = m.TexText('Jacobian determinant', { font_size = 75 })
  title:to_edge(m.UP)
  B.write(scene, 1.5, title)

  scene:section('Determinant review', { source = 19 })
  local det = B.tex('\\det')
  local lp, rp = B.tex('\\Bigg('), B.tex('\\Bigg)')
  local mat = B.matrix({ { '3', '1' }, { '0', '2' } }, { h_buff = 1.4, v_buff = 1.1 })
  local e = mat:get_mob_matrix()
  local brackets = mat:get_brackets()
  local group = m.VGroup(det, lp, mat, rp)
  group:arrange(m.RIGHT, 0.15)
  group:move_to({ -2.5, 0.6, 0 })
  B.write(scene, 1, det, lp)
  scene:wait(3)
  -- "3 0 1 2": down the columns.
  B.write(scene, 2, brackets[1], e[1][1], e[2][1], e[1][2], e[2][2], brackets[2], rp)

  scene:section('Multiply the diagonals', { source = 31 })
  local down = m.Line(e[1][1]:get_center(), e[2][2]:get_center(), { color = m.GREEN_C, stroke_width = 4 })
  scene:play(m.ShowCreation(down))
  local terms = m.VGroup(
    B.tex('='), B.tex('3', m.GREEN_C), B.tex('\\cdot'), B.tex('2', m.GREEN_C),
    B.tex('-'), B.tex('1', m.RED_C), B.tex('\\cdot'), B.tex('0', m.RED_C))
  terms:arrange(m.RIGHT, 0.15)
  terms:next_to(group, m.RIGHT, 0.4)
  scene:wait(1.5)
  B.write(scene, 1.5, terms[1], terms[2], terms[3], terms[4])
  scene:section('Subtract the other diagonal', { source = 38 })
  local up = m.Line(e[2][1]:get_center(), e[1][2]:get_center(), { color = m.RED_C, stroke_width = 4 })
  scene:play(m.ShowCreation(up))
  B.write(scene, 1.5, terms[5], terms[6], terms[7], terms[8])
  local six = B.tex('= 6')
  six:next_to(terms, m.DOWN, 0.6)
  six:align_to(terms, m.LEFT)
  B.write(scene, 1, six)
  B.ctx.determinant = m.VGroup(title, group, terms, six, down, up)
end
