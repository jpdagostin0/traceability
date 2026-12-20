-- FluidFlowAsHillGradient: the flow of a field that is the downhill
-- direction of a hill with two pits, its stream lines lifted onto the hill;
-- the camera tilts to show the height.
--
-- Change: the chapter's scene is 2D, so the 3D view is an orthographic
-- projection of the plane and the lifted lines, tilted and turned like the
-- original's camera (phi 0 to 70 degrees, then turning 0.1 rad/s).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function potential(x, y)
  local result = 2 - 0.01 * (((x - 4) ^ 2 + y ^ 2) * ((x + 4) ^ 2 + y ^ 2))
  return math.max(-10, result)
end

local function negative_gradient(p)
  local dt = 1e-5
  local z = potential(p[1], p[2])
  return m.vec(-(potential(p[1] + dt, p[2]) - z) / dt, -(potential(p[1], p[2] + dt) - z) / dt, 0)
end

return function(scene)
  scene:section('Flow as the downhill direction of a hill', { source = 105 })
  scene:clear()
  local phi = m.ValueTracker(0)
  local theta = m.ValueTracker(0)
  local function project(x, y, z)
    local a, f = theta:get_value(), phi:get_value()
    local c, s = math.cos(a), math.sin(a)
    local rx, ry = c * x - s * y, s * x + c * y
    return rx, ry * math.cos(f) + z * math.sin(f)
  end
  local lines = m.StreamLines(negative_gradient, {
    virtual_time = 3, color_lines_by_magnitude = false,
    start_points_generator_config = { delta_x = 0.4, delta_y = 0.4 },
  })
  -- Lift every line onto the hill.
  for _, line in ipairs(lines.submobjects) do
    local p = line.points
    for k = 1, #p, 3 do p[k + 2] = potential(p[k], p[k + 1]) end
  end
  local flow = m.AnimatedStreamLines(lines, { line_anim_class = 'ShowPassingFlash' })
  local function flat(group)
    group:apply_points(function(x, y, z)
      local px, py = project(x, y, z)
      return px, py, 0
    end)
    return group
  end
  local plane = m.NumberPlane()
  local projected_plane = m.always_redraw(function()
    if phi:get_value() == 0 and theta:get_value() == 0 then return plane end
    return flat(plane:copy())
  end)
  local projected_flow = m.always_redraw(function() return flat(flow:_build()) end)
  flow.start_time = scene.time
  scene:add(projected_plane, projected_flow)
  scene:wait(3)
  -- begin_ambient_camera_rotation(rate=0.1) and move_camera(phi=70 deg)
  local rest = 11
  scene:play(m.ChangeValue(phi, 70 * math.pi / 180, { run_time = 2 }),
    m.ChangeValue(theta, 0.1 * rest, { run_time = rest, rate_func = m.linear }))
end
