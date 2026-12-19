-- TryFittingCirclesDirectly: the video's externally animated shot (no
-- scene code in sphere_area.py) of trying to lay a flat circle and a sheet
-- of paper onto the sphere, built here from the captions in the same style:
-- a flat disc of radius R wraps over the north pole keeping its radial
-- lengths, and its rim, too long for the sphere, wrinkles.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local sin, cos, abs = math.sin, math.cos, math.abs

--- A flat shape over the north pole, `t` of the way to wrapping onto the
--- sphere: a point at distance s from the pole lands at arc length s, and
--- what the sphere has no room for (s - R sin(s / R) around) folds out.
local function wrapped(shape, t, colors)
  local R = C.R
  return m.FacetedSurface(function(u, v)
    local x, y = shape(u, v)
    local s = math.sqrt(x * x + y * y)
    local az = math.atan2(y, x)
    local a = s / R
    local flat = { x, y, R }
    local excess = s - R * sin(a)
    local lift = 0.35 * excess * abs(sin(6 * az))
    local rr = R + lift
    local on = { rr * sin(a) * cos(az), rr * sin(a) * sin(az), rr * cos(a) }
    return { flat[1] + (on[1] - flat[1]) * t, flat[2] + (on[2] - flat[2]) * t, flat[3] + (on[3] - flat[3]) * t + 0.01 }
  end, { resolution = { 8, 48 }, checkerboard_colors = colors, stroke_width = 0 })
end

local function disc(u, v)
  return C.R * u * cos(2 * math.pi * v), C.R * u * sin(2 * math.pi * v)
end

local function sheet(u, v)
  -- A square sheet as large as the disc, in polar-ish coordinates so it
  -- shares the disc's mapping: u along the ray, v around.
  local az = 2 * math.pi * v
  local c, s = cos(az), sin(az)
  local reach = C.R * 1.1 / math.max(abs(c), abs(s))
  return reach * u * c, reach * u * s
end

return function(scene)
  scene:section('Fitting circles onto the sphere', { source = 29 })
  scene:clear()
  scene:set_camera_orientation({ phi = 65 * DEG, theta = -110 * DEG, zoom = 0.9, focus = m.vec(0, 0, 0.5) })

  local sphere = C.get_sphere()
  local circles = m.VGroup()
  for i = 1, 4 do
    local c = m.Circle({ radius = 0.6, stroke_color = m.WHITE, stroke_width = 1, fill_color = m.GREY_BROWN, fill_opacity = 1 })
    circles:add(c)
  end
  circles:arrange_in_grid({ rows = 2, cols = 2, buff = m.MED_SMALL_BUFF })
  circles:to_corner(m.UR):fix_in_frame()
  scene:add(sphere)
  scene:play(m.FadeIn(sphere), m.LaggedStartMap(m.FadeIn, circles, { lag_ratio = 0.3 }))
  scene:begin_ambient_camera_rotation(0.05)

  local t = m.ValueTracker(0)
  local brown = { m.GREY_BROWN, m.interpolate_color(m.GREY_BROWN, m.BLACK, 0.25) }
  local piece = m.always_redraw(function() return wrapped(disc, t:get_value(), brown) end)
  scene:play(m.FadeOut(circles[1]), m.FadeIn(piece))
  scene:play(m.ChangeValue(t, 1, { run_time = 3 }))
  scene:wait(2)
  scene:play(m.ChangeValue(t, 0, { run_time = 2 }))
  scene:play(m.FadeOut(piece))

  -- "trying to fit, say, a piece of paper around the sphere just doesn't work"
  local paper_t = m.ValueTracker(0)
  local paper = m.always_redraw(function()
    return wrapped(sheet, paper_t:get_value(), { m.GREY_A, m.GREY_B })
  end)
  scene:play(m.FadeIn(paper))
  scene:play(m.ChangeValue(paper_t, 1, { run_time = 3 }))
  scene:wait(2)
  scene:play(m.ChangeValue(paper_t, 0, { run_time = 2 }), m.FadeOut(m.VGroup(circles[2], circles[3], circles[4])))
  scene:play(m.FadeOut(paper), m.FadeOut(sphere))
  scene:stop_ambient_camera_rotation()
end
