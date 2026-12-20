-- FlashAround and FlashUnder: a yellow outline (or underline) lit by a
-- passing flash (manim's indication.py), and VShowPassingFlash.

local shared = require 'manim.shared'
local M = shared.M

M.VShowPassingFlash = M.ShowPassingFlash

local function flash(path, opts)
  local o = {}
  for k, v in pairs(opts or {}) do o[k] = v end
  o.time_width = o.time_width or 1
  o.run_time = o.run_time or 1
  return M.ShowPassingFlash(path, o)
end

--- A flash passing once around `mob` (a rectangle `opts.buff` (0.1) out,
--- `opts.color` YELLOW, `opts.stroke_width` 4, `time_width` 1, 1 s).
function M.FlashAround(mob, opts)
  opts = opts or {}
  local rect = M.SurroundingRectangle(mob, { buff = opts.buff or M.SMALL_BUFF,
    color = opts.color or M.YELLOW, stroke_width = opts.stroke_width or 4 })
  return flash(rect, opts)
end

--- A flash passing along a line just under `mob` (manim's FlashUnder).
function M.FlashUnder(mob, opts)
  opts = opts or {}
  local buff = opts.buff or M.SMALL_BUFF
  local lo, hi = mob:get_bounds()
  local y = lo[2] - buff
  local line = M.Line({ lo[1], y, 0 }, { hi[1], y, 0 }, { color = opts.color or M.YELLOW,
    stroke_width = opts.stroke_width or 4 })
  return flash(line, opts)
end
