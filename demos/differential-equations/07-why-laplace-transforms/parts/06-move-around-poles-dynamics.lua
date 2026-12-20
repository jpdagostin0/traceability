-- MoveAroundPolesSeeDynamics (derivatives.py), second half: only the pole
-- pair at +-2i is left, so the mass swings as a pure cosine; moving the
-- pair left makes the swings die out, moving it right makes them grow.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local G = require 'parts.complex_graph'

return function(scene)
  scene:section('Moving the poles', { source = 209 })
  C.restore('poles', scene)
  local P = C.poles
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 8 / 9.62, focus = { -5, 1.08, 0 } })

  -- Move s: one tracker and its conjugate.
  local sr, si = m.ValueTracker(0), m.ValueTracker(2)
  P.t = 0
  P.clock:set_value(0)
  -- amp_tracker: x0.992 a frame (decay), later x1.005 (growth), at 60 fps.
  local amp = { t0 = 0, rate = 0, base = 1 }
  local function amp_at(t) return amp.base * math.exp(amp.rate * (t - amp.t0)) end
  P.get_s_values = function()
    return { { sr:get_value(), si:get_value() }, { sr:get_value(), -si:get_value() } }
  end
  P.s_values = P.get_s_values()
  P.graph_func = function(t)
    local s = { sr:get_value(), si:get_value() }
    return 2 * 0.5 * G.exp({ s[1] * t, s[2] * t })[1]
  end
  P.func = function(t) return amp_at(t) * math.cos(2 * t) end

  local old = P.graph_mob
  local graph = P.graph()
  scene:remove(old)
  scene:add(graph)
  P.tick(scene, 10)

  local function move_to(re, dur, rate)
    amp.base, amp.t0, amp.rate = amp_at(P.t), P.t, rate
    local saved = P.s_values
    P.s_values = { { re, 2 }, { re, -2 } }
    local target = P.graph()
    P.s_values = saved
    P.tick(scene, dur, m.ChangeValue(sr, re, { run_time = dur }), m.Transform(graph, target, { run_time = dur }))
  end
  move_to(-0.5, 2, 60 * math.log(0.992))
  P.tick(scene, 4)
  move_to(0.2, 3, 60 * math.log(1.005))
  P.tick(scene, 15)
end
