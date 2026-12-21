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
  scene:wait(5.5)

  -- ComingUp (wordy_scenes.py): a GREY_E card with a framed screen, which
  -- the video fills with the phase-space flow of later on (a still of the
  -- pendulum's field here).
  local card = m.VGroup(C.grey_background())
  local title = m.TexText('Coming up'):scale(1.5):to_edge(m.UP)
  local screen = m.Screen({ height = 6, color = m.BLUE_D, content = function()
    local field = m.VectorField(C.pendulum_field(0.3, 9.8, 3), { x_min = -7, x_max = 7, y_min = -4, y_max = 4,
      delta_x = 0.5, delta_y = 0.5, max_magnitude = 4 })
    local g = m.VGroup(field, m.Line(m.vec(-7, 0, 0), m.vec(7, 0, 0), { stroke_width = 2 }),
      m.Line(m.vec(0, -4, 0), m.vec(0, 4, 0), { stroke_width = 2 }))
    g:set_width(7, true):set_height(4, true)
    -- The pendulum's own panel in the lower left corner, as in the clip.
    local panel = m.Rectangle({ width = 1.8, height = 1.8, stroke_color = m.WHITE, stroke_width = 2,
      fill_color = m.GREY_E, fill_opacity = 1 })
    panel:move_to(g:get_corner(m.DL) + m.vec(0.95, 0.95, 0))
    local top = panel:get_center() + m.vec(0, 0.2, 0)
    local bob = top + m.vec(0.7 * math.sin(2.2), -0.7 * math.cos(2.2), 0)
    g:add(panel, m.DashedLine(top, top + m.DOWN * 0.8, { stroke_width = 1 }), m.Line(top, bob, { stroke_width = 2 }),
      m.Dot(bob, { radius = 0.08, color = m.GREY_B }))
    return g
  end })
  screen:next_to(title, m.DOWN)
  card:add(title, screen)
  card:set_z_index(500)
  scene:add(card)
  scene:wait(2.5)

  scene:section('Sine in the equation', { source = 546 })
  scene:remove(card)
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
