-- Shared staging for the parts: one ThreeDScene plays every manim scene of
-- the video, so the 2D scenes look straight down on the xy plane (the same
-- 14.22 x 8 frame as manim's 2D camera) and the 3D ones (rendered outside
-- footnote2.py: OutputIn3d, ShowSideBySide2dTo3d, ThreeDToTwoDInput, ...)
-- orbit the same space.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

-- The video's 3x2 example: i-hat lands on (2, -1, -2), j-hat on (0, 1, 1).
C.M32 = { { 2, 0 }, { -1, 1 }, { -2, 1 } }
C.M32_3D = { { 2, 0, 0 }, { -1, 1, 0 }, { -2, 1, 0 } }
-- The 2x3 example of ThreeDToTwoDOutput: i-hat, j-hat and k-hat land on
-- (3, 1), (1, 2) and (-2, -2).
C.M23 = { { 3, 1, -2 }, { 1, 2, -2 } }
C.M23_3D = { { 3, 1, -2 }, { 1, 2, -2 }, { 0, 0, 0 } }

--- manim's 2D camera: straight down on the xy plane, the whole frame.
function C.flat(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
end

--- The camera looking at 3D space from above and in front.
C.SPACE = { phi = 70 * m.DEGREES, theta = -60 * m.DEGREES, zoom = 0.85, focus = { 0, 0, 0 } }

function C.space(scene, opts)
  local o = {}
  for k, v in pairs(C.SPACE) do o[k] = v end
  for k, v in pairs(opts or {}) do o[k] = v end
  scene:set_camera_orientation(o)
end

--- The focus that shows the origin `dx` frame units right of the centre
--- when the camera turns by `theta` at `zoom`.
function C.focus_right_of(dx, theta, zoom, z)
  local right = { -math.sin(theta), math.cos(theta) }
  local k = dx / zoom
  return { -right[1] * k, -right[2] * k, z or 0 }
end

--- x, y and z axes for the 3D views.
function C.axes(extent)
  extent = extent or 5
  return m.ThreeDAxes({ x_range = { -extent, extent, 1 }, y_range = { -extent, extent, 1 },
    z_range = { -extent + 1, extent - 1, 1 }, axis_config = { color = m.GREY_B } })
end

--- The basis vectors in 3D (i-hat, j-hat and, with `with_k`, k-hat).
function C.basis(with_k)
  local g = m.VGroup(
    m.Vector({ 1, 0, 0 }, { color = m.X_COLOR, tip_length = 0.25 }),
    m.Vector({ 0, 1, 0 }, { color = m.Y_COLOR, tip_length = 0.25 })
  )
  if with_k then g:add(m.Vector({ 0, 0, 1 }, { color = m.Z_COLOR, tip_length = 0.25 })) end
  return g
end

--- A 3D grid of lines through the integer points of [-n, n]^3.
function C.lattice(n)
  local g = m.VGroup()
  local style = { color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.6 }
  for a = -n, n do
    for b = -n, n do
      g:add(m.Line({ -n, a, b }, { n, a, b }, style))
      g:add(m.Line({ a, -n, b }, { a, n, b }, style))
      g:add(m.Line({ a, b, -n }, { a, b, n }, style))
    end
  end
  return g
end

--- A grid of the plane over [-n, n]^2 for 3D views (its image under a 3x2
--- matrix is the column space).
--- The video's 3D tool drew that plane as a grey-teal sheet with bright
--- cyan grid lines: the sheet is the group's first member.
function C.grid(n, step)
  local plane = m.NumberPlane({ x_range = { -n, n, step or 1 }, y_range = { -n, n, step or 1 },
    background_line_style = { stroke_color = m.BLUE_B, stroke_width = 3, stroke_opacity = 0.95 },
    faded_line_ratio = 0 })
  local sheet = m.Polygon({ -n, -n, 0 }, { n, -n, 0 }, { n, n, 0 }, { -n, n, 0 },
    { stroke_width = 0, fill_color = 0x5A8288, fill_opacity = 0.75 })
  return m.VGroup(sheet, plane)
end

--- A small copy of the input plane fixed in the frame (for the
--- side-by-side views): grid, i-hat and j-hat around `center`, `unit`
--- frame units per unit. Returns the group and a map from plane
--- coordinates to frame points.
function C.input_panel(center, unit, extent, y_extent)
  center = m.tovec(center)
  y_extent = y_extent or extent
  local plane = m.NumberPlane({ x_range = { -extent, extent, 1 }, y_range = { -y_extent, y_extent, 1 },
    x_length = 2 * extent * unit, y_length = 2 * y_extent * unit,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2, stroke_opacity = 0.8 },
    faded_line_ratio = 0 })
  plane:move_to(center)
  local function at(x, y) return center + m.vec(x * unit, y * unit, 0) end
  local i_hat = m.Arrow(center, at(1, 0), { buff = 0, color = m.X_COLOR, tip_length = 0.2, stroke_width = 5 })
  local j_hat = m.Arrow(center, at(0, 1), { buff = 0, color = m.Y_COLOR, tip_length = 0.2, stroke_width = 5 })
  local panel = m.VGroup(plane, i_hat, j_hat)
  panel.plane, panel.i_hat, panel.j_hat = plane, i_hat, j_hat
  return panel, at
end

--- `m * v` for a matrix given as rows and a vector.
function C.apply(rows, v)
  local out = {}
  for i, row in ipairs(rows) do
    local s = 0
    for j, a in ipairs(row) do s = s + a * (v[j] or 0) end
    out[i] = s
  end
  return out
end

--- A title fixed in the frame, with a backing.
function C.hud_title(text, opts)
  opts = opts or {}
  local title = m.TexText(text, { font_size = opts.font_size or 56, color = opts.color })
  title:add_background_rectangle()
  title:fix_in_frame()
  return title
end

return C
