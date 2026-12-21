-- TakePartialY: the partial derivative in y, treating x as a constant:
-- x^2 + cos(y), which is 1 + cos(1) at (-1, 1).
--
-- Written as the video's board, in yellow right of the graph ("a different
-- colour"): x^2 is a constant, so the derivative of x^2 y is x^2, and
-- sin(y) gives cos(y). Terms move down as in TakePartialDerivatives
-- (_2017/gradient.py of github.com/3b1b/videos).
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  local func_tex = G.formula_mob
  local C = G.Y_WORK
  local size = G.WORK_SIZE

  scene:section('Computing the partial derivative in y', { source = 265 })
  local question = G.hud('{\\partial f \\over \\partial y}', { font_size = size, color = C })
  question:move_to({ 1.9, 1.6, 0 })
  scene:play(m.Write(question, { run_time = 1.5 }))
  scene:wait(4)
  scene:play(m.Indicate(G.x_curve, { color = m.YELLOW, run_time = 1.5 }))

  -- x^2 looks like a constant now; y is the variable.
  scene:section('Treat x as a constant', { source = 278 })
  local x_sq = m.VGroup(func_tex[7], func_tex[8])
  local y_line = G.underline(func_tex[9], C, 0.3)
  scene:play(m.Indicate(x_sq, { color = C, run_time = 1.5 }))
  scene:play(m.Create(y_line))
  scene:wait(2)
  scene:play(m.Indicate(func_tex[9], { color = C, run_time = 1.5 }))

  -- Constant times variable: the constant. sin(y): cos(y).
  scene:section('Differentiate with respect to y', { source = 289 })
  local line1 = G.hud('=', 'x', '^{2}', '+', '\\cos(', 'y', ')', { font_size = size, color = C })
  line1:next_to(question, m.RIGHT, 0.15)
  scene:wait(2)
  scene:play(m.Write(line1[1]), m.TransformFromCopy(x_sq, m.VGroup(line1[2], line1[3]), { run_time = 1.5 }))
  scene:wait(3)
  local sin_y = m.VGroup(func_tex[11], func_tex[12], func_tex[13])
  scene:play(m.Indicate(sin_y, { color = C, run_time = 1.5 }))
  scene:play(m.Write(line1[4]), m.TransformFromCopy(sin_y, m.VGroup(line1[5], line1[6], line1[7]), { run_time = 1.5 }))

  -- Plug in (-1, 1).
  scene:section('Evaluate at (-1, 1)', { source = 304 })
  local line2 = G.hud('(-1)', '^{2}', '+', '\\cos(', '1', ')', { font_size = size, color = C })
  line2:next_to(line1, m.DOWN, 0.45)
  line2:align_to(question, m.LEFT)
  scene:play(m.TransformFromCopy(m.VGroup(line1[2], line1[3]), m.VGroup(line2[1], line2[2])), { run_time = 1.5 })
  scene:wait(2)
  scene:play(m.Write(line2[3]), m.TransformFromCopy(m.VGroup(line1[5], line1[6], line1[7]),
    m.VGroup(line2[4], line2[5], line2[6])), { run_time = 1.5 })
  scene:wait(3)

  scene:section('One plus something positive', { source = 314 })
  local line3 = G.hud('1', '+', '\\cdots', { font_size = size, color = C })
  line3:next_to(line2, m.DOWN, 0.4)
  line3:align_to(line2, m.LEFT):shift(m.RIGHT * 0.3)
  scene:play(m.Write(m.VGroup(line3[1], line3[2])), { run_time = 1.5 })
  scene:wait(3)
  local positive = m.Tex('> 0', { font_size = 26, color = C })
  positive:next_to(line3[3], m.DOWN, 0.15)
  positive:fix_in_frame()
  scene:play(m.Write(line3[3]), m.Write(positive), { run_time = 1.5 })
  scene:wait(2)
  scene:play(m.Indicate(line3, { run_time = 1 }))

  G.py_question, G.py_result = question, line3
end
