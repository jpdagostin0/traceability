-- Three-dimensional space for the footnote's 3D scenes: a lattice of grid
-- lines, a ghost copy of the axes, i-hat, j-hat and k-hat, and matrices
-- applied to all of them. The video's 3D shots (ThreeDLinearTransformExample,
-- RotateSpaceAboutYAxis, ...) are empty `pass` classes in footnote.py, made
-- with a separate 3D tool in 2016; these helpers rebuild them in manim terms.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local S = {}

-- eola's basis colours.
S.X_COLOR, S.Y_COLOR, S.Z_COLOR = m.GREEN_C, m.RED_C, m.BLUE_D

-- Rows of the example transformation: its columns are PutTogether3x3Matrix's
-- (1, 0, -1), (1, 1, 0) and (1, 0, 1).
S.EXAMPLE = { { 1, 1, 1 }, { 0, 1, 0 }, { -1, 0, 1 } }
-- A quarter turn about the y axis: columns (0, 0, -1), (0, 1, 0), (1, 0, 0).
S.ROTATE_Y = { { 0, 0, 1 }, { 0, 1, 0 }, { -1, 0, 0 } }

--- The 2D look: the camera straight down on the xy plane at zoom 1.
function S.flat_camera(scene)
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = m.ORIGIN })
end

--- The 3D look: tilted, turned a little about z, zoomed out to hold the
--- transformed lattice.
function S.three_d_camera(scene, opts)
  opts = opts or {}
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation({ phi = opts.phi or 70 * m.DEGREES, theta = opts.theta or -115 * m.DEGREES,
    zoom = opts.zoom or 0.8, focus = m.ORIGIN })
end

--- Grid lines parallel to each axis through the integer points of the cube
--- [-n, n]^3 (2): the "grid representing all points of space".
function S.lattice(opts)
  opts = opts or {}
  local n = opts.n or 2
  local g = m.VGroup()
  local style = { color = opts.color or m.BLUE_D, stroke_width = opts.stroke_width or 1.5,
    stroke_opacity = opts.opacity or 0.55 }
  for a = -n, n do
    for b = -n, n do
      g:add(m.Line({ -n, a, b }, { n, a, b }, style))
      g:add(m.Line({ a, -n, b }, { a, n, b }, style))
      g:add(m.Line({ a, b, -n }, { a, b, n }, style))
    end
  end
  return g
end

--- The x, y and z axes, grey: the copy of the original axes left in the
--- background.
function S.axes(opts)
  opts = opts or {}
  return m.ThreeDAxes({ x_range = { -4, 4, 1 }, y_range = { -4, 4, 1 }, z_range = { -3, 3, 1 },
    axis_config = { color = opts.color or m.GREY } })
end

--- i-hat, j-hat and k-hat as 3D arrows (a VGroup of three).
function S.basis()
  return m.VGroup(
    m.Arrow3D(m.ORIGIN, { 1, 0, 0 }, { color = S.X_COLOR }),
    m.Arrow3D(m.ORIGIN, { 0, 1, 0 }, { color = S.Y_COLOR }),
    m.Arrow3D(m.ORIGIN, { 0, 0, 1 }, { color = S.Z_COLOR }))
end

--- Labels at the tips of `basis` (or of the vectors in `tips`).
function S.basis_labels(tips)
  tips = tips or { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  local labels = m.VGroup()
  for k, tex in ipairs({ '\\hat{\\imath}', '\\hat{\\jmath}', '\\hat{k}' }) do
    local t = tips[k]
    local p = m.vec(t[1], t[2], t[3])
    local len = math.sqrt(p[1] ^ 2 + p[2] ^ 2 + p[3] ^ 2)
    local at = p * ((len + 0.35) / len)
    labels:add(m.Tex(tex, { color = ({ S.X_COLOR, S.Y_COLOR, S.Z_COLOR })[k], font_size = 40 }):move_to(at))
  end
  return labels
end

--- Column `k` (1-based) of `matrix` (rows).
function S.column(matrix, k)
  return { matrix[1][k], matrix[2][k], matrix[3][k] }
end

--- `matrix` times `matrix2` (rows).
function S.product(a, b)
  local c = {}
  for i = 1, 3 do
    c[i] = {}
    for j = 1, 3 do c[i][j] = a[i][1] * b[1][j] + a[i][2] * b[2][j] + a[i][3] * b[3][j] end
  end
  return c
end

--- Plays `matrix` on every mobject of `mobs` over `opts.run_time` (3),
--- with `opts.added_anims`.
function S.apply(scene, matrix, mobs, opts)
  opts = opts or {}
  local anims = {}
  for _, mob in ipairs(mobs) do anims[#anims + 1] = m.ApplyMatrix(matrix, mob) end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 3 }
  scene:play(unpack(anims))
end

--- Fixes `mob` (a HUD overlay, as the 2016 video composited its 2D layers
--- over the 3D footage) in frame coordinates and returns it.
function S.hud(mob)
  mob:fix_in_frame()
  return mob
end

return S
