-- ZoomedScene: a 2D scene with a zoomed camera, whose frame marks a region
-- that a display rectangle shows magnified (manim's ZoomedScene), plus
-- further camera/display pairs from `add_zoomed_camera` (an extension).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, min, max = math.sqrt, math.min, math.max
local vec = I.vec
local draw_state = I.draw_state

local ZoomedScene = setmetatable({}, { __index = I.Scene })
ZoomedScene.__index = ZoomedScene

--- Options a zoomed camera takes, from its own options or the scene's.
local CAMERA_OPTS = {
  'zoom_factor', 'zoomed_display_height', 'zoomed_display_width', 'zoomed_display_center',
  'zoomed_display_corner', 'zoomed_display_corner_buff', 'zoomed_camera_frame_starting_position',
  'image_frame_stroke_width', 'zoomed_camera_config',
}

--- Builds a camera (`{ frame = rectangle }`) and its display for scene `s`.
--- Each display's backing gets its own role, so drawing finds its camera
--- from any state of it (roles are copied by snapshots and animations).
local function new_camera(s, opts)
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
  local n = #s.zoomed_cameras + 1
  display.role = n == 1 and 'zoom_display' or ('zoom_display_' .. n)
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

  local camera = { frame = frame, magnify_strokes = camera_config.magnify_strokes ~= false }
  zoomed_display.camera = camera
  s.zoomed_cameras[n] = camera
  s._camera_of_role[display.role] = camera
  s._display_of[camera] = zoomed_display
  return camera, zoomed_display
end

--- A 2D scene with `scene.zoomed_camera.frame` (a rectangle in the scene
--- marking the zoomed region) and `scene.zoomed_display` (where it shows
--- magnified, with `display_frame` as its border). Options follow manim:
--- `zoom_factor` (0.15, frame size over display size),
--- `zoomed_display_height`/`zoomed_display_width` (3), `zoomed_display_center`
--- or `zoomed_display_corner` (UR) with `zoomed_display_corner_buff`,
--- `zoomed_camera_frame_starting_position` (ORIGIN),
--- `image_frame_stroke_width` (3) and
--- `zoomed_camera_config = { default_frame_stroke_width = 2 }`;
--- `zoomed_camera_config.magnify_strokes = false` keeps strokes as wide in
--- the display as in the scene (2017 manim's zoomed camera).
function M.ZoomedScene(opts)
  opts = opts or {}
  local s = setmetatable(M.Scene(opts), ZoomedScene)
  s.zoomed_cameras, s._camera_of_role, s._display_of = {}, {}, {}
  s._camera_opts = {}
  for _, key in ipairs(CAMERA_OPTS) do s._camera_opts[key] = opts[key] end
  s.zoomed_camera, s.zoomed_display = new_camera(s, opts)
  s.zoom_factor = opts.zoom_factor or 0.15
  s.zoom_activated = false
  return s
end

--- Adds another zoomed camera and returns it with its display (an
--- extension: manim's ZoomedScene has one). Takes the zoomed-camera options
--- of `m.ZoomedScene`, each defaulting to the scene's. Pass the camera as
--- `camera` to `activate_zooming`, `get_zoom_in_animation`,
--- `get_zoomed_display_pop_out_animation` and `get_zoom_factor`.
function ZoomedScene:add_zoomed_camera(opts)
  local merged = {}
  for _, key in ipairs(CAMERA_OPTS) do merged[key] = self._camera_opts[key] end
  for k, v in pairs(opts or {}) do merged[k] = v end
  return new_camera(self, merged)
end

--- The camera named by `opts.camera` (the scene's own by default), its
--- display, and the other options.
function ZoomedScene:_camera(opts)
  if type(opts) ~= 'table' then return self.zoomed_camera, self.zoomed_display, {} end
  local camera = opts.camera or self.zoomed_camera
  local display = self._display_of[camera]
  if not display then error('not a zoomed camera of this scene', 3) end
  local rest = {}
  for k, v in pairs(opts) do if k ~= 'camera' then rest[k] = v end end
  return camera, display, rest
end

--- Shows the zoomed display (and the frame) from now on. With `animate`
--- (`activate_zooming(true)` or `{ animate = true }`), the frame first
--- shrinks from the whole screen onto its region, then the display pops out.
--- `{ camera = c }` activates a camera from `add_zoomed_camera`.
function ZoomedScene:activate_zooming(opts)
  local animate = opts == true or (type(opts) == 'table' and opts.animate)
  local camera, display = self:_camera(opts)
  self.zoom_activated = true
  if animate then
    self:play(self:get_zoom_in_animation({ camera = camera }))
    self:play(self:get_zoomed_display_pop_out_animation({ camera = camera }))
  end
  return self:add_foreground_mobjects(camera.frame, display)
end

--- Hides the zoomed display and its frame again (manim's
--- `deactivate_zooming`, 2017's `disactivate_zooming`); `{ camera = c }` for
--- a camera from `add_zoomed_camera`.
function ZoomedScene:deactivate_zooming(opts)
  local camera, display = self:_camera(opts)
  self.zoom_activated = false
  return self:remove(camera.frame, display)
end
ZoomedScene.disactivate_zooming = ZoomedScene.deactivate_zooming

--- The frame shrinking from the whole screen to where it is (2 seconds).
function ZoomedScene:get_zoom_in_animation(opts)
  local camera, _, rest = self:_camera(opts)
  local frame = camera.frame
  frame:save_state()
  frame:stretch_to_fit_width(self.frame_width)
  frame:stretch_to_fit_height(self.frame_height)
  frame:center()
  frame:set_stroke(nil, 0)
  return M.Restore(frame, { run_time = rest.run_time or 2, rate_func = rest.rate_func })
end

--- The display growing out of the frame to where it is.
function ZoomedScene:get_zoomed_display_pop_out_animation(opts)
  local camera, display, rest = self:_camera(opts)
  display:save_state()
  display:replace(camera.frame, nil, true)
  return M.Restore(display, rest)
end

--- How many times smaller the frame is than the display (manim's
--- `get_zoom_factor`: frame height over display height), for the scene's
--- camera or `camera`.
function ZoomedScene:get_zoom_factor(camera)
  local c, display = self:_camera({ camera = camera })
  return c.frame:get_height() / display.display:get_height()
end

--- Leaves the mobject (its whole family) out of every zoomed camera's
--- display while it stays in the main view, as 2015's ZoomedScene left the
--- background plane out (`capture_mobjects_in_camera`). `hidden = false`
--- shows it there again.
function M.Mobject:hide_in_zoomed_cameras(hidden)
  local value = hidden ~= false or nil
  for _, leaf in ipairs(self:family_leaves()) do
    leaf.zoom_hidden = value
    I.touch(leaf)
  end
  return self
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

--- Draws a display's backing, then the scene inside its camera's frame
--- stretched onto the display and clipped to it. Magnified views leave out
--- every display and frame.
function ZoomedScene:_draw_one(pl, s, ctx, camera)
  if ctx.zoomed and (s.role == 'zoom_frame' or s.zoom_hidden) then return end
  local zoomed = s.role and self._camera_of_role[s.role]
  if not zoomed then return I.Scene._draw_one(self, pl, s, ctx, camera) end
  if ctx.zoomed then return end
  draw_state(pl, s, ctx)
  local dlo, dhi = rect_of(s.points)
  local flo, fhi = zoomed.frame:get_bounds()
  local dw, dh, fw, fh = dhi[1] - dlo[1], dhi[2] - dlo[2], fhi[1] - flo[1], fhi[2] - flo[2]
  if min(dw, dh, fw, fh) <= 1e-9 then return end
  local sx, sy = dw / fw, dh / fh
  local fc, dc = (flo + fhi) / 2, (dlo + dhi) / 2
  local inner = {}
  for k, v in pairs(ctx) do inner[k] = v end
  inner.zoomed = true
  -- Without `magnify_strokes`, strokes keep their width on screen, as in
  -- 2017 manim, whose zoomed camera drew in its own pixels.
  if not zoomed.magnify_strokes then inner.stroke_scale = (ctx.stroke_scale or 1) / sqrt(sx * sy) end
  pl:push()
  pl:clip(dlo[1], dlo[2], dhi[1], dhi[2])
  pl:translate(dc[1], dc[2], 0)
  -- Strokes and dots grow by the mean magnification, like manim's
  -- magnified pixels, unless the camera keeps stroke widths
  -- (`magnify_strokes = false`, as 2017's zoomed camera rendered at its own
  -- resolution).
  pl:scale(sx, sy, sqrt(sx * sy))
  pl:translate(-fc[1], -fc[2], 0)
  local ok, err = pcall(self._draw_states, self, pl, inner, camera)
  pl:pop()
  if not ok then error(err, 0) end
end

I.ZoomedScene = ZoomedScene
