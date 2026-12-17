-- ZoomedScene: a 2D scene with a zoomed camera, whose frame marks a region
-- that a display rectangle shows magnified (manim's ZoomedScene).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, min, max = math.sqrt, math.min, math.max
local vec = I.vec
local draw_state = I.draw_state

local ZoomedScene = setmetatable({}, { __index = I.Scene })
ZoomedScene.__index = ZoomedScene

--- A 2D scene with `scene.zoomed_camera.frame` (a rectangle in the scene
--- marking the zoomed region) and `scene.zoomed_display` (where it shows
--- magnified, with `display_frame` as its border). Options follow manim:
--- `zoom_factor` (0.15, frame size over display size),
--- `zoomed_display_height`/`zoomed_display_width` (3), `zoomed_display_center`
--- or `zoomed_display_corner` (UR) with `zoomed_display_corner_buff`,
--- `zoomed_camera_frame_starting_position` (ORIGIN),
--- `image_frame_stroke_width` (3) and
--- `zoomed_camera_config = { default_frame_stroke_width = 2 }`.
function M.ZoomedScene(opts)
  opts = opts or {}
  local s = setmetatable(M.Scene(opts), ZoomedScene)
  local height = opts.zoomed_display_height or 3
  local width = opts.zoomed_display_width or 3
  local factor = opts.zoom_factor or 0.15
  local camera_config = opts.zoomed_camera_config or {}

  local frame = M.Rectangle({ width = width * factor, height = height * factor,
    color = camera_config.default_frame_stroke_color or M.WHITE,
    stroke_width = camera_config.default_frame_stroke_width or 2 })
  frame.role = 'zoom_frame'
  frame:move_to(opts.zoomed_camera_frame_starting_position or M.ORIGIN)

  -- The display: an opaque backing in the scene's background colour (the
  -- zoomed camera's background) that the magnified view is drawn over.
  local background = s.background or M.BLACK
  local display = M.Rectangle({ width = width, height = height, stroke_width = 0,
    fill_color = background, fill_opacity = 1 })
  display.role = 'zoom_display'
  local display_frame = M.Rectangle({ width = width, height = height, color = M.WHITE,
    stroke_width = opts.image_frame_stroke_width or 3 })
  local zoomed_display = M.VGroup(display, display_frame)
  zoomed_display.display_frame = display_frame
  zoomed_display.display = display
  if opts.zoomed_display_center then
    zoomed_display:move_to(opts.zoomed_display_center)
  else
    zoomed_display:to_corner(opts.zoomed_display_corner or M.UR,
      opts.zoomed_display_corner_buff or M.DEFAULT_MOBJECT_TO_EDGE_BUFF)
  end
  frame:set_z_index(100)
  zoomed_display:set_z_index(100)

  s.zoomed_camera = { frame = frame }
  s.zoomed_display = zoomed_display
  s.zoom_factor = factor
  s.zoom_activated = false
  return s
end

--- Shows the zoomed display (and the frame) from now on. With `animate`
--- (`activate_zooming(true)` or `{ animate = true }`), the frame first
--- shrinks from the whole screen onto its region, then the display pops out.
function ZoomedScene:activate_zooming(opts)
  local animate = opts == true or (type(opts) == 'table' and opts.animate)
  self.zoom_activated = true
  if animate then
    self:play(self:get_zoom_in_animation())
    self:play(self:get_zoomed_display_pop_out_animation())
  end
  return self:add_foreground_mobjects(self.zoomed_camera.frame, self.zoomed_display)
end

--- The frame shrinking from the whole screen to where it is (2 seconds).
function ZoomedScene:get_zoom_in_animation(opts)
  opts = opts or {}
  local frame = self.zoomed_camera.frame
  frame:save_state()
  frame:stretch_to_fit_width(self.frame_width)
  frame:stretch_to_fit_height(self.frame_height)
  frame:center()
  frame:set_stroke(nil, 0)
  return M.Restore(frame, { run_time = opts.run_time or 2, rate_func = opts.rate_func })
end

--- The display growing out of the frame to where it is.
function ZoomedScene:get_zoomed_display_pop_out_animation(opts)
  local display = self.zoomed_display
  display:save_state()
  display:replace(self.zoomed_camera.frame, nil, true)
  return M.Restore(display, opts)
end

--- How many times smaller the frame is than the display (manim's
--- `get_zoom_factor`: frame height over display height).
function ZoomedScene:get_zoom_factor()
  return self.zoomed_camera.frame:get_height() / self.zoomed_display.display:get_height()
end

--- Corners `lo, hi` of a state's points in x and y.
local function rect_of(points)
  local lo, hi = vec(math.huge, math.huge, 0), vec(-math.huge, -math.huge, 0)
  for i = 1, #points, 3 do
    lo[1], lo[2] = min(lo[1], points[i]), min(lo[2], points[i + 1])
    hi[1], hi[2] = max(hi[1], points[i]), max(hi[2], points[i + 1])
  end
  return lo, hi
end

--- Draws the display's backing, then the scene inside the zoomed frame
--- stretched onto the display and clipped to it. The magnified view leaves
--- out the display and the frame themselves.
function ZoomedScene:_draw_one(pl, s, ctx, camera)
  if s.role == 'zoom_frame' and ctx.zoomed then return end
  if s.role ~= 'zoom_display' then return I.Scene._draw_one(self, pl, s, ctx, camera) end
  if ctx.zoomed then return end
  draw_state(pl, s, ctx)
  local dlo, dhi = rect_of(s.points)
  local flo, fhi = self.zoomed_camera.frame:get_bounds()
  local dw, dh, fw, fh = dhi[1] - dlo[1], dhi[2] - dlo[2], fhi[1] - flo[1], fhi[2] - flo[2]
  if min(dw, dh, fw, fh) <= 1e-9 then return end
  local sx, sy = dw / fw, dh / fh
  local fc, dc = (flo + fhi) / 2, (dlo + dhi) / 2
  local inner = {}
  for k, v in pairs(ctx) do inner[k] = v end
  inner.zoomed = true
  pl:push()
  pl:clip(dlo[1], dlo[2], dhi[1], dhi[2])
  pl:translate(dc[1], dc[2], 0)
  -- Strokes and dots grow by the mean magnification, like manim's
  -- magnified pixels.
  pl:scale(sx, sy, sqrt(sx * sy))
  pl:translate(-fc[1], -fc[2], 0)
  local ok, err = pcall(self._draw_states, self, pl, inner, camera)
  pl:pop()
  if not ok then error(err, 0) end
end

I.ZoomedScene = ZoomedScene
