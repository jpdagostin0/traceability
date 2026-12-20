-- MaxwellsEquations: Maxwell, best known for the equations of electromagnetism.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The video shows Maxwell's portrait beside them: a titled card here.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'James Clerk Maxwell', 1294)
  local kw = { font_size = 48 }
  local colors = { ['\\mathbf{E}'] = '#FC6255', ['\\mathbf{B}'] = '#5CD0B3' }
  local equations = m.VGroup(
    C.ctex('\\nabla \\cdot \\mathbf{E}=4 \\pi \\rho', kw, colors),
    C.ctex('\\nabla \\cdot \\mathbf{B}=0', kw, colors),
    C.ctex('\\nabla \\times \\mathbf{E}=-\\frac{1}{c} \\frac{\\partial \\mathbf{B}}{\\partial t}', kw, colors),
    C.ctex('\\nabla \\times \\mathbf{B}=\\frac{1}{c}\\left(4 \\pi \\mathbf{J}+\\frac{\\partial \\mathbf{E}}{\\partial t}\\right)', kw, colors)
  )
  equations:arrange(m.DOWN, 0.5, { aligned_edge = m.LEFT })
  for i = 2, 4 do equations[i]:align_to(equations[1], m.LEFT) end
  equations:set_height(6.5)
  equations:to_edge(m.LEFT)
  local portrait = m.ImageMobject('James Clerk Maxwell', { height = 4.5, caption = '1831 - 1879' })
  portrait:to_edge(m.RIGHT, 1.0)
  scene:play(m.FadeIn(portrait))
  scene:play(m.LaggedStartMap(m.FadeIn, equations, { shift = 0.5 * m.DOWN, lag_ratio = 0.5 }))
  scene:wait()
end
