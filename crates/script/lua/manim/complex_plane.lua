-- The complex plane (manimgl's ComplexPlane): a number plane whose vertical
-- axis is labelled with multiples of i, with `n2p`/`p2n` for complex numbers
-- given as `x, y` (real and imaginary parts).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local abs = math.abs

local ComplexPlane = I.class('ComplexPlane', I.NumberPlane)
I.ComplexPlane = ComplexPlane

--- A number plane for complex numbers: `NumberPlane` options (`x_range`,
--- `y_range`, `width`/`height`, `background_line_style`, `faded_line_ratio`).
function M.ComplexPlane(opts)
  local plane = M.NumberPlane(opts)
  return setmetatable(plane, ComplexPlane)
end

--- The complex number `x + iy` at point `p`, as `x, y`.
function ComplexPlane:p2n(p)
  return self:p2c(p)
end
ComplexPlane.point_to_number = ComplexPlane.p2n
ComplexPlane.number_to_point = ComplexPlane.n2p

--- The label of the imaginary number `y i` (`i`, `-i`, `2i`, `0.5i`).
local function imaginary_tex(y)
  if abs(y - 1) < 1e-9 then return 'i' end
  if abs(y + 1) < 1e-9 then return '-i' end
  return M.format_number(y) .. 'i'
end

--- Labels the real axis with numbers and the imaginary axis with multiples
--- of i (every step but zero by default), as manimgl's ComplexPlane does;
--- `opts.font_size` (24). Returns the labels (also `coordinate_labels`).
function ComplexPlane:add_coordinate_labels(x_values, y_values, opts)
  opts = opts or {}
  local font_size = opts.font_size or 24
  local function steps(axis)
    local out = {}
    local k = axis.x_min
    while k <= axis.x_max + 1e-9 do
      if abs(k) > 1e-9 then out[#out + 1] = k end
      k = k + axis.x_step
    end
    return out
  end
  x_values = x_values or steps(self.x_axis)
  y_values = y_values or steps(self.y_axis)
  local x_labels = self.x_axis:add_numbers(x_values, { font_size = font_size, buff = opts.buff })
  local y_labels = M.VGroup()
  for _, y in ipairs(y_values) do
    local label = M.Tex(imaginary_tex(y), { font_size = font_size })
    label:next_to(self:n2p(0, y), M.DL, opts.buff or M.SMALL_BUFF)
    y_labels:add(label)
  end
  self.y_axis:add(y_labels)
  self.y_axis.numbers = y_labels
  self.coordinate_labels = M.VGroup(x_labels, y_labels)
  return self.coordinate_labels
end
ComplexPlane.add_coordinates = ComplexPlane.add_coordinate_labels
