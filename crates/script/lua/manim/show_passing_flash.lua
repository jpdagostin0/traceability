-- Passing flashes: a short bright stretch of a path runs along it once
-- (manim's ShowPassingFlash / VShowPassingFlash, and FlashAround, the
-- flash around a surrounding rectangle).

local shared = require 'manim.shared'
local M = shared.M

local SAMPLES = 48

--- Draws only a moving stretch of `mob`'s path, `time_width` (0.1) of its
--- length long, from its start to past its end; the mobject is gone after.
--- `opts` takes the animation's `run_time`/`rate_func` (smooth) and a
--- `color`/`stroke_width` for the flash (default: the path's own).
function M.ShowPassingFlash(mob, opts)
  opts = opts or {}
  local tw = opts.time_width or 0.1
  local src = mob:copy()
  local leaf = mob:family_leaves()[1]
  local color = opts.color or (leaf and leaf.stroke_color) or M.YELLOW
  local width = opts.stroke_width or (leaf and leaf.stroke_width) or 4
  local fixed = leaf and leaf.fixed_in_frame
  local function flash(c, alpha)
    -- The stretch [lo, hi] moves from [-tw, 0] to [1, 1 + tw].
    local hi = alpha * (1 + tw)
    local lo = math.max(0, hi - tw)
    hi = math.min(1, hi)
    local pts = {}
    if hi > lo then
      for i = 0, SAMPLES do pts[#pts + 1] = src:point_from_proportion(lo + (hi - lo) * i / SAMPLES) end
    else
      local p = src:point_from_proportion(math.min(1, lo))
      pts = { p, p }
    end
    c:become(M.VMobject(pts, {
      color = color, stroke_width = width, stroke_opacity = hi > lo and 1 or 0, fill_opacity = 0,
    }))
    if fixed then c:fix_in_frame() end
  end
  local shown = M.VMobject({ src:point_from_proportion(0), src:point_from_proportion(0) },
    { color = color, stroke_width = width, stroke_opacity = 0 })
  if fixed then shown:fix_in_frame() end
  local a = M.UpdateFromAlphaFunc(shown, flash, opts)
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end
M.VShowPassingFlash = M.ShowPassingFlash

--- A flash running once around `mob`: a `SurroundingRectangle` (`buff`,
--- 0.25 by default) traced by `ShowPassingFlash` with `time_width` 1,
--- `color` YELLOW, `stroke_width` 4, `run_time` 1.
function M.FlashAround(mob, opts)
  opts = opts or {}
  local rect = M.SurroundingRectangle(mob, { buff = opts.buff or 0.25 })
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  o.time_width = opts.time_width or 1
  o.color = opts.color or M.YELLOW
  o.stroke_width = opts.stroke_width or 4
  local leaf = mob:family_leaves()[1]
  if leaf and leaf.fixed_in_frame then rect:fix_in_frame() end
  return M.ShowPassingFlash(rect, o)
end
