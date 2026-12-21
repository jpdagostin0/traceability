-- DerivativesOfLinearFunction (_2019/diffyq/part3/wordy_scenes.py):
-- T(x, t) = c x: d/dx gives c, d/dx again gives 0, and d/dt gives 0, so
-- the straight line satisfies the heat equation.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  -- The video writes these over the 3D straight-line graph of part 20,
  -- which stays (camera included), the formulas in the frame's top part.
  scene:section('Derivatives of a straight line', { source = 444 })
  local func = H.tex('T({x}, {t}) = c \\cdot {x}'):scale(1.5)
  local dx_T = m.Tex('c'):scale(1.5)
  local ddx_T = m.Tex('0'):scale(1.5)
  local dt_T = m.Tex('0'):scale(1.5)
  local function arrow_with(char, direction, rotate)
    local arrow = m.Vector(m.RIGHT * 1.5, { color = m.WHITE })
    if rotate then arrow:rotate(-math.pi / 2) end
    local label = H.tex('{\\partial \\over \\partial {' .. char .. '}}'):scale(0.7)
    label:next_to(arrow:get_center(), direction)
    return m.VGroup(arrow, label)
  end
  local dx1, dx2 = arrow_with('x', m.UP), arrow_with('x', m.UP)
  local dt_arrow = arrow_with('t', m.RIGHT, true)
  local target = func:copy()
  local dx_group = m.VGroup(target, dx1, dx_T, dx2, ddx_T):arrange(m.RIGHT)
  dx_group:center()
  -- The t arrow hangs under the "c x" end of the function.
  local tail = target:get_corner(m.DR) + m.LEFT * 0.6 + m.DOWN * m.MED_SMALL_BUFF
  dt_arrow:shift(tail - dt_arrow[1]:get_start())
  dt_T:next_to(dt_arrow[1]:get_end(), m.DOWN)
  local cx = m.VGroup(m.VectorizedPoint(target:get_corner(m.DR) + m.LEFT * 0.6))
  local up = m.UP * (m.FRAME_HEIGHT / 2 - 0.9 - dx_group:get_center()[2])
  for _, mob in ipairs({ func, dx_group, dt_arrow, dt_T, cx }) do
    mob:shift(up)
    mob:fix_in_frame()
  end

  scene:play(m.FadeInFromDown(func))
  scene:wait()
  scene:play(m.Transform(func, target), m.LaggedStartMap(m.Write, m.VGroup(dx1, dx2)), { run_time = 1 })
  scene:play(m.FadeTransform(func:copy(), dx_T), { path_arc = -math.pi / 2 })
  scene:play(m.TransformFromCopy(dx_T, ddx_T), { path_arc = -math.pi / 2 })
  scene:wait()
  scene:section('And in time', { source = 451 })
  scene:play(m.Write(dt_arrow))
  scene:play(m.FadeTransform(cx:copy(), dt_T))
  scene:wait()
end
