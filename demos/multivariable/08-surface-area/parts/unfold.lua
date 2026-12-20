-- UnfoldCircles' get_unwrapped_circle, shared with UnwrappedCircleLogic: a
-- disc drawn as thin concentric rings, each unrolling into a horizontal
-- segment of length 2 pi r as `unwrap_factor` goes from 0 to 1, so the disc
-- becomes a triangle of base 2 pi R and height R.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local U = {}

local TAU = 2 * math.pi
local cos, sin = math.cos, math.sin

U.CIRCLE_STYLE = { color = m.GREY_BROWN, stroke_width = 2 }
-- The rings drawn per disc (manim's dr = 0.01 of a unit radius gives 100;
-- half as many still read as a solid disc).
U.RINGS = 50
local SAMPLES = 24

--- Ring `k` of `U.RINGS` (radius k/U.RINGS of `radius`) of a disc centred
--- on `center`, unwrapped by `unwrap_factor`.
function U.get_ring(radius, k, unwrap_factor, center, style)
  style = style or U.CIRCLE_STYLE
  local c = m.tovec(center or m.ORIGIN)
  local r = radius * k / U.RINGS
  local r_factor = 1 + 3 * (r / radius)
  local alpha = math.min(math.max(unwrap_factor ^ r_factor, 0), 0.9999)
  local angle = TAU * (1 - alpha)
  local length = TAU * r
  local arc_radius = angle > 0 and length / angle or 0
  local pts = {}
  -- Arc from -90 degrees, centred so its lowest point is r below `center`.
  local ox, oy = c[1], c[2] - r + arc_radius
  for i = 0, SAMPLES do
    local a = -math.pi / 2 + angle * i / SAMPLES
    pts[#pts + 1] = { ox + arc_radius * cos(a), oy + arc_radius * sin(a), c[3] }
  end
  return m.VMobject(pts, { color = style.color, stroke_width = style.stroke_width })
end

--- The rings of a disc of `radius` centred on `center`, unwrapped by
--- `unwrap_factor` (manim's get_unwrapped_circle).
function U.get_unwrapped_circle(radius, unwrap_factor, center, style)
  local rings = m.VGroup()
  for k = 1, U.RINGS do rings:add(U.get_ring(radius, k, unwrap_factor, center, style)) end
  return rings
end

--- The index of the ring at proportion `prop` (get_submob_from_prop).
function U.ring_index(prop)
  return math.min(math.floor(prop * U.RINGS), U.RINGS - 1) + 1
end

--- UnwrappedCircleLogic.get_submob_from_prop.
function U.get_submob_from_prop(mob, prop)
  local n = #mob.submobjects
  return mob.submobjects[math.min(math.floor(prop * n), n - 1) + 1]
end

return U
