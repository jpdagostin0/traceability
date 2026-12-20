-- The summary (no Scene class in chapter8p2.py; built from the
-- narration with the source's pieces): a linear transformation from 3D to
-- the number line defined by v and w, and two ways to its dual vector:
-- computation (the i-hat, j-hat, k-hat trick) and geometry (part 27).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('To sum up', { source = 712 })
  scene:clear()
  local xyz = '\\begin{bmatrix}x\\\\y\\\\z\\end{bmatrix}'
  local v = C.ctex('v', C.V_COLOR)
  local w = C.ctex('w', C.W_COLOR)
  local det = '\\det\\begin{bmatrix}x & ' .. v .. '_1 & ' .. w .. '_1\\\\ y & ' .. v .. '_2 & ' .. w
    .. '_2\\\\ z & ' .. v .. '_3 & ' .. w .. '_3\\end{bmatrix}'
  local func = m.Tex('f\\left(' .. xyz .. '\\right) = ' .. det)
  func:scale(0.8):to_edge(m.UP, 0.4)
  local title = m.TexText('Linear transformation: 3D $\\to$ number line')
  title:scale(0.8):set_color(m.GREEN):next_to(func, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.Write(func, { run_time = 2 }))
  scene:play(m.FadeIn(title))
  scene:wait(4)

  scene:section('Its dual vector', { source = 723 })
  local dual = m.Tex(C.ctex(C.vect_tex('p'), C.P_COLOR) .. '\\cdot' .. xyz .. ' = f\\left(' .. xyz .. '\\right)')
  dual:scale(0.8):next_to(title, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.Write(dual))
  local v_line = m.Line(m.UP * 0.5, m.DOWN * 3.8)
  v_line:next_to(dual, m.DOWN, m.MED_SMALL_BUFF)
  local left = m.TexText('Computation')
  local right = m.TexText('Geometry')
  left:next_to(v_line, m.LEFT, 1.5):align_to(v_line, m.UP)
  right:next_to(v_line, m.RIGHT, 1.5):align_to(v_line, m.UP)
  scene:play(m.Create(v_line), m.FadeIn(left), m.FadeIn(right))
  scene:wait(3)

  scene:section('Computationally', { source = 734 })
  local det_text = C.get_det()
  det_text:scale(0.7):next_to(left, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.Write(det_text, { run_time = 2 }))
  scene:wait(4)

  C.ctx.sum = { v_line = v_line, right = right, det_text = det_text }
end
