-- TakePartialX: the partial derivative in x, treating y as a constant:
-- 2xy + 0, which is -2 at (-1, 1).
--
-- Written as the video's board: green work under the formula, x^2
-- underlined as the variable part, 2xy evaluated at x = -1, y = 1; terms
-- move down into the derivative as in TakePartialDerivatives
-- (_2017/gradient.py of github.com/3b1b/videos).
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  local func_tex = G.formula_mob

  -- y and sin(y) look like constants.
  scene:section('Treat y as a constant', { source = 51 })
  local ys = m.VGroup(func_tex[9], func_tex[12])
  scene:wait(2)
  scene:play(m.Indicate(ys, { color = G.Y_WORK, run_time = 1.5 }))
  scene:wait(1)
  scene:play(m.Indicate(m.VGroup(func_tex[11], func_tex[12], func_tex[13]), { color = G.Y_WORK, run_time = 1.5 }))

  -- x^2 is the variable: the video underlines it, then writes 2xy.
  scene:section('Differentiate with respect to x', { source = 61 })
  local x_sq = m.VGroup(func_tex[7], func_tex[8])
  local underline = G.underline(x_sq, G.X_WORK, 0.45)
  scene:wait(3)
  scene:play(m.Create(underline), m.Indicate(x_sq, { color = G.X_WORK, run_time = 1.5 }))
  scene:wait(1.5)

  local line1 = G.hud('=', '2', 'x', 'y', '\\Big|_{x=-1,\\ y=1}', { font_size = G.WORK_SIZE, color = G.X_WORK })
  line1:next_to(G.question, m.RIGHT, 0.15)
  scene:play(m.Write(line1[1]), m.TransformFromCopy(x_sq, m.VGroup(line1[2], line1[3]), { run_time = 1.5 }))
  scene:wait()
  scene:play(m.TransformFromCopy(func_tex[9], line1[4]))
  scene:wait(2)

  -- Plug in x = -1 and y = 1.
  scene:section('Evaluate at (-1, 1)', { source = 80 })
  scene:play(m.Write(line1[5]), m.Indicate(G.question[2], { run_time = 1.5 }))
  local line2 = G.hud('=', '2', '(-1)', '(1)', { font_size = G.WORK_SIZE, color = G.X_WORK })
  line2:next_to(line1, m.DOWN, 0.45, m.LEFT)
  local line3 = G.hud('=', '-2', { font_size = G.WORK_SIZE, color = G.X_WORK })
  line3:next_to(line2, m.DOWN, 0.3, m.LEFT)
  scene:wait(3)
  scene:play(m.Write(line2[1]), m.Write(line2[2]),
    m.TransformFromCopy(line1[3], line2[3]), m.TransformFromCopy(line1[4], line2[4]), { run_time = 2 })
  scene:wait(4)
  scene:play(m.Write(line3))
  scene:play(m.Indicate(line3[2]))

  G.px_underline = underline
  G.px_result = line3
end
