-- Helpers shared by the linear transformation scene: the grids, the basis
-- vectors and TeX on a dark backing.
--
-- Adapted from 3Blue1Brown's Essence of Linear Algebra (github.com/3b1b/videos,
-- by Grant Sanderson). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local lt = {}

local RANGE = { -10, 10, 1 }

--- The fixed grid behind everything, faded.
function lt.background()
  local plane = m.NumberPlane({ x_range = RANGE, y_range = RANGE })
  plane:fade(0.8)
  return plane
end

--- The grid that moves: blue lines and white axes.
function lt.grid()
  return m.NumberPlane({ x_range = RANGE, y_range = RANGE })
end

--- i-hat (green) and j-hat (red) at the origin.
function lt.basis()
  return m.Vector({ 1, 0 }, { color = m.GREEN }), m.Vector({ 0, 1 }, { color = m.RED })
end

--- TeX on a dark backing so it reads over the grid.
function lt.boxed(mob)
  local back = m.BackgroundRectangle(mob, { buff = 0.12, fill_opacity = 0.85 })
  -- Drawn just before the text rather than under the grid.
  back:set_z_index(0)
  return m.VGroup(back, mob)
end

--- TeX pieces `{ tex, color? }` side by side on one backing (the typesetter
--- has no \color, so each colour is its own Tex).
function lt.row(parts, font_size)
  local group = m.VGroup()
  for _, part in ipairs(parts) do
    group:add(m.Tex(part[1], { color = part[2] or m.WHITE, font_size = font_size or 36 }))
  end
  group:arrange(m.RIGHT, 0.1)
  return lt.boxed(group)
end

return lt
