-- ManipulateSpace: space itself bent by a wave and then by the matrix
-- [[2, 1], [1, 2]], the language of physicists and graphics programmers.
-- Ported without a LinearTransformationScene (no background plane, no basis
-- vectors in the source's CONFIG). The pi creature is a stand-in (see
-- manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local function plane_wave_homotopy(x, y, z, t)
  local norm = math.sqrt(x * x + y * y)
  local tau = 5 + (-5 - 5) * t + norm / m.FRAME_X_RADIUS
  local alpha = 1 / (1 + math.exp(-tau))
  return x, y + 0.5 * math.sin(2 * math.pi * alpha) - t * m.SMALL_BUFF / 2, z
end

return function(scene)
  scene:section('Manipulating space', { source = 540 })
  scene:clear()
  local matrix_rule = m.Tex('\\left[\\begin{array}{c} x \\\\ y \\end{array}\\right] \\rightarrow '
    .. '\\left[\\begin{array}{c} 2x + y \\\\ y + 2x \\end{array}\\right]')
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -10, 10, 1 } })
  local pi_creature = m.PiCreature({ color = m.PINK }):scale(0.5)
  pi_creature:shift(-pi_creature:get_corner(m.DL))
  plane:prepare_for_nonlinear_transform()

  scene:play(m.ShowCreation(plane, { run_time = 2 }))
  scene:play(m.FadeIn(pi_creature))
  scene:play(m.Blink(pi_creature))
  plane:add(pi_creature)
  scene:play(m.Homotopy(plane_wave_homotopy, plane, { run_time = 3 }))
  scene:wait(2)
  scene:play(m.ApplyMatrix({ { 2, 1 }, { 1, 2 } }, plane, { run_time = 3 }))
  scene:wait()
  scene:play(m.FadeOut(plane), m.Write(matrix_rule), { run_time = 2 })
  scene:wait()
end
