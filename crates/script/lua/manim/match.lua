-- Mobject:match_x / match_y / match_z / match_color (manim's mobject.py):
-- line a mobject up with another on one axis, or take its colour.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local Mobject = I.Mobject

local function coord(target, dim)
  if I.is_mobject(target) then return target:get_center()[dim] end
  return I.tovec(target)[dim]
end

--- Moves so its centre's x matches `target`'s (a mobject or point).
function Mobject:match_x(target)
  local v = I.vec(coord(target, 1) - self:get_center()[1], 0, 0)
  return self:shift(v)
end

--- Moves so its centre's y matches `target`'s.
function Mobject:match_y(target)
  local v = I.vec(0, coord(target, 2) - self:get_center()[2], 0)
  return self:shift(v)
end

--- Moves so its centre's z matches `target`'s.
function Mobject:match_z(target)
  local v = I.vec(0, 0, coord(target, 3) - self:get_center()[3])
  return self:shift(v)
end

--- Takes `other`'s colour (its first leaf's stroke or fill colour).
function Mobject:match_color(other)
  local leaf = other:family_leaves()[1]
  if not leaf then return self end
  local c = (leaf.kind == 'text' or (leaf.fill_opacity or 0) > 0) and leaf.fill_color or leaf.stroke_color
  if c then self:set_color(c) end
  return self
end
