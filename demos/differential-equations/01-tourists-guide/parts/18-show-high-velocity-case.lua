-- ShowHighVelocityCase (phase_space.py): a state with high
-- theta-dot travels far to the right (the pendulum goes over the top
-- several times) before spiralling in; the camera follows.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

return function(scene)
  scene:section('A high starting velocity', { source = 969 })
  C.reset(scene)
  local plane = P.plane({ x_max = 15 })
  local field = m.VectorField(P.field_func(plane, P.BIG), { max_magnitude = 3, x_min = -8, x_max = 14.5 })
  scene:add(plane, field)
  local cfg = {}
  for k, v in pairs(P.BIG) do cfg[k] = v end
  cfg.max_velocity_vector_length_to_length_ratio = 1
  local th_tr, om_tr = m.ValueTracker(0), m.ValueTracker(4)
  local driver = P.driver(scene, th_tr, om_tr, cfg)
  driver:track()
  -- The state picture rides with the camera (MaintainPositionRelativeTo).
  local state = P.state_picture(scene, driver, cfg)
  state:to_edge(m.DOWN, m.SMALL_BUFF)
  local shift_at = { t = math.huge }
  local function offset()
    local a = math.max(0, math.min(1, (C.now(scene) - shift_at.t) / 7.5))
    return m.vec(2 * math.pi * m.smooth(a), 0, 0)
  end
  local rect = m.always_redraw(function() return state.rect:copy():shift(offset()) end)
  scene:add(rect, state.pendulum)
  state.pendulum:follow(scene, driver.theta, driver.omega, { offset = offset })
  local dot = P.state_dot(plane, driver)
  scene:add(dot)

  -- show_high_vector
  local top = m.VGroup()
  for _, a in ipairs(field.submobjects) do
    local c = a:get_center()
    if c[2] > 1.5 then top:add(a:copy():set_stroke(m.PINK, 3)) end
  end
  scene:play(m.ShowCreationThenDestruction(top, { run_time = 2, lag_ratio = 0.01 }))

  -- show_trajectory: the field's flow (as drawn) for 25 s, the frame
  -- shifting right by tau early on.
  local func = P.fast_field_func(P.BIG)
  local path = m.flow_trajectory(func, plane:c2p(0, 4), 25, 25 * 30, { escape = 1e9 })
  local t0 = scene.time
  local traj = m.always_redraw(function()
    local n = math.min(#path / 3 - 1, math.floor((C.now(scene) - t0) * 30))
    if n < 1 then return m.VGroup() end
    local pts = {}
    for i = 0, n do pts[#pts + 1] = m.vec(path[3 * i + 1], path[3 * i + 2], 0) end
    return m.VMobject(pts, { color = m.WHITE, stroke_width = 2 })
  end)
  local function at_now()
    local x = math.max(0, (C.now(scene) - t0) * 30)
    local n = #path / 3 - 1
    local k = math.min(math.floor(x), n)
    return plane:p2c(m.vec(path[3 * k + 1], path[3 * k + 2], 0))
  end
  scene:remove(dot)
  local tracker_th = { get_value = function() return (at_now()) end }
  local tracker_om = { get_value = function() return select(2, at_now()) end }
  state.pendulum:unfollow(scene)
  scene:remove(state.pendulum)
  state.pendulum:follow(scene, tracker_th, tracker_om, { offset = offset })
  shift_at.t = scene.time
  local moving_dot = m.always_redraw(function() return m.Dot(plane:c2p(at_now()), { color = m.PINK }) end)
  scene:add(traj, moving_dot)
  scene:move_camera({ focus = m.vec(2 * math.pi, 0, 0), run_time = 7.5 })
  scene:wait(12)
end
