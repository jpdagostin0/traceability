-- The scene time of the frame being drawn, for time-driven `always_redraw`
-- builders (manim updaters that read `self.time` or integrate `dt`).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I

--- The scene time of the frame being drawn, inside `always_redraw`
--- builders; `fallback` (nil) while the scene is being built.
function M.frame_time(fallback)
  local d = I.drawing
  if d and d.time then return d.time end
  return fallback
end
