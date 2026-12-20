-- CrossProductSymbols: v x w = p, and p is a vector.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A vector', { source = 64 })
  scene:clear()
  local v_tex, w_tex, p_tex = C.vect_tex('v', 'w', 'p')
  local equation = m.VGroup(
    m.Tex(v_tex, { color = C.V_COLOR }), m.Tex('\\times'), m.Tex(w_tex, { color = C.W_COLOR }),
    m.Tex('='), m.Tex(p_tex, { color = C.P_COLOR })
  )
  equation:arrange(m.RIGHT, 0.2)
  equation:scale(1.5)
  local brace = m.Brace(equation[5])
  brace:stretch_to_fit_width(0.7)
  local vector_text = brace:get_text('Vector')
  vector_text:set_color(m.RED)
  scene:add(equation)
  scene:play(m.Write(brace), m.Write(vector_text))
  scene:wait()
end
