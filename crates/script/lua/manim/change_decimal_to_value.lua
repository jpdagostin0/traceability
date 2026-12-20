-- ChangeDecimalToValue: a DecimalNumber counting to a value (manim's
-- numbers.py animation).

local shared = require 'manim.shared'
local M = shared.M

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
