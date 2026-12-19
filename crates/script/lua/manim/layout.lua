-- Layout helpers of manim's Mobject that the 2017 scenes use: keeping a
-- mobject on screen, spacing out submobjects and adding to the back.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local abs = math.abs
local tovec = I.tovec
local Mobject = I.Mobject

--- Moves the mobject back inside the frame, `buff`
--- (DEFAULT_MOBJECT_TO_EDGE_BUFF) from any edge it sticks out of (manim's
--- `shift_onto_screen`).
function Mobject:shift_onto_screen(buff)
  buff = buff or M.DEFAULT_MOBJECT_TO_EDGE_BUFF
  for _, vect in ipairs({ M.UP, M.DOWN, M.LEFT, M.RIGHT }) do
    local d = tovec(vect)
    local dim = abs(d[1]) > 0 and 1 or 2
    local edge = self:get_critical_point(d)
    if edge[dim] * d[dim] > I.frame_radii[dim] - buff then self:to_edge(d, buff) end
  end
  return self
end

--- Scales the submobjects' places about the centre by `factor` (1.5),
--- keeping each one's size (manim's `space_out_submobjects`).
function Mobject:space_out_submobjects(factor)
  factor = factor or 1.5
  local center = self:get_center()
  self:scale(factor, { about_point = center })
  for _, sub in ipairs(self.submobjects) do sub:scale(1 / factor) end
  return self
end

--- Puts `...` first among the submobjects (drawn underneath the rest).
function Mobject:add_to_back(...)
  local front = { ... }
  for _, m in ipairs(self.submobjects) do front[#front + 1] = m end
  self.submobjects = front
  return self
end
