-- manim's frame rectangles (manimlib/mobject/frame.py): a 16:9 screen
-- outline, and a rectangle filling the whole frame. Plus `Screen`, a screen
-- with something in it (3b1b's screens show a clip of another video).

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

--- A title card naming a video, laid out for a 4-unit-high screen: a play
--- icon over `title` over `subtitle` (smaller, GREY_B).
local function title_card(opts)
  local color = opts.title_color or M.WHITE
  local lines = M.VGroup()
  lines:add(M.VideoIcon({ width = 1.1, color = opts.icon_color or M.GREY_B }))
  if opts.title then lines:add(M.TexText(opts.title, { color = color })) end
  if opts.subtitle then lines:add(M.TexText(opts.subtitle, { font_size = 36, color = M.GREY_B })) end
  lines:arrange(M.DOWN, 0.25)
  return lines
end

--- A ScreenRectangle (`opts.height` 4, `opts.aspect_ratio` 16:9, black
--- backing, `opts.color` WHITE outline) with what the video shows there, so
--- it is not an empty frame. `opts.content` is a mobject, or a function
--- returning one (built at the default 4-unit height), scaled to fit inside
--- `opts.buff` (0.2) of the outline and centred: draw a thumbnail of the
--- referenced scene with the library (a graph, a formula). Without content,
--- a title card naming the referenced video stands in for its thumbnail:
--- a play icon, `opts.title`, `opts.subtitle`. Returns a group (outline
--- with backing, content); fields `frame` and `content`.
function M.Screen(opts)
  opts = opts or {}
  local height = opts.height or 4
  local frame = M.ScreenRectangle({
    height = height, aspect_ratio = opts.aspect_ratio, color = opts.color or M.WHITE,
    stroke_width = opts.stroke_width, fill_color = opts.fill_color or M.BLACK,
    fill_opacity = opts.fill_opacity or 1,
  })
  local content = opts.content
  if type(content) == 'function' then content = content() end
  if not content then content = title_card(opts) end
  -- Built for a 4-unit screen: scale with the screen, then fit inside.
  content:scale(height / 4)
  local buff = (opts.buff or 0.2) * height / 4
  local max_w, max_h = frame:get_width() - 2 * buff, frame:get_height() - 2 * buff
  local w, h = content:get_width(), content:get_height()
  local shrink = math.min(1, w > 0 and max_w / w or 1, h > 0 and max_h / h or 1)
  if shrink < 1 then content:scale(shrink) end
  content:move_to(frame)
  local screen = M.VGroup(frame, content)
  screen.frame, screen.content = frame, content
  return screen
end
