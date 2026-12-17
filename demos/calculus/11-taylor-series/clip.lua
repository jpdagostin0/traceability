-- Graphs clipped to a window, for curves that run off the axes.
--
-- Part of the Taylor series chapter. Adapted from 3Blue1Brown's Essence of
-- Calculus (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local clip = {}

--- The graph of `fn` over [x0, x1] on `axes`, cut where y leaves [ylo, yhi]:
--- a VGroup of paths, each ending on the window's edge where it leaves.
function clip.plot(axes, fn, x0, x1, ylo, yhi, opts)
  opts = opts or {}
  local samples = opts.samples or 160
  local group = m.VGroup()
  local current = nil
  local function finish()
    if current and #current >= 2 then group:add(m.VMobject(current, opts)) end
    current = nil
  end
  local px, py
  for i = 0, samples do
    local x = x0 + (x1 - x0) * i / samples
    local y = fn(x)
    local inside = y == y and y >= ylo and y <= yhi
    if inside then
      if not current then
        current = {}
        if py and py == py then
          -- Enter through the edge the previous sample was beyond.
          local edge = py > yhi and yhi or ylo
          local s = (edge - py) / (y - py)
          if s >= 0 and s <= 1 then current[1] = axes:c2p(px + (x - px) * s, edge) end
        end
      end
      current[#current + 1] = axes:c2p(x, y)
    elseif current then
      local edge = y > yhi and yhi or ylo
      local s = (edge - py) / (y - py)
      if y == y and s >= 0 and s <= 1 then current[#current + 1] = axes:c2p(px + (x - px) * s, edge) end
      finish()
    end
    px, py = x, y
  end
  finish()
  return group
end

return clip
