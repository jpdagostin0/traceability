-- TakePartialX: the partial derivative in x, treating y as a constant:
-- 2xy + 0, which is -2 at (-1, 1).
--
-- Follows TakePartialDerivatives (_2017/gradient.py of
-- github.com/3b1b/videos: boxes and arrows on the frozen variable, "Treat as
-- a constant", terms moving down into the derivative) with the video's
-- function, which that scene does not use; the steps follow the captions.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  local func_tex = G.formula_mob

  -- Label y as constant
  scene:section('Treat y as a constant', { source = 51 })
  local ys = m.VGroup(func_tex[9], func_tex[12])
  local rects = m.VGroup(G.box(func_tex[9], 0.42, 0.6, G.Y_COLOR), G.box(func_tex[12], 0.42, 0.6, G.Y_COLOR))
  local arrows = m.VGroup(G.arrow_to(func_tex[9], G.Y_COLOR), G.arrow_to(func_tex[12], G.Y_COLOR))
  local treat_as_constant = G.constant_label(arrows, G.Y_COLOR)
  scene:play(m.LaggedStartMap(m.Create, rects))
  scene:play(m.LaggedStartMap(m.GrowArrow, arrows, { lag_ratio = 0.8 }), m.Write(treat_as_constant))
  scene:play(m.Indicate(ys, { color = G.Y_COLOR }))

  -- x^2 is the variable; y and sin(y) are constants.
  scene:section('Differentiate with respect to x', { source = 61 })
  local x_sq = m.VGroup(func_tex[7], func_tex[8])
  local sin_y = m.VGroup(func_tex[11], func_tex[12], func_tex[13])
  scene:play(m.Indicate(x_sq, { color = G.X_COLOR, run_time = 1.5 }))
  scene:wait(1.5)
  scene:play(m.Indicate(func_tex[9], { color = G.Y_COLOR, run_time = 1.5 }))
  scene:play(m.Indicate(sin_y, { color = G.Y_COLOR, run_time = 1.5 }))

  local line1 = G.hud('=', '2', 'x', 'y', '+', '0', { font_size = 40 })
  line1[3]:set_color(G.X_COLOR)
  line1[4]:set_color(G.Y_COLOR)
  line1:next_to(G.question, m.RIGHT, 0.2)
  scene:play(m.Write(line1[1]), m.TransformFromCopy(x_sq, m.VGroup(line1[2], line1[3]), { run_time = 1.5 }))
  scene:wait()
  scene:play(m.TransformFromCopy(func_tex[9], line1[4]))
  scene:wait()
  scene:play(m.Write(line1[5]), m.TransformFromCopy(sin_y, line1[6], { run_time = 1.5 }))

  -- Plug in x = -1 and y = 1.
  scene:section('Evaluate at (-1, 1)', { source = 80 })
  local line2 = G.hud('=', '2', '(-1)', '(1)', { font_size = 40 })
  line2[3]:set_color(G.X_COLOR)
  line2[4]:set_color(G.Y_COLOR)
  line2:next_to(line1, m.DOWN, 0.35, m.LEFT)
  local line3 = G.hud('=', '-2', { font_size = 40 })
  line3:next_to(line2, m.DOWN, 0.35, m.LEFT)
  scene:play(m.Indicate(G.question[2], { run_time = 1.5 }))
  scene:wait(3)
  scene:play(m.Write(line2[1]), m.Write(line2[2]),
    m.TransformFromCopy(line1[3], line2[3]), m.TransformFromCopy(line1[4], line2[4]), { run_time = 2 })
  scene:wait(4)
  scene:play(m.Write(line3))
  scene:play(m.Indicate(line3[2]))

  G.px_work = m.VGroup(rects, arrows, treat_as_constant, line1, line2)
  G.px_result = line3
end
