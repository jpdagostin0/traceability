-- Vector fields: a grid of arrows coloured by magnitude (manimlib's
-- VectorField, mobject/vector_field.py). The flow along a field is in
-- phase_flow.lua.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, sqrt, exp, min, max = math.floor, math.sqrt, math.exp, math.min, math.max
local vec, tovec = I.vec, I.tovec

--- manim's DEFAULT_SCALAR_FIELD_COLORS, slow to fast.
M.DEFAULT_SCALAR_FIELD_COLORS = { M.BLUE_E, M.GREEN, M.YELLOW, M.RED }

--- The logistic sigmoid 1 / (1 + e^-x).
function M.sigmoid(x) return 1 / (1 + exp(-x)) end

--- The colour of `value` on the gradient `colors` (DEFAULT_SCALAR_FIELD_COLORS)
--- spread over `min_value`..`max_value`, clamped (manim's
--- get_rgb_gradient_function), as 0xRRGGBB.
function M.color_by_magnitude(value, min_value, max_value, colors)
  colors = colors or M.DEFAULT_SCALAR_FIELD_COLORS
  if #colors == 1 then return colors[1] end
  local a = max_value > min_value and (value - min_value) / (max_value - min_value) or 0
  a = max(0, min(1, a)) * (#colors - 1)
  local k = min(floor(a), #colors - 2)
  return M.interpolate_color(colors[k + 1], colors[k + 2], a - k)
end

local VectorField = I.class('VectorField')
I.VectorField = VectorField

--- A field of arrows: `func(point)` (a vector) is drawn at every point of a
--- grid `delta_x` (0.5) by `delta_y` (0.5) apart over `x_min..x_max` (-8..8)
--- and `y_min..y_max` (-4..4) (or `x_range`/`y_range` = { min, max, step }),
--- each arrow `length_func(norm)` long (0.45 sigmoid(norm)) and coloured
--- by its true magnitude along `colors` (DEFAULT_SCALAR_FIELD_COLORS)
--- between `min_magnitude` (0) and `max_magnitude` (2). Zero vectors are
--- skipped. `vector_config` passes options to each arrow (`stroke_width` 3,
--- `tip_length` 0.15, `max_tip_length_to_length_ratio` 0.35); `opacity` (1).
--- `z` lifts the grid (port extension, for fields on the floor of a 3D
--- scene). The field keeps `func`; each arrow keeps `field_point` and
--- `field_magnitude`.
function M.VectorField(func, opts)
  opts = opts or {}
  local xr, yr = opts.x_range or {}, opts.y_range or {}
  local x0 = xr[1] or opts.x_min or -8
  local x1 = xr[2] or opts.x_max or 8
  local dx = xr[3] or opts.delta_x or 0.5
  local y0 = yr[1] or opts.y_min or -4
  local y1 = yr[2] or opts.y_max or 4
  local dy = yr[3] or opts.delta_y or 0.5
  local field = M.VGroup()
  setmetatable(field, VectorField)
  field.func = func
  field.length_func = opts.length_func or function(n) return 0.45 * M.sigmoid(n) end
  field.colors = opts.colors or M.DEFAULT_SCALAR_FIELD_COLORS
  field.min_magnitude = opts.min_magnitude or 0
  field.max_magnitude = opts.max_magnitude or 2
  field.vector_config = opts.vector_config or {}
  field.opacity = opts.opacity or 1
  field.z = opts.z or 0
  local nx, ny = floor((x1 - x0) / dx + 1e-6), floor((y1 - y0) / dy + 1e-6)
  for i = 0, nx do
    for j = 0, ny do
      local v = field:get_vector(vec(x0 + i * dx, y0 + j * dy, field.z))
      if v then field:add(v) end
    end
  end
  return field
end

--- The arrow the field draws at `point`, or nil where the field is zero.
function VectorField:get_vector(point)
  local p = tovec(point)
  local out = self.func(p)
  local x, y, z = out[1] or 0, out[2] or 0, out[3] or 0
  local n = sqrt(x * x + y * y + z * z)
  if n < 1e-9 then return nil end
  local s = self.length_func(n) / n
  local cfg = {}
  for k, v in pairs(self.vector_config) do cfg[k] = v end
  cfg.buff = 0
  cfg.color = M.color_by_magnitude(n, self.min_magnitude, self.max_magnitude, self.colors)
  cfg.stroke_width = cfg.stroke_width or 3
  cfg.tip_length = cfg.tip_length or 0.15
  cfg.max_tip_length_to_length_ratio = cfg.max_tip_length_to_length_ratio or 0.35
  cfg.opacity = cfg.opacity or self.opacity
  local a = M.Arrow(p, p + vec(x * s, y * s, z * s), cfg)
  a.field_point = p
  a.field_magnitude = n
  return a
end
