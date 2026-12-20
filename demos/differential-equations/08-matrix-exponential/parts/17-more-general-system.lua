-- MoreGeneralSystem: the same kind of system with three variables and any
-- coefficients.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Any coefficients', { source = 797 })
  scene:clear()
  local function row(v, a, b, c)
    local tex = m.Tex('{d' .. v .. ' \\over dt}', '=', a .. '\\cdot', 'x(t)', '+', b .. '\\cdot', 'y(t)', '+',
      c .. '\\cdot', 'z(t)', { display = true })
    tex[4]:set_color(m.RED)
    tex[7]:set_color(m.GREEN)
    tex[10]:set_color(m.BLUE)
    return tex
  end
  local equations = m.VGroup(row('x', 'a', 'b', 'c'), row('y', 'd', 'e', 'f'), row('z', 'g', 'h', 'i'))
  equations:arrange(m.DOWN, m.LARGE_BUFF)
  scene:play(m.LaggedStartMap(m.FadeIn, equations, { shift = m.UP, lag_ratio = 0.5, run_time = 3 }))
  scene:wait()
end
