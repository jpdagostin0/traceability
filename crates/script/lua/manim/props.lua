-- Stand-ins for 3Blue1Brown's props the port draws simply: titled cards
-- for images (portraits, photos) it cannot show.

local shared = require 'manim.shared'
local M = shared.M

--- A titled card standing in for an image the port cannot show (manim's
--- ImageMobject of a file): a framed rectangle (`opts.height` 2,
--- `opts.aspect` width over height, 0.8) with `title` in it (the file name by
--- default, `opts.caption` a smaller line under it), `opts.color` (GREY_B).
function M.ImageMobject(title, opts)
  opts = opts or {}
  local h = opts.height or 2
  local color = opts.color or M.GREY_B
  local frame = M.Rectangle({ width = h * (opts.aspect or 0.8), height = h, color = color,
    stroke_width = 2, fill_color = M.GREY_E, fill_opacity = 1 })
  local label = M.TexText((title:gsub('_', ' ')))
  local lines = M.VGroup(label)
  if opts.caption then lines:add(M.TexText(opts.caption):scale(0.7)) end
  lines:arrange(M.DOWN, M.SMALL_BUFF)
  lines:set_color(color)
  local max_w = frame:get_width() * 0.85
  if lines:get_width() > max_w then lines:set_width(max_w) end
  lines:move_to(frame)
  local card = M.VGroup(frame, lines)
  card.frame, card.label = frame, lines
  return card
end
