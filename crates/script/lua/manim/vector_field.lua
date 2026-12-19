-- 3Blue1Brown's 2017-era VectorField (manimlib's mobject/vector_field.py):
-- a grid of arrows, one per sample point, shortened by `length_func` and
-- coloured by the field's magnitude.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local exp, max, min, floor = math.exp, math.max, math.min, math.floor
local vec, tovec = I.vec, I.tovec

M.DEFAULT_SCALAR_FIELD_COLORS = { M.BLUE_E, M.GREEN, M.YELLOW, M.RED }

--- The logistic sigmoid 1 / (1 + e^-x).
function M.sigmoid(x) return 1 / (1 + exp(-x)) end

--- A colour for `value` along `colors` spread over [min_value, max_value]
--- (manim's get_rgb_gradient_function), as 0xRRGGBB.
function M.color_by_magnitude(value, min_value, max_value, colors)
  colors = colors or M.DEFAULT_SCALAR_FIELD_COLORS
  local alpha = (value - min_value) / (max_value - min_value)
  alpha = max(0, min(1, alpha))
  if #colors == 1 then return colors[1] end
  local s = alpha * (#colors - 1)
  local k = min(floor(s), #colors - 2)
  return M.interpolate_color(colors[k + 1], colors[k + 2], s - k)
end

local VectorField = I.class('VectorField', M.Mobject)

--- A vector field of `func(point) -> vector` drawn as arrows at a grid of
--- points: `x_min`/`x_max`/`y_min`/`y_max` (the frame), `delta_x`/`delta_y`
--- (0.5), `length_func(norm)` (0.45 * sigmoid(norm)), colours by magnitude
--- through `colors` (BLUE_E, GREEN, YELLOW, RED) over `min_magnitude` (0)
--- to `max_magnitude` (2), `opacity`, and `vector_config` for each arrow
--- (stroke_width, tip_length). `z` lifts the grid (port extension, for
--- fields drawn on the floor of a 3D scene). Each arrow is a submobject.
function M.VectorField(func, opts)
  opts = opts or {}
  local x_min, x_max = opts.x_min or -M.FRAME_X_RADIUS, opts.x_max or M.FRAME_X_RADIUS
  local y_min, y_max = opts.y_min or -M.FRAME_Y_RADIUS, opts.y_max or M.FRAME_Y_RADIUS
  local dx, dy = opts.delta_x or 0.5, opts.delta_y or 0.5
  local self = M.VGroup()
  setmetatable(self, VectorField)
  self.func = func
  self.length_func = opts.length_func or function(norm) return 0.45 * M.sigmoid(norm) end
  self.colors = opts.colors or M.DEFAULT_SCALAR_FIELD_COLORS
  self.min_magnitude, self.max_magnitude = opts.min_magnitude or 0, opts.max_magnitude or 2
  self.opacity = opts.opacity or 1
  self.vector_config = opts.vector_config or {}
  self.z = opts.z or 0
  local eps = 1e-9
  local nx = floor((x_max - x_min) / dx + eps)
  local ny = floor((y_max - y_min) / dy + eps)
  for i = 0, nx do
    for j = 0, ny do
      local v = self:get_vector(vec(x_min + i * dx, y_min + j * dy, self.z))
      if v then self:add(v) end
    end
  end
  return self
end

--- The arrow at `point`: `func(point)` rescaled to `length_func(norm)`,
--- coloured by its norm (nil where the field vanishes).
function VectorField:get_vector(point)
  point = tovec(point)
  local out = tovec(self.func(point))
  local n = I.norm(out)
  local color = M.color_by_magnitude(n, self.min_magnitude, self.max_magnitude, self.colors)
  if n < 1e-9 then return nil end
  out = out * (self.length_func(n) / n)
  local cfg = {}
  for k, v in pairs(self.vector_config) do cfg[k] = v end
  cfg.buff, cfg.color = 0, color
  cfg.stroke_width = cfg.stroke_width or 3
  cfg.tip_length = cfg.tip_length or 0.12
  cfg.opacity = cfg.opacity or self.opacity
  local a = M.Arrow(point, point + vec(out[1], out[2], 0), cfg)
  a.field_point = point
  return a
end
