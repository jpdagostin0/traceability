-- SimpleDampenedPendulum (pendulum.py) and ShowSineValues
-- (wordy_scenes.py): a damped pendulum released at 150 degrees, the
-- equation's sine of theta set against the cosine of the textbook
-- solution, and sine values sliding from 60 to 0 to 90 degrees. The
-- sine-against-solution card between them follows the narration (its
-- manim class is not in the source).
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local PI = math.pi
local DEG = PI / 180

local function sine_formula(angle)
  local deg = math.floor(angle / DEG + 0.5)
  local value = string.format('%.3f', math.sin(deg * DEG))
  return m.Tex('\\sin(', C.col(m.YELLOW, deg .. '^\\circ'), ') = ' .. value):scale(1.5)
end

return function(scene)
  scene:section('A juicy differential equation', { source = 535 })
  C.reset(scene)
  local ode = C.get_ode():to_edge(m.UP)
  local pendulum = m.Pendulum({ top_point = m.ORIGIN, initial_theta = 150 * DEG, damping = 0.5 })
  scene:add(ode, pendulum)
  pendulum:start_swinging(scene)
  scene:wait(8)

  scene:section('Sine in the equation', { source = 546 })
  pendulum:end_swinging(scene)
  local solution = m.Tex(C.THETA .. '(t) = \\theta_0 \\cos\\left(\\sqrt{\\,' .. C.L .. ' / ' .. C.G ..
    '} \\cdot t\\right)')
  solution:next_to(ode, m.DOWN, m.LARGE_BUFF * 2)
  scene:play(m.FadeOut(pendulum), m.FadeIn(solution, { shift = m.UP }))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(ode[4])))
  scene:wait(2)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(solution, { color = m.YELLOW })))
  scene:wait(4)
  scene:play(m.FadeOut(solution), m.FadeOut(ode))

  -- ShowSineValues
  scene:section('Sine takes theta as input', { source = 563 })
  local tracker = m.ValueTracker(60 * DEG)
  local formula = m.always_redraw(function() return sine_formula(tracker:get_value()) end)
  scene:add(formula)
  scene:play(m.ChangeValue(tracker, 0, { run_time = 3 }))
  scene:wait()
  scene:play(m.ChangeValue(tracker, 90 * DEG, { run_time = 3 }))
  scene:wait()
end
