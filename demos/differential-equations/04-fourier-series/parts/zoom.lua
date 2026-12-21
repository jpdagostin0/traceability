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

-- The video composites the two renders in editing: the WithRectForZoom
-- scene (the whole drawing, shifted right) and the ZoomedIn scene (the
-- camera on the rectangle) shrunk into a framed inset at the upper left,
-- which later grows to full screen. Here one ZoomedScene display shows the
-- second chain (ZoomedIn's thin vectors, `role = 'zoom_only'`) magnified
-- from a rectangle that follows the tips' centre of mass at every drawn
-- time (computed, not animated).
local shared = require 'manim.shared'
local I = shared.I

local Inset = setmetatable({}, { __index = I.ZoomedScene })
Inset.__index = Inset

local function rect_of(points)
  local lo, hi = { math.huge, math.huge }, { -math.huge, -math.huge }
  for i = 1, #points, 3 do
    lo[1], lo[2] = math.min(lo[1], points[i]), math.min(lo[2], points[i + 1])
    hi[1], hi[2] = math.max(hi[1], points[i]), math.max(hi[2], points[i + 1])
  end
  return lo, hi
end

function Inset:_draw_one(pl, s, ctx, camera)
  if s.role == 'zoom_only' and not ctx.zoomed then return end
  local zoomed = s.role and self._camera_of_role[s.role]
  if not (zoomed and zoomed.frame_at) then return I.ZoomedScene._draw_one(self, pl, s, ctx, camera) end
  if ctx.zoomed then return end
  I.draw_state(pl, s, ctx)
  local dlo, dhi = rect_of(s.points)
  local dw, dh = dhi[1] - dlo[1], dhi[2] - dlo[2]
  if math.min(dw, dh) <= 1e-9 then return end
  local t = I.drawing and I.drawing.time or self.time
  local fc, fh = zoomed.frame_at(t, dh)
  local k = dh / fh
  local inner = {}
  for key, v in pairs(ctx) do inner[key] = v end
  inner.zoomed = true
  -- Strokes as wide as in the full-screen zoomed render, shrunk with the
  -- inset like the composited video.
  inner.stroke_scale = (ctx.stroke_scale or 1) / k * math.min(1, dh / m.FRAME_HEIGHT)
  pl:push()
  pl:clip(dlo[1], dlo[2], dhi[1], dhi[2])
  pl:translate((dlo[1] + dhi[1]) / 2, (dlo[2] + dhi[2]) / 2, 0)
  pl:scale(k, k, k)
  pl:translate(-fc[1], -fc[2], 0)
  local ok, err = pcall(self._draw_states, self, pl, inner, camera)
  pl:pop()
  if not ok then error(err, 0) end
end

function Inset:_draw_dynamic(pl, s, ctx, camera)
  if s.role == 'zoom_only' and not ctx.zoomed then return end
  if s.zoom_hidden and ctx.zoomed then return end
  return I.Scene._draw_dynamic(self, pl, s, ctx, camera)
end

local function mark(group, key, value)
  for _, leaf in ipairs(group:family_leaves()) do
    leaf[key] = value
    I.touch(leaf)
  end
end

-- Where the composite puts things: the drawing 2.8 right of centre, the
-- inset 16:9 at the upper left.
Z.SHIFT = m.vec(2.8, 0, 0)
Z.INSET_HEIGHT = 3.75

--- The inset layout: the whole drawing (300 vectors) on the right with a
--- blue rectangle following the tips, and a framed display at the upper
--- left magnifying that rectangle (ZoomedIn's thin vectors). `opts.clock`
--- sets the vector clock (to resume a drawing), `opts.full` starts the
--- display full screen. Returns `fc, display`.
function Z.inset_setup(scene, opts)
  opts = opts or {}
  scene:clear()
  Z.reset_camera(scene)
  if getmetatable(scene) ~= Inset then
    scene.zoomed_cameras = scene.zoomed_cameras or {}
    scene._camera_of_role = scene._camera_of_role or {}
    scene._display_of = scene._display_of or {}
    scene._camera_opts = scene._camera_opts or {}
    setmetatable(scene, Inset)
  end
  local center = Z.SHIFT + m.DOWN
  local fc = C.new(scene, { n_vectors = 300, slow_factor = 0.01, rect_scale_factor = 0.1, drawing_height = 7,
    center_point = center })
  Z.inset_path = Z.inset_path or C.get_path(fc, S.doodle(), { center = Z.SHIFT })
  local path = Z.inset_path
  fc.path_points = path
  local coefs = C.coefficients(fc, path)
  local vectors = fc:get_rotating_vectors({ coefficients = coefs })
  local circles = fc:get_circles(vectors)
  fc:set_decreasing_stroke_widths(circles)
  local drawn_path = fc:get_drawn_path(vectors)
  fc.vectors, fc.circles, fc.drawn_path = vectors, circles, drawn_path
  vectors:hide_in_zoomed_cameras()
  circles:hide_in_zoomed_cameras()

  -- ZoomedInFourierSeriesExample's chain: same coefficients and clock rate.
  local zc = C.new(scene, { n_vectors = 300, slow_factor = 0.01, center_point = center, max_circle_stroke_width = 0.3,
    vector_config = { max_tip_length_to_length_ratio = 0.15, tip_length = 0.05, stroke_width = 6, min_length = 0.001,
      max_stroke_width_to_length_ratio = 50 } })
  local zvectors = zc:get_rotating_vectors({ coefficients = coefs })
  local zcircles = zc:get_circles(zvectors)
  zcircles:set_stroke(nil, 0.3, 0.5)
  mark(zvectors, 'role', 'zoom_only')
  mark(zcircles, 'role', 'zoom_only')
  local clock = opts.clock or 1
  fc.vector_clock:set_value(clock)
  zc.vector_clock:set_value(clock)
  circles:set_stroke(nil, fc.max_circle_stroke_width, 0.5)

  local h = fc.rect_scale_factor * m.FRAME_HEIGHT
  local _, display = scene:add_zoomed_camera({
    zoomed_display_height = Z.INSET_HEIGHT, zoomed_display_width = Z.INSET_HEIGHT * 16 / 9,
    zoomed_display_corner = m.UL, zoomed_display_corner_buff = 0.2, image_frame_stroke_width = 1.5,
  })
  display.display_frame:set_stroke(m.GREY_B, 1.5)
  local camera = display.camera
  -- The rectangle (0.8 tall) shows at most ten times enlarged; a display
  -- taller than the frame (full screen in a tall pane) shows more around it.
  camera.frame_at = function(t, dh)
    local _, mass = tips_at(fc, t)
    return mass, math.max(h, dh / (m.FRAME_HEIGHT / h))
  end
  local rect = m.always_redraw(function()
    local _, mass = tips_at(fc, m.frame_time(scene.time))
    return m.ScreenRectangle({ height = h }):set_stroke(m.BLUE, 1):move_to(mass)
  end)
  rect:hide_in_zoomed_cameras()
  if opts.full then Z.fill_screen(display) end
  scene:add(vectors, circles, drawn_path, zvectors, zcircles, rect, display)
  fc.zoom_chain = zc
  return fc, display
end

--- The display grown to cover the whole pane (ten times zoom).
function Z.fill_screen(display)
  return display:set_height(3 * m.FRAME_HEIGHT):move_to(m.ORIGIN)
end

--- The display back in its inset corner.
function Z.to_inset(display)
  display:set_height(Z.INSET_HEIGHT)
  return display:to_corner(m.UL, 0.2)
end

return Z
