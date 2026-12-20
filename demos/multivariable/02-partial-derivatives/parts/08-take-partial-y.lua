-- TakePartialY: the partial derivative in y, treating x as a constant:
-- x^2 + cos(y), which is 1 + cos(1) at (-1, 1).
--
-- Follows TakePartialDerivatives (_2017/gradient.py of
-- github.com/3b1b/videos), as part 04, with the video's function and the
-- steps of its captions.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  local func_tex = G.formula_mob

  scene:section('Computing the partial derivative in y', { source = 265 })
  local question = G.hud('{\\partial f \\over \\partial y}', '(-1, 1)', { display = true, font_size = 40 })
  question[1]:set_color(G.Y_COLOR)
  question:move_to({ -3.3, 1.6, 0 })
  scene:move_camera(G.camera_right(1.6, { theta = -30 * G.DEG, run_time = 2, added_anims = { m.Write(question[1]), m.FadeOut(G.x_plane_label) } }))
  scene:wait(4)
  scene:play(m.Write(question[2]))

  -- Label x as constant
  scene:section('Treat x as a constant', { source = 278 })
  local x_sq = m.VGroup(func_tex[7], func_tex[8])
  local rect = G.box(x_sq, 0.75, 0.65, G.X_COLOR)
  local arrow = G.arrow_to(x_sq, G.X_COLOR)
  local treat_as_constant = G.constant_label(arrow, G.X_COLOR)
  scene:play(m.ShowCreation(rect))
  scene:play(m.GrowArrow(arrow), m.Write(treat_as_constant))
  scene:wait(2)
  scene:play(m.Indicate(func_tex[9], { color = G.Y_COLOR, run_time = 1.5 }))

  -- Constant times variable: the constant. sin(y): cos(y).
  scene:section('Differentiate with respect to y', { source = 289 })
  local line1 = G.hud('=', 'x', '^{2}', '+', '\\cos(', 'y', ')', { font_size = 40 })
  line1[2]:set_color(G.X_COLOR)
  line1[6]:set_color(G.Y_COLOR)
  line1:next_to(question, m.RIGHT, 0.2)
  scene:wait(2)
  scene:play(m.Write(line1[1]), m.TransformFromCopy(x_sq, m.VGroup(line1[2], line1[3]), { run_time = 1.5 }))
  scene:wait(3)
  local sin_y = m.VGroup(func_tex[11], func_tex[12], func_tex[13])
  scene:play(m.Indicate(sin_y, { color = G.Y_COLOR, run_time = 1.5 }))
  scene:play(m.Write(line1[4]), m.TransformFromCopy(sin_y, m.VGroup(line1[5], line1[6], line1[7]), { run_time = 1.5 }))

  -- Plug in (-1, 1).
  scene:section('Evaluate at (-1, 1)', { source = 304 })
  local line2 = G.hud('=', '(-1)', '^{2}', '+', '\\cos(', '1', ')', { font_size = 40 })
  line2[2]:set_color(G.X_COLOR)
  line2[6]:set_color(G.Y_COLOR)
  line2:next_to(line1, m.DOWN, 0.35, m.LEFT)
  scene:play(m.Write(line2[1]), m.TransformFromCopy(m.VGroup(line1[2], line1[3]), m.VGroup(line2[2], line2[3])),
    { run_time = 1.5 })
  scene:wait(2)
  scene:play(m.Write(line2[4]), m.TransformFromCopy(m.VGroup(line1[5], line1[6], line1[7]),
    m.VGroup(line2[5], line2[6], line2[7])), { run_time = 1.5 })
  scene:wait(3)

  scene:section('One plus something positive', { source = 314 })
  local line3 = G.hud('=', '1', '+', '\\cos(1)', '\\approx 1.54', { font_size = 40 })
  line3:next_to(line2, m.DOWN, 0.35, m.LEFT)
  scene:play(m.Write(m.VGroup(line3[1], line3[2], line3[3], line3[4])), { run_time = 1.5 })
  scene:wait(3)
  local positive = m.TexText('a bit positive', { font_size = 28, color = m.YELLOW })
  positive:next_to(line3, m.DOWN, 0.25)
  positive:fix_in_frame()
  scene:play(m.Write(positive), m.Indicate(line3[4], { run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.Write(line3[5]))

  G.py_work = m.VGroup(rect, arrow, treat_as_constant, line1, line2, positive)
  G.py_question, G.py_result = question, line3
end
