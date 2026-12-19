-- Title: a line of text at the top of the frame with a rule under it
-- (manim's Title).

local shared = require 'manim.shared'
local M = shared.M

--- `M.TexText(...)` moved to the top edge with an underline
--- `underline_width` long (the frame width minus 2; `include_underline =
--- false` drops it). Options come last, as a table. The words are
--- `title.words`, the rule `title.underline`.
function M.Title(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  local words = M.TexText(unpack(args))
  if opts.scale_factor then words:scale(opts.scale_factor) end
  local title = M.VGroup(words)
  title.words = words
  if opts.include_underline ~= false then
    local underline = M.Line(M.LEFT, M.RIGHT, { color = opts.underline_color or M.WHITE, stroke_width = 2 })
    underline:next_to(words, M.DOWN, opts.underline_buff or M.MED_SMALL_BUFF)
    if opts.match_underline_width_to_text then
      underline:match_width(words)
    else
      underline:set_width(opts.underline_width or (M.FRAME_WIDTH - 2))
    end
    underline:set_x(words:get_x())
    title:add(underline)
    title.underline = underline
  end
  title:to_edge(M.UP)
  return title
end
