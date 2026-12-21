-- InvertArrow (_2025/laplace/derivatives.py) inside the video's edited
-- sequence: the forced oscillator's solution read back with the inverse
-- transform, the question of what happens when X(s) does not split into
-- simple fractions, a function like t^2 that is no finite sum of
-- exponentials, and the inverse transform's formula.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful" (_2025/laplace of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The inverse transform', 1292)
  -- The solution in the s domain, and the arrow back.
  local xs = C.dtex('X(@s) = {F_0 @s \\over (@s^2 + @w^2)(m@s^2 + \\mu @s + k)}', { font_size = 48 })
  xs:move_to(m.DOWN * 1.5)
  local arrow = m.Vector(m.RIGHT * 1.5, { stroke_width = 4 }):next_to(xs, m.UP, 0.5)
  local label = m.Tex('\\mathcal{L}', { font_size = 48 }):next_to(arrow, m.UP, 0.1)
  local inv_label = m.Tex('\\mathcal{L}^{-1}'):next_to(arrow, m.LEFT, m.MED_SMALL_BUFF)
  local solution = m.Text('Solution', { font_size = 48 })
  scene:add(xs)
  scene:play(m.GrowArrow(arrow), m.FadeIn(label, { shift = m.RIGHT * 0.5 }))
  scene:play(m.Rotate(arrow, math.pi / 2), m.ReplacementTransform(label, inv_label))
  solution:next_to(arrow, m.UP, 0.2)
  scene:play(m.FadeIn(solution, { shift = m.UP * 0.5 }))
  scene:wait(2)

  -- What if it does not split into simple fractions?
  local split = C.tex('X(@s) = {c_1 \\over @s - s_1} + {c_2 \\over @s - s_2} + {c_3 \\over @s - s_3} + {c_4 \\over @s - s_4}',
    { font_size = 36 })
  local back = C.tex('x(@t) = c_1 e^{s_1 @t} + c_2 e^{s_2 @t} + c_3 e^{s_3 @t} + c_4 e^{s_4 @t}', { font_size = 36 })
  local right = m.VGroup(split, m.Vector(m.DOWN * 0.8), back):arrange(m.DOWN, 0.3)
  right:to_edge(m.RIGHT, 0.5)
  local question = m.Text('What if this\nisn\'t possible?', { font_size = 56 }):to_edge(m.LEFT, 0.7)
  scene:play(m.FadeOut(m.VGroup(xs, arrow, inv_label, solution)), m.FadeIn(right, { lag_ratio = 0.2 }))
  scene:play(m.Write(question))
  scene:wait(8)

  -- A function that is no finite sum of exponentials.
  local axes = m.Axes({ x_range = { 0, 3, 1 }, y_range = { 0, 9, 3 }, x_length = 4.5, y_length = 4,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:to_corner(m.DL, 0.6)
  local graph = axes:plot(function(t) return t * t end, { x_range = { 0, 3 } }):set_stroke(m.BLUE, 3)
  local neq = C.tex('f(@t) = @t^2 \\ne \\sum_{n=1}^N c_n e^{s_n @t}', { font_size = 48 }):to_edge(m.UP, 0.5)
  scene:play(m.FadeOut(m.VGroup(right, question)), m.FadeIn(neq), m.FadeIn(axes), m.Create(graph))
  scene:wait(5)

  -- The transform and its inverse.
  local pair = m.VGroup(C.tex('f(@t)', { font_size = 48 }), m.Vector(m.RIGHT * 1.5, { stroke_width = 4 }),
    C.tex('F(@s)', { font_size = 48 })):arrange(m.RIGHT, 0.25)
  local pair_label = m.Tex('\\mathcal{L}', { font_size = 40 }):next_to(pair[2], m.UP, 0.1)
  pair:add(pair_label)
  pair:move_to(m.vec(2.5, 2.2, 0))
  local inverse = C.tex('f(@t) = {1 \\over 2\\pi i} \\int_{a - i\\infty}^{a + i\\infty} F(@s) e^{@s@t} d@s', { font_size = 44 })
  inverse:next_to(pair, m.DOWN, 0.8)
  local name = m.Text('Inverse Laplace Transform', { font_size = 36 }):next_to(inverse, m.DOWN, 0.3)
  scene:play(m.FadeOut(neq), m.FadeIn(pair))
  scene:play(m.Write(inverse), m.FadeIn(name))
  scene:wait(4)
end
