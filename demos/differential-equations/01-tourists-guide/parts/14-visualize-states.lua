-- VisualizeStates (phase_space.py): a grid of pendulums in every state,
-- collapsed into points of the theta / theta-dot plane, one state as a
-- pair of numbers, then its trajectory spiralling in, the physical
-- velocity against the abstract one.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/phase_space.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

local PI = math.pi

local function grid_of_states(top_buff)
  local n_thetas, n_omegas = 11, 7
  local height = m.FRAME_HEIGHT - (top_buff or 0)
  local cell = height / n_omegas
  local s = cell / 3
  local grid = m.VGroup()
  local pendulums = {}
  local x0 = -cell * (n_thetas - 1) / 2
  local y0 = -m.FRAME_HEIGHT / 2 + cell / 2
  for j = 1, n_omegas do
    local omega = -1.5 + 3 * (j - 1) / (n_omegas - 1)
    local row = m.VGroup()
    for i = 1, n_thetas do
      local theta = -3 * PI / 4 + 1.5 * PI * (i - 1) / (n_thetas - 1)
      local center = m.vec(x0 + (i - 1) * cell, y0 + (j - 1) * cell, 0)
      local rect = m.Rectangle({ width = cell, height = cell, stroke_color = m.WHITE, stroke_width = 2,
        fill_color = m.GREY_E, fill_opacity = 1 }):move_to(center)
      local pend = m.Pendulum({ initial_theta = theta, omega = omega, top_point = center, length = s,
        gravity = 4.9 * s, weight_diameter = 0.3 * s, include_theta_label = false, include_velocity_vector = true,
        angle_arc_radius = 0.2 * s, velocity_vector_multiple = 0.25 * s,
        max_velocity_vector_length_to_length_ratio = 0.8 })
      local state = m.VGroup(rect, pend)
      state.rect, state.pendulum, state.theta, state.omega = rect, pend, theta, omega
      row:add(state)
      pendulums[#pendulums + 1] = pend
    end
    grid:add(row)
  end
  return grid, pendulums
end

return function(scene)
  scene:section('All possible states', { source = 675 })
  C.reset(scene)
  local plane = P.plane()

  -- show_all_states_evolving
  -- The 77 swinging pendulums are drawn as light shapes from their
  -- physics (rod, weight, arc, velocity) rather than 77 redrawn groups.
  local grid, pendulums = grid_of_states()
  local rects = m.VGroup()
  for _, row in ipairs(grid.submobjects) do
    for _, st in ipairs(row.submobjects) do rects:add(st.rect) end
  end
  scene:add(rects)
  for _, p in ipairs(pendulums) do
    p:start_swinging(scene)
    scene:remove(p.live)
  end
  local swinging = m.always_redraw(function()
    local g = m.VGroup()
    for _, p in ipairs(pendulums) do
      local th, om = p:state_at()
      local top = p.fixed_point_tracker:get_center()
      local L = p.length
      local tip = top + m.vec(L * math.sin(th), -L * math.cos(th), 0)
      g:add(m.Line(top, top + m.vec(0, -L, 0), { stroke_width = 1, stroke_opacity = 0.4 }))
      g:add(m.Line(top, tip, { color = m.GREY_B, stroke_width = 2 }))
      g:add(m.Dot(tip, { radius = p.weight_diameter / 2, color = m.GREY_BROWN }))
      local mx = 0.8 * L
      local v = math.max(-mx, math.min(mx, p.velocity_vector_multiple * om))
      if math.abs(v) > 0.01 then
        g:add(m.Arrow(tip, tip + m.vec(math.cos(th), math.sin(th), 0) * v, { buff = 0, color = m.RED,
          stroke_width = 2, tip_length = 0.06 }))
      end
    end
    return g
  end)
  scene:add(swinging)
  scene:wait(15)

  -- show_grid_of_states_creation
  scene:section('A grid of states', { source = 690 })
  scene:clear()
  local title = m.TexText('All states'):to_edge(m.UP, m.MED_SMALL_BUFF)
  local grid2 = grid_of_states(title:get_height() + 2 * m.MED_SMALL_BUFF)
  scene:add(title)
  local middle = grid2[4]
  scene:play(m.LaggedStartMap(m.FadeIn, middle, { lag_ratio = 1, run_time = 2 }))
  scene:wait()
  local rest = m.VGroup()
  for j = 1, 7 do if j ~= 4 then rest:add(grid2[j]) end end
  scene:play(m.FadeIn(rest, { lag_ratio = 0.05, run_time = 2 }))
  scene:wait()

  -- collapse_grid_into_points
  scene:section('Points of a plane', { source = 699 })
  local dots = m.VGroup()
  local transforms = {}
  for _, row in ipairs(grid2.submobjects) do
    for _, state in ipairs(row.submobjects) do
      local dot = m.Dot(plane:c2p(state.theta, state.omega), { radius = 0.05, color = m.YELLOW })
      dots:add(dot)
      transforms[#transforms + 1] = m.ReplacementTransform(state, dot)
    end
  end
  transforms[#transforms + 1] = { lag_ratio = 0.1, run_time = 4 }
  scene:play(m.Create(plane), m.FadeOut(title), m.LaggedStart(unpack(transforms)))
  scene:wait()

  -- show_state_with_pair_of_numbers
  scene:section('A state is a pair of numbers', { source = 706 })
  local cfg = P.BIG
  local th_tr, om_tr = m.ValueTracker(cfg.initial_theta), m.ValueTracker(cfg.omega)
  local driver = P.driver(scene, th_tr, om_tr, cfg)
  driver:track()
  local state = P.state_picture(scene, driver, cfg)
  local dot = P.state_dot(plane, driver)
  local h_line = m.always_redraw(function()
    local th, om = driver:get()
    return m.DashedLine(plane:c2p(0, om), plane:c2p(th, om), { dash_length = 0.025, color = m.WHITE })
  end)
  local v_line = m.always_redraw(function()
    local th, om = driver:get()
    return m.DashedLine(plane:c2p(th, 0), plane:c2p(th, om), { dash_length = 0.025, color = m.YELLOW })
  end)
  scene:add(dot)
  scene:play(m.GrowFromPoint(state, plane:c2p(driver:get())), m.FadeOut(dots))
  P.show_state(scene, state, driver)
  for i, line in ipairs({ h_line, v_line }) do
    scene:play(m.FadeIn(line), m.ShowCreationThenDestruction(m.SurroundingRectangle(plane.axis_labels[i])),
      { run_time = 1 })
  end
  scene:play(m.ChangeValue(th_tr, th_tr:get_value() - 1, { rate_func = m.there_and_back, run_time = 2 }))
  scene:play(m.ChangeValue(om_tr, om_tr:get_value() + 3, { rate_func = m.there_and_back, run_time = 2 }))
  scene:wait()
  for _, v in ipairs({ { -2, 0 }, { 0, 3 }, { 2, 0 }, { 0, -2 } }) do
    if v[1] ~= 0 then
      scene:play(m.ChangeValue(th_tr, th_tr:get_value() + v[1], { run_time = 1.5 }))
    else
      scene:play(m.ChangeValue(om_tr, om_tr:get_value() + v[2], { run_time = 1.5 }))
    end
  end
  scene:wait()

  -- show_acceleration_dependence
  scene:section('Acceleration depends on both', { source = 721 })
  local ode = m.Tex(C.col(m.YELLOW, '\\ddot\\theta') .. '(t)', '=', '-\\mu ' .. C.col(m.YELLOW, '\\dot\\theta') ..
    '(t)', '-{g \\over L} \\sin\\big(' .. C.col(m.RED, '\\theta') .. '(t)\\big)')
  ode:move_to(m.vec(m.FRAME_WIDTH / 4, m.FRAME_HEIGHT / 4, 0))
  ode:add_background_rectangle()
  scene:play(m.Write(ode))
  scene:wait()
  scene:play(m.FadeOut(ode))

  -- show_evolution_from_a_start_state: the dot turns about a point up
  -- and to the right, then the pendulum is let go.
  scene:section('One trajectory', { source = 725 })
  local th0, om0 = th_tr:get_value(), om_tr:get_value()
  local function around(mob, coord)
    return m.UpdateFromAlphaFunc(mob, function(tr, a)
      local ang = 2 * PI * m.smooth(a)
      local dx, dy = -1, -1
      local x = 1 + dx * math.cos(ang) - dy * math.sin(ang)
      local y = 1 + dx * math.sin(ang) + dy * math.cos(ang)
      tr:set_value(coord == 1 and th0 + x or om0 + y)
    end, { rate_func = m.linear })
  end
  scene:play(around(th_tr, 1), around(om_tr, 2))
  scene:wait()
  local seg = driver:flow(60)
  local trajectory = P.trajectory(scene, plane, seg)
  scene:add(trajectory)
  scene:wait(20)

  -- Talk through start: back to the start, retrace the first stretch.
  scene:section('Theta-dot goes negative', { source = 750 })
  local frozen = trajectory
  local t_end = scene.time
  local held = m.always_redraw(function()
    local path = seg.path
    local n = math.min(#path / 3 - 1, math.floor((t_end - seg.t0) * 30))
    local pts = {}
    for i = 0, n do pts[#pts + 1] = plane:c2p(path[3 * i + 1], path[3 * i + 2]) end
    return m.VMobject(pts, { color = m.RED, stroke_width = 1 })
  end)
  scene:remove(frozen)
  scene:add(held)
  driver:track()
  -- The first stretch: until theta-dot is lowest (within the first tenth).
  local path = seg.path
  local best, best_y = 1, math.huge
  for i = 0, math.min(#path / 3 - 1, 60) do
    if path[3 * i + 2] < best_y then best, best_y = i, path[3 * i + 2] end
  end
  scene:wait()
  scene:play(m.ChangeValue(th_tr, path[1]), m.ChangeValue(om_tr, path[2]))
  scene:wait()
  local sub = m.ValueTracker(0)
  local sub_traj = m.always_redraw(function()
    local k = math.floor(sub:get_value() * best)
    local pts = {}
    for i = 0, math.max(1, k) do pts[#pts + 1] = plane:c2p(path[3 * i + 1], path[3 * i + 2]) end
    return m.VMobject(pts, { color = m.RED, stroke_width = 3 })
  end)
  scene:add(sub_traj)
  scene:play(m.ChangeValue(sub, 1, { run_time = 6 }),
    m.UpdateFromAlphaFunc(th_tr, function(tr, a) tr:set_value(path[3 * math.floor(m.smooth(a) * best) + 1]) end,
      { run_time = 6 }),
    m.UpdateFromAlphaFunc(om_tr, function(tr, a) tr:set_value(path[3 * math.floor(m.smooth(a) * best) + 2]) end,
      { run_time = 6 }))
  scene:wait()

  -- Comment on physical velocity vs. space position
  scene:section('Velocity is the vertical coordinate', { source = 763 })
  local v_vect_box = m.Circle({ radius = 0.6, color = m.YELLOW }):move_to(state.rect:get_center() + m.vec(0, -1.6, 0))
  scene:play(m.ShowCreationThenDestruction(v_vect_box))
  local y_axis_copy = m.Line(plane:c2p(0, -4), plane:c2p(0, 4), { color = m.PINK, stroke_width = 5 })
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(plane.axis_labels[2])),
    m.ShowCreationThenDestruction(y_axis_copy))
  local th, om = driver:get(scene.time)
  scene:play(m.ShowCreationThenDestruction(m.Line(plane:c2p(th, 0), plane:c2p(th, om), { color = m.PINK,
    stroke_width = 5 })))
  scene:wait()

  -- Abstract vs. physical
  scene:section('Abstract and physical', { source = 774 })
  local abstract = m.TexText('Abstract'):scale(2):to_corner(m.UR)
  abstract:add_background_rectangle()
  local physical = m.TexText('Physical'):next_to(state.rect:get_top(), m.DOWN)
  scene:play(plane:animate({ rate_func = m.there_and_back }):set_stroke(m.YELLOW, 0.5), m.FadeInFromDown(abstract))
  scene:wait()
  scene:play(m.FadeInFromDown(physical))
  scene:wait()

  -- Continue on spiral
  scene:section('Spiralling in', { source = 784 })
  local seg2 = driver:flow(30)
  scene:remove(sub_traj)
  scene:add(P.trajectory(scene, plane, seg2, { stroke_width = 3 }))
  scene:wait(20)
  state.pendulum:unfollow(scene)
end
