-- Vectors with arithmetic operators, directions and frame constants.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, min, PI, TAU = math.sqrt, math.min, math.pi, 2 * math.pi

local Vec = {}
Vec.__index = Vec

--- A 3-vector supporting + - * / and unary minus.
local function vec(x, y, z)
  return setmetatable({ x or 0, y or 0, z or 0 }, Vec)
end
M.vec = vec

local function tovec(v)
  if type(v) == 'number' then return vec(v, v, v) end
  return vec(v[1], v[2], v[3])
end
M.tovec = tovec

Vec.__add = function(a, b) a, b = tovec(a), tovec(b) return vec(a[1] + b[1], a[2] + b[2], a[3] + b[3]) end
Vec.__sub = function(a, b) a, b = tovec(a), tovec(b) return vec(a[1] - b[1], a[2] - b[2], a[3] - b[3]) end
Vec.__mul = function(a, b)
  if type(a) == 'number' then a, b = b, a end
  if type(b) == 'number' then return vec(a[1] * b, a[2] * b, a[3] * b) end
  return vec(a[1] * b[1], a[2] * b[2], a[3] * b[3])
end
Vec.__div = function(a, s) return vec(a[1] / s, a[2] / s, a[3] / s) end
Vec.__unm = function(a) return vec(-a[1], -a[2], -a[3]) end
Vec.__eq = function(a, b) return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] end
Vec.__tostring = function(a) return string.format('(%g, %g, %g)', a[1], a[2], a[3]) end

local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + (a[3] or 0) * (b[3] or 0) end
local function cross(a, b)
  return vec(a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1])
end
local function norm(a) return sqrt(dot(a, a)) end
local function normalize(a)
  local n = norm(a)
  if n == 0 then return vec(0, 0, 0) end
  return vec(a[1] / n, a[2] / n, (a[3] or 0) / n)
end
M.dot, M.cross, M.norm, M.normalize = dot, cross, norm, normalize

M.ORIGIN = vec(0, 0, 0)
M.UP, M.DOWN = vec(0, 1, 0), vec(0, -1, 0)
M.RIGHT, M.LEFT = vec(1, 0, 0), vec(-1, 0, 0)
M.OUT, M.IN = vec(0, 0, 1), vec(0, 0, -1)
M.UL, M.UR, M.DL, M.DR = M.UP + M.LEFT, M.UP + M.RIGHT, M.DOWN + M.LEFT, M.DOWN + M.RIGHT
M.X_AXIS, M.Y_AXIS, M.Z_AXIS = M.RIGHT, M.UP, M.OUT

M.FRAME_HEIGHT = 8
M.FRAME_WIDTH = 8 * 16 / 9
M.FRAME_X_RADIUS, M.FRAME_Y_RADIUS = M.FRAME_WIDTH / 2, M.FRAME_HEIGHT / 2
-- Half the width and height of the newest scene's frame: what `to_edge` and `to_corner` place against.
I.frame_radii = { M.FRAME_X_RADIUS, M.FRAME_Y_RADIUS }
M.SMALL_BUFF, M.MED_SMALL_BUFF, M.MED_LARGE_BUFF, M.LARGE_BUFF = 0.1, 0.25, 0.5, 1
M.DEFAULT_MOBJECT_TO_EDGE_BUFF, M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF = 0.5, 0.25
M.DEFAULT_STROKE_WIDTH = 4
M.DEGREES = PI / 180
M.PI, M.TAU = PI, TAU

--- World units per unit of manim's stroke width.
local STROKE_UNIT = 0.01
--- World units per em per point of font size: font size 48 is 2/3 of a unit.
local FONT_UNIT = 1 / 72

I.FONT_UNIT, I.STROKE_UNIT, I.cross, I.dot, I.norm, I.normalize = FONT_UNIT, STROKE_UNIT, cross, dot, norm, normalize
I.tovec, I.vec = tovec, vec

--- A 3x3 table of rows from a 2x2 / 3x3 table of rows or a `mat` Matrix.
function M.matrix3(m)
  local rows = m
  if type(m) == 'userdata' then rows = m:totable() end
  local out = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  for i = 1, min(3, #rows) do
    for j = 1, min(3, #rows[i]) do out[i][j] = rows[i][j] end
  end
  return out
end
