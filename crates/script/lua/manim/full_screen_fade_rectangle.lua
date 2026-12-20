-- FullScreenFadeRectangle: a black veil over everything (manim's frame.py).

local shared = require 'manim.shared'
local M = shared.M

--- A black rectangle, `opts.fill_opacity` (0.7) and no stroke, covering the
--- frame `opts.scale` (3) times over: the reader's panes show more than
--- manim's frame, and a veil must cover all of it.
function M.FullScreenFadeRectangle(opts)
  opts = opts or {}
  local rect = M.FullScreenRectangle({ stroke_width = 0, fill_color = opts.fill_color or M.BLACK,
    fill_opacity = opts.fill_opacity or 0.7 })
  rect:set_stroke(nil, 0)
  rect:scale(opts.scale or 3)
  return rect
end
