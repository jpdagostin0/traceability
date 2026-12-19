-- UsualFunctionTypes: it cannot be written with the usual functions.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Not the usual functions', 309)
  local t2c = { tex_to_color_map = { x = m.YELLOW } }
  local functions = m.VGroup(
    m.Tex('a_n x^n + \\cdots a_1 x + a_0', t2c),
    m.Tex('\\sin(x), \\cos(x), \\arctan(x)', t2c),
    m.Tex('b^x, \\log(x), \\cosh(x)', t2c),
    m.Tex('\\vdots')
  )
  functions:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  functions:set_height(2.5)
  functions:to_edge(m.RIGHT, 0.6)
  local box = m.SurroundingRectangle(functions, { buff = m.MED_LARGE_BUFF, color = m.RED, stroke_width = 2 })
  local words = m.VGroup(m.Text('Cannot be expressed', { color = m.RED }), m.Text('in terms of these:', { color = m.RED }))
  words:arrange(m.DOWN, 0.15)
  words:next_to(box, m.UP)
  scene:play(
    m.FadeIn(words, { lag_ratio = 0.1 }),
    m.FadeIn(box),
    m.LaggedStartMap(m.FadeIn, functions, { shift = m.DOWN, lag_ratio = 0.5, run_time = 3 })
  )
  scene:wait()
  -- A few more seconds for the captions' quick line about a new trick.
  scene:section('A new trick', { source = 315 })
  scene:wait(8.5)
end
