-- Small marks and number animations from manimlib missing elsewhere:
-- Cross, Underline, FlashAround, ShowIncreasingSubsets,
-- ChangeDecimalToValue, and the frame time for time-driven redraws.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, min, max = math.floor, math.min, math.max

--- Two red strokes across `mob`'s bounding box (manim's Cross):
--- `stroke_color` (RED), `stroke_width` (6).
function M.Cross(mob, opts)
  opts = opts or {}
  local style = { color = opts.stroke_color or opts.color or M.RED, stroke_width = opts.stroke_width or 6 }
  local cross = M.VGroup(
    M.Line(mob:get_corner(M.UL), mob:get_corner(M.DR), style),
    M.Line(mob:get_corner(M.DL), mob:get_corner(M.UR), style))
  return cross
end

--- A line under `mob`, `buff` (SMALL_BUFF) below it (manim's Underline).
function M.Underline(mob, opts)
  opts = opts or {}
  local buff = opts.buff or M.SMALL_BUFF
  local y = mob:get_bottom()[2] - buff
  return M.Line(I.vec(mob:get_left()[1], y, 0), I.vec(mob:get_right()[1], y, 0),
    { color = opts.color or M.WHITE, stroke_width = opts.stroke_width or 4 })
end

--- A flash running once around a rectangle about `mob` (manim's
--- FlashAround): `color` (YELLOW), `stroke_width` (4), `buff`
--- (SMALL_BUFF), `time_width` (1), `run_time` (1).
function M.FlashAround(mob, opts)
  opts = opts or {}
  local rect = M.SurroundingRectangle(mob, { buff = opts.buff or M.SMALL_BUFF,
    color = opts.color or M.YELLOW, stroke_width = opts.stroke_width or 4 })
  return M.ShowPassingFlash(rect, { time_width = opts.time_width or 1, run_time = opts.run_time or 1,
    rate_func = opts.rate_func })
end

--- Shows the submobjects of `mob` one more at a time (manim's
--- ShowIncreasingSubsets; rate linear).
function M.ShowIncreasingSubsets(mob, opts)
  opts = opts or {}
  if opts.rate_func == nil then opts.rate_func = M.linear end
  return M.UpdateFromAlphaFunc(mob, function(c, alpha)
    local subs = c.submobjects
    local shown = floor(alpha * #subs + 1e-9)
    for i, sub in ipairs(subs) do
      if i > shown then sub:set_opacity(0) end
    end
  end, opts)
end

--- Counts a DecimalNumber `dec` to `value` (manim's ChangeDecimalToValue),
--- keeping its `num_decimal_places` (opts, or the decimal's own, 2), colour
--- and left edge (`opts.edge`, LEFT; nil keeps the centre).
function M.ChangeDecimalToValue(dec, value, opts)
  opts = opts or {}
  local start = dec.value or 0
  local places = opts.num_decimal_places or dec.num_decimal_places or 2
  local edge = opts.edge
  local a = M.UpdateFromAlphaFunc(dec, function(c, alpha)
    local v = start + (value - start) * alpha
    local new = M.DecimalNumber(v, { num_decimal_places = places, font_size = dec.font_size })
    new:set_height(c:get_height() > 0 and c:get_height() or new:get_height())
    new:set_color(c:get_color())
    if edge then new:move_to(c:get_critical_point(edge), edge) else new:move_to(c) end
    c:become(new)
    c.value = v
  end, opts)
  dec.value = value
  return a
end

--- The scene time of the frame being drawn, inside `always_redraw`
--- builders (manim updaters reading `self.time`); `fallback` (nil) while the
--- scene is being built.
function M.frame_time(fallback)
  local d = I.drawing
  if d and d.time then return d.time end
  return fallback
end
