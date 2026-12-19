-- WhatIsSurfaceArea: a wavy surface drawn piece by piece, its ripples
-- sharpening and relaxing: surface area defined by little flat pieces.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local TAU = 2 * math.pi

local function get_surface(radius, amplitude, power)
  local function alt_pow(x, y)
    local s = x < 0 and -1 or 1
    return s * math.abs(x) ^ y
  end
  -- 50 by 10 faces (the video's 100 by 20, rebuilt every frame, is 2000).
  return m.FacetedSurface(function(u, v)
    return {
      radius * v * math.cos(TAU * u),
      radius * v * math.sin(TAU * u),
      amplitude * v * v * alt_pow(math.sin(5 * TAU * u), power),
    }
  end, { resolution = { 50, 10 }, v_range = { 0.01, 1 }, stroke_width = 0 })
end

return function(scene)
  scene:section('What is surface area?', { source = 588 })
  scene:clear()
  local title = m.TexText('What is surface area?')
  title:scale(1.5)
  title:to_edge(m.UP)
  scene:add_fixed_in_frame_mobjects(title)

  local power_tracker = m.ValueTracker(1)
  local surface = m.always_redraw(function() return get_surface(3, 1, power_tracker:get_value()) end)
  local pieces = get_surface(3, 1, 1)
  C.shuffle(pieces.submobjects, C.random(13))

  scene:set_camera_orientation({ phi = C.DEFAULT_CAMERA.phi, theta = C.DEFAULT_CAMERA.theta, zoom = 0.9, focus = m.ORIGIN })
  scene:begin_ambient_camera_rotation()
  scene:play(m.LaggedStartMap(m.DrawBorderThenFill, pieces, { lag_ratio = 0.2, run_time = 4 }))
  scene:remove(pieces)
  scene:add(surface)
  scene:play(m.ChangeValue(power_tracker, 5, { run_time = 2 }))
  scene:play(m.ChangeValue(power_tracker, 1, { run_time = 2 }))
  scene:wait(2)
  scene:stop_ambient_camera_rotation()
end
