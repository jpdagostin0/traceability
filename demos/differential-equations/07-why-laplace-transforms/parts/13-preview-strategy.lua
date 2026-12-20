-- PreviewStrategy (derivatives.py): the plan in four boxes: transform the
-- differential equation, solve the transformed equation algebraically,
-- invert to get the solution; the top row is the time domain, the bottom
-- the s domain.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The strategy', 475)
  local ode = m.Text('Differential\nEquation')
  local lt_ode = m.Text('Transformed\nEquation', { color = m.YELLOW })
  local lt_ans = m.Text('Transformed\nSolution', { color = m.YELLOW })
  local ans = m.Text('Solution')
  -- Corners of a 6 x 4 rectangle: UL, DL, DR, UR.
  ode:move_to({ -3, 2, 0 }); lt_ode:move_to({ -3, -2, 0 }); lt_ans:move_to({ 3, -2, 0 }); ans:move_to({ 3, 2, 0 })

  local lt_arrow = C.lt_arrow(ode, lt_ode, { buff = 0.25 })
  local solve_arrow = C.lt_arrow(lt_ode, lt_ans, { label_tex = '\\substack{\\text{Solve} \\\\ \\text{(Algebraically)}}' })
  local inv_lt_arrow = C.lt_arrow(lt_ans, ans, { label_tex = '\\mathcal{L}^{-1}', buff = 0.25 })

  scene:add(ode)
  scene:wait()
  scene:play(C.grow_lt_arrow(lt_arrow), m.FadeTransform(ode:copy(), lt_ode), { run_time = 1.5 })
  scene:wait()
  scene:play(C.grow_lt_arrow(solve_arrow), m.FadeTransform(lt_ode:copy(), lt_ans), { run_time = 1.5 })
  scene:wait()
  scene:play(C.grow_lt_arrow(inv_lt_arrow), m.FadeTransform(lt_ans:copy(), ans), { run_time = 1.5 })
  scene:wait()

  -- Add domain backgrounds
  local time_domain = m.Rectangle({ width = 14.22, height = 8 * 0.55, color = m.BLUE, stroke_width = 3 })
  time_domain:move_to({ 0, 4 - 8 * 0.55 / 2, 0 })
  local s_domain = m.Rectangle({ width = 14.22, height = 8 * 0.45, color = m.YELLOW, stroke_width = 3 })
  s_domain:move_to({ 0, -4 + 8 * 0.45 / 2, 0 })
  local time_label = m.Text('Time domain'):next_to(time_domain:get_corner(m.UL), m.DR)
  local s_label = m.Text('s domain', { color = m.YELLOW }):next_to(s_domain:get_corner(m.UL), m.DR)
  scene:play(m.LaggedStart(m.FadeIn(time_domain), m.FadeIn(time_label), m.FadeIn(s_domain), m.FadeIn(s_label)))
  scene:wait()
end
