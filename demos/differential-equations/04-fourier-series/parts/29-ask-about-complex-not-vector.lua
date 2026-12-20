-- AskAboutComplexNotVector (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Why the complex number 2 + i instead of the vector (2, 1)?
local m = require 'manim'

return function(scene)
  scene:section('Why complex numbers, not vectors?', { source = 769 })
  scene:clear()
  local v_ex = m.IntegerMatrix({ { 2 }, { 1 } })
  local c_ex = m.Tex('2', '+1i')
  local group = m.VGroup(v_ex, c_ex)
  group:scale(1.5)
  group:arrange(m.DOWN, 0.9)
  group:to_corner(m.UL, 0.2)
  local q1 = m.TexText('Why not this?'):set_color(m.BLUE):scale(1.5)
  local q2 = m.TexText('Instead of this?'):set_color(m.YELLOW):scale(1.5)
  local questions = { q1, q2 }
  local exs = { v_ex, c_ex }
  for i = 1, 2 do
    exs[i]:add_background_rectangle()
    questions[i]:add_background_rectangle()
    questions[i]:next_to(exs[i], m.RIGHT)
  end
  local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -2, 2, 1 }, x_length = 16, y_length = 8 })
  local vect = m.Vector(m.vec(4, 2, 0))
  scene:play(m.Create(plane, { lag_ratio = 0.1 }), m.FadeIn(vect))
  for i = 1, 2 do scene:play(m.FadeIn(questions[i], { shift = m.RIGHT }), m.FadeIn(exs[i])) end
  scene:wait()
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(c_ex[2])))
  scene:wait()
end
