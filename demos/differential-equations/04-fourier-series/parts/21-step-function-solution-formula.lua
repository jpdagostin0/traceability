-- StepFunctionSolutionFormla (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The solution for the step: each cosine with its own exponential decay.
local m = require 'manim'

return function(scene)
  scene:section('The exact solution', { source = 578 })
  local formula = m.Tex('T(x, t) = {4 \\over \\pi} \\Big( {\\cos(1\\pi x) \\over 1} e^{-\\alpha 1^2 t} '
    .. '- {\\cos(3\\pi x) \\over 3} e^{-\\alpha 3^2 t} + {\\cos(5\\pi x) \\over 5} e^{-\\alpha 5^2 t} - \\cdots \\Big)',
    { display = true })
  formula:set_width(m.FRAME_WIDTH - 1)
  formula:to_edge(m.UP)
  local back = m.BackgroundRectangle(formula, { fill_opacity = 1, buff = 0.15 })
  scene:play(m.FadeInFromDown(m.VGroup(back, formula)))
  scene:wait()
end
