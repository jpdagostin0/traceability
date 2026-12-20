-- RightHand: manim draws the SVG "RightHandOutline"; the port draws a hand
-- in the same pose instead: index finger along (-1.75, 0.5), middle finger
-- along (-1.4, -0.7), thumb straight up, ring and little finger curled, wrist
-- to the right. The outline is the union of finger capsules and the palm,
-- worked out once and stored as points.
--
-- A copy of linear-algebra/06's parts/hand.lua (chapter8.py's
-- CrossProductRightHandRule reuses chapter 5's RightHandRule).
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local OUTLINE = {
  { 2.100, -0.750 }, { 1.542, -0.801 }, { 1.520, -0.855 }, { 1.461, -0.916 }, { 0.973, -1.236 },
  { 0.888, -1.250 }, { 0.573, -1.230 }, { 0.539, -1.258 }, { 0.449, -1.295 }, { 0.351, -1.295 },
  { 0.261, -1.258 }, { 0.207, -1.207 }, { 0.050, -1.194 }, { -0.018, -1.161 }, { -0.051, -1.130 },
  { -0.157, -1.109 }, { -0.206, -1.083 }, { -0.248, -1.048 }, { -0.309, -0.957 }, { -0.330, -0.850 },
  { -0.316, -0.768 }, { -1.181, -1.196 }, { -1.263, -1.202 }, { -1.340, -1.176 }, { -1.374, -1.152 },
  { -1.424, -1.087 }, { -1.446, -1.008 }, { -1.436, -0.927 }, { -1.395, -0.856 }, { -1.330, -0.805 },
  { -0.304, -0.292 }, { -0.266, -0.050 }, { -1.590, 0.329 }, { -1.629, 0.344 }, { -1.693, 0.395 },
  { -1.716, 0.429 }, { -1.741, 0.507 }, { -1.735, 0.588 }, { -1.697, 0.661 }, { -1.635, 0.714 },
  { -1.597, 0.731 }, { -1.515, 0.740 }, { -0.200, 0.368 }, { -0.173, 0.450 }, { -0.127, 0.505 },
  { 0.009, 0.564 }, { -0.190, 1.548 }, { -0.172, 1.640 }, { -0.121, 1.718 }, { -0.044, 1.771 },
  { 0.001, 1.785 }, { 0.095, 1.786 }, { 0.182, 1.751 }, { 0.218, 1.721 }, { 0.271, 1.644 },
  { 0.467, 0.717 }, { 0.577, 0.749 }, { 0.659, 0.741 }, { 1.345, 0.526 }, { 1.427, 0.443 },
  { 1.455, 0.300 }, { 2.100, 0.300 },
}

-- Creases: the curled fingers' tips against the palm, the gap between them,
-- and the thumb's base.
local INLINES = {
  { { -0.25, -0.62 }, { 0.15, -0.72 }, { 0.6, -0.95 }, { 0.95, -1.05 } },
  { { 0.12, -0.78 }, { 0.2, -1.05 } },
  { { 0.45, 0.25 }, { 0.75, 0.05 }, { 0.95, -0.25 } },
}

local function path(points, opts)
  local pts = {}
  for i, p in ipairs(points) do pts[i] = m.vec(p[1], p[2], 0) end
  return m.VMobject(pts, opts)
end

--- A right hand (`flip`: left hand, mirrored about the y axis) with
--- `.outline` (white, stroke 5) and `.inlines` (GREY_D, stroke 3), as manim's
--- RightHand. Drawn in place: fingers start at the origin, like the vectors.
return function(flip)
  local outline = path(OUTLINE, { color = m.WHITE, stroke_width = 5 })
  local inlines = m.VGroup()
  for _, line in ipairs(INLINES) do
    inlines:add(path(line, { color = m.GREY_D, stroke_width = 3 }))
  end
  local hand = m.VGroup(outline, inlines)
  if flip then hand:flip(m.UP, { about_point = m.ORIGIN }) end
  hand.outline, hand.inlines = outline, inlines
  return hand
end
