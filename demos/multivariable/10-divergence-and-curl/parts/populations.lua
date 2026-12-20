-- ShowTwoPopulations' helpers: fox and rabbit stand-ins (the original's
-- SVG drawings), the predator-prey field and population trajectories.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local P = {}

P.TOTAL = 80
P.START_FOXES = 40
P.START_RABBITS = 20
P.ANIMAL_HEIGHT = 0.5

--- A fox's head: an orange triangle pointing down with ears and eyes.
function P.fox(height)
  local h = height or P.ANIMAL_HEIGHT
  local head = m.Polygon(m.vec(-0.5, 0.25, 0), m.vec(0.5, 0.25, 0), m.vec(0, -0.5, 0),
    { stroke_width = 0, fill_color = D.FOX_COLOR, fill_opacity = 1 })
  local ear_l = m.Polygon(m.vec(-0.5, 0.25, 0), m.vec(-0.15, 0.25, 0), m.vec(-0.4, 0.55, 0),
    { stroke_width = 0, fill_color = D.FOX_COLOR, fill_opacity = 1 })
  local ear_r = ear_l:copy():flip(m.UP, { about_point = m.ORIGIN })
  local snout = m.Polygon(m.vec(-0.12, -0.3, 0), m.vec(0.12, -0.3, 0), m.vec(0, -0.5, 0),
    { stroke_width = 0, fill_color = m.WHITE, fill_opacity = 1 })
  local fox = m.VGroup(ear_l, ear_r, head, snout)
  fox:set_height(h)
  return fox
end

--- A rabbit's head: a pale disc with two long ears.
function P.rabbit(height)
  local h = height or P.ANIMAL_HEIGHT
  local head = m.Circle({ radius = 0.3, stroke_width = 0, fill_color = D.RABBIT_COLOR, fill_opacity = 1 })
  local ear_l = m.Ellipse({ width = 0.18, height = 0.6, stroke_width = 0, fill_color = D.RABBIT_COLOR, fill_opacity = 1 })
  ear_l:move_to(m.vec(-0.12, 0.5, 0))
  local ear_r = ear_l:copy():move_to(m.vec(0.12, 0.5, 0))
  local rabbit = m.VGroup(ear_l, ear_r, head)
  rabbit:set_height(h)
  return rabbit
end

--- preditor_prey_vector_field: Lotka-Volterra, rotated one degree.
function P.field(p)
  local x, y = p[1], p[2]
  local u, v = 0.05 * (30 * x - x * y), 0.05 * (x * y - 30 * y)
  local c, s = math.cos(math.pi / 180), math.sin(math.pi / 180)
  return m.vec(c * u - s * v, s * u + c * v, 0)
end

--- Animals scattered at random over the frame (get_animal's shifts).
function P.scatter(make, n, seed)
  local s = seed
  local function uniform()
    s = (s * 16807) % 2147483647
    return (s - 1) / 2147483646
  end
  local g = m.VGroup()
  for _ = 1, n do
    local a = make()
    a:shift(m.vec((2 * uniform() - 1) * (m.FRAME_WIDTH / 2 - 2), (2 * uniform() - 1) * (m.FRAME_HEIGHT / 2 - 2), 0))
    g:add(a)
  end
  return g
end

return P
