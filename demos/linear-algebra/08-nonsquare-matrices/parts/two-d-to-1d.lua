-- TwoDTo1DTransform's setup, shared by its parts: a plane covering the
-- frame without a background plane, the number line, and the transposed
-- matrix [[1, 0], [2, 0]] (i-hat lands on 1, j-hat on 2).
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local P = {}

P.T_MATRIX = { { 1, 0 }, { 2, 0 } }

--- Sets the scene up as a TwoDTo1DTransform and returns it.
function P.setup(scene)
  scene:clear()
  C.flat(scene)
  return scene:setup_linear_transformation({
    clear = false,
    include_background_plane = false,
    foreground_plane_kwargs = { faded_line_ratio = 1 },
  })
end

--- manim's NumberLine() for the scene.
function P.number_line()
  return m.NumberLine({ x_range = { -8, 8, 1 }, color = m.WHITE })
end

return P
