-- FourierSeriesExampleWithRectForZoom and ZoomedInFourierSeriesExample
-- (_2019/diffyq/part4/long_fourier_scenes.py): 300 vectors draw a long
-- one-line drawing very slowly, a small rectangle follows the tips, and the
-- zoomed versions put the camera on that rectangle.
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'
local cos, sin, TAU = math.cos, math.sin, 2 * math.pi

local Z = {}

--- The scene's vectors and circles for the one-line drawing (FourierOneLine,
--- here the doodle of parts/shapes.lua), `opts` overriding the CONFIG.
function Z.setup(scene, opts)
  scene:clear()
  local cfg = { n_vectors = 300, slow_factor = 0.01, rect_scale_factor = 0.1, start_drawn = true, drawing_height = 7,
    rect_stroke_width = 1 }
  for k, v in pairs(opts or {}) do cfg[k] = v end
  local fc = C.new(scene, cfg)
  Z.path = Z.path or C.get_path(fc, S.doodle(), { center = m.ORIGIN })
  local path = Z.path
  local vectors, circles = C.add_vectors_circles_path(fc, path)
  circles:set_stroke(nil, fc.max_circle_stroke_width, 0.5)
  return fc
end

-- The chain's tips at scene time `t` (the coefficients stay put).
local function tips_at(fc, t)
  local vectors = fc.vectors
  local cs = vectors:get_coefficients(t)
  local clock = fc.vector_clock:get_value(t)
  local c = vectors:get_center_point()
  local x, y = c[1], c[2]
  local sx, sy = 0, 0
  for i, f in ipairs(vectors.freqs) do
    local a = TAU * f * clock
    local k = cs[i]
    x, y = x + k[1] * cos(a) - k[2] * sin(a), y + k[1] * sin(a) + k[2] * cos(a)
    sx, sy = sx + x, sy + y
  end
  local n = #vectors.freqs
  return m.vec(x, y, 0), m.vec(sx / n, sy / n, 0)
end

--- The rectangle's centre at time `t`: the tips' centre of mass, or the last
--- tip (`opts.last_tip`, the 100x zoom).
local function rect_center(fc, t, last_tip)
  local tip, mass = tips_at(fc, t)
  return last_tip and tip or mass
end

--- A ScreenRectangle following the tips over the next `duration` seconds.
function Z.add_rect(fc, duration, last_tip)
  local scene = fc.scene
  local h = fc.rect_scale_factor * m.FRAME_HEIGHT
  local rect = m.ScreenRectangle({ height = h })
  rect:set_stroke(m.BLUE, fc.rect_stroke_width)
  local follow = m.always_redraw(function()
    local p
    if last_tip then
      p = fc.vectors:get_end()
    else
      local ends = fc.vectors:get_ends()
      local n = #fc.vectors.freqs
      local sx, sy = 0, 0
      for i = 1, n do sx, sy = sx + ends[i][1], sy + ends[i][2] end
      p = m.vec(sx / n, sy / n, 0)
    end
    return rect:copy():move_to(p)
  end)
  scene:add(follow)
  return follow
end

--- Camera keys putting the frame on the rectangle for `duration` seconds
--- (MovingCameraScene's camera_frame is the rectangle).
function Z.follow_camera(fc, duration, last_tip)
  local scene = fc.scene
  local h = fc.rect_scale_factor * m.FRAME_HEIGHT
  local step = 0.1
  local t0 = scene.time
  local function cam(t)
    return { phi = 0, theta = -math.pi / 2, focus = rect_center(fc, t, last_tip), height = h }
  end
  local events = scene.camera_events
  local prev = cam(t0)
  events[#events + 1] = { t0 = t0, t1 = t0, to = prev }
  local n = math.ceil(duration / step)
  for k = 1, n do
    local t = t0 + k * step
    local now = cam(t)
    events[#events + 1] = { t0 = t - step, t1 = t, from = prev, to = now, rate_func = m.linear }
    prev = now
  end
  scene.camera_state.focus, scene.camera_state.height = prev.focus, prev.height
end

--- Puts the camera back on the whole frame.
function Z.reset_camera(scene)
  scene:set_camera_orientation({ focus = m.ORIGIN, zoom = 1 })
end

return Z
