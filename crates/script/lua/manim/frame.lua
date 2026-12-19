-- manim's frame rectangles (manimlib/mobject/frame.py): a 16:9 screen
-- outline, and a rectangle filling the whole frame.

local shared = require 'manim.shared'
local M = shared.M

--- A rectangle of `opts.aspect_ratio` (16:9) and `opts.height` (4), the
--- outline 3b1b uses for "a video goes here"; other Rectangle options apply.
function M.ScreenRectangle(opts)
  opts = opts or {}
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  local height = opts.height or 4
  o.height = height
  o.width = height * (opts.aspect_ratio or 16 / 9)
  o.stroke_width = opts.stroke_width or 2
  o.aspect_ratio = nil
  return M.Rectangle(o)
end

--- A rectangle covering the whole frame (FRAME_WIDTH by FRAME_HEIGHT).
function M.FullScreenRectangle(opts)
  opts = opts or {}
  local o = {}
  for k, v in pairs(opts) do o[k] = v end
  o.height = M.FRAME_HEIGHT
  o.aspect_ratio = M.FRAME_WIDTH / M.FRAME_HEIGHT
  return M.ScreenRectangle(o)
end
