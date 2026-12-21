-- TwoDToOneDScene's setup, shared by its parts: a LinearTransformationScene
-- with no background plane, a plane with one faded line between grid lines,
-- and the number line underneath; t_matrix [[2, 0], [1, 0]] (transposed:
-- i-hat lands on 2, j-hat on 1).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local P = {}

P.T_MATRIX = { { 2, 0 }, { 1, 0 } }

--- manim's NumberLine() for the scene: 2016 manim drew it BLUE with
--- numbers at 0.75 scale (font 36), zero included.
function P.number_line()
  local line = m.NumberLine({ x_range = { -8, 8, 1 }, color = m.BLUE })
  local add_numbers = line.add_numbers
  function line:add_numbers(numbers, o)
    o = o or {}
    o.font_size = o.font_size or 36
    if o.include_zero == nil then o.include_zero = true end
    return add_numbers(self, numbers, o)
  end
  return line
end

--- Sets the scene up as a TwoDToOneDScene (`opts` for the LTS, e.g.
--- `show_basis_vectors = false`) and returns it and its number line.
function P.setup(scene, opts)
  scene:clear()
  local o = { clear = false, include_background_plane = false, foreground_plane_kwargs = { faded_line_ratio = 1 } }
  for k, v in pairs(opts or {}) do o[k] = v end
  local lts = scene:setup_linear_transformation(o)
  local number_line = P.number_line()
  local others = {}
  for i, mob in ipairs(scene.mobjects) do others[i] = mob end
  scene:clear()
  scene:add(number_line, unpack(others))
  lts.number_line = number_line
  return lts, number_line
end

return P
