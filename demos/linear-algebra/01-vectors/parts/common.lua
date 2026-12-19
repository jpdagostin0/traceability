-- Helpers the parts share: the chapter's pi creatures (Physicist,
-- ComputerScientist, Mathematician), the house the CS student prices, a
-- fixed pseudo-random sequence, an orthographic 3D view for the scenes the
-- video shows in 3D, and drawing a mobject under the others.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

C.VEC = function(name) return '\\vec{\\textbf{' .. name .. '}}' end

--- chapter1.py's Physicist (pink), ComputerScientist (purple, facing left)
--- and manim's Mathematician (grey).
function C.Physicist() return m.PiCreature({ color = m.PINK }) end
function C.ComputerScientist() return m.PiCreature({ color = m.PURPLE_E, flip = true }) end
function C.Mathematician() return m.PiCreature({ color = m.GREY }) end

--- The "house" SVG: a filled house shape (body, roof, chimney, door).
function C.House()
  local body = m.Polygon({ -1, -1, 0 }, { 1, -1, 0 }, { 1, 0.3, 0 }, { -1, 0.3, 0 })
  local roof = m.Polygon({ -1.3, 0.3, 0 }, { 0, 1.4, 0 }, { 1.3, 0.3, 0 })
  local chimney = m.Polygon({ 0.55, 0.75, 0 }, { 0.85, 0.75, 0 }, { 0.85, 1.25, 0 }, { 0.55, 1.25, 0 })
  local house = m.VGroup(chimney, body, roof)
  house:set_stroke(nil, 0)
  house:set_fill(m.BLUE_C, 1)
  local door = m.Rectangle({ width = 0.45, height = 0.8 }):move_to({ 0, -0.6, 0 })
  door:set_stroke(nil, 0)
  door:set_fill(m.BLACK, 1)
  house:add(door)
  return house
end

--- A fixed sequence standing in for Python's `random.uniform` (a linear
--- congruential generator, so every load draws the same vectors).
function C.random(seed)
  local state = seed or 1
  return function(a, b)
    state = (state * 1103515245 + 12345) % 2147483648
    return a + (b - a) * state / 2147483648
  end
end

local PALETTE = { m.BLUE, m.TEAL, m.GREEN, m.YELLOW, m.GOLD, m.RED, m.MAROON, m.PURPLE, m.PINK }

--- manim's `random_color`, drawn from `rand`.
function C.random_color(rand)
  return PALETTE[math.floor(rand(1, #PALETTE + 1 - 1e-9))]
end

--- An orthographic view of 3D space from azimuth 20 deg, elevation 25 deg:
--- `C.project(x, y, z)` is the point on screen (x toward the viewer and
--- left, y right, z up).
local AZ, EL = math.rad(20), math.rad(25)
function C.project(x, y, z)
  local sa, ca, se, ce = math.sin(AZ), math.cos(AZ), math.sin(EL), math.cos(EL)
  return m.vec(-sa * x + ca * y, -ca * se * x - sa * se * y + ce * z, 0)
end

--- Adds `mob` under everything already on screen.
function C.add_to_back(scene, mob)
  scene:remove(mob)
  table.insert(scene.mobjects, 1, mob)
  scene:_checkpoint()
end

--- Fades `mob` to invisible or back (2016 manim kept faded mobjects).
function C.fade_to(mob, opacity)
  return m.ApplyMethod(mob, function(c) c:set_opacity(opacity) end)
end

return C
