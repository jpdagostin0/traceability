-- Shared pieces of the "Gradient and graphs" port: the two functions the
-- video graphs, their gradients, the surfaces and the camera set-ups.
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}
local DEG = m.DEGREES
local cos, sin, PI = math.cos, math.sin, math.pi

C.X_COLOR, C.Y_COLOR = m.BLUE, m.RED

-- f(x, y) = x^2 + y^2 at full height, as the video's grapher: a tall bowl
-- that runs past the top of the frame.
C.ZS = 1
function C.f(x, y) return x * x + y * y end
function C.grad_f(x, y) return 2 * x, 2 * y end

-- The second example: all below the xy plane, two peaks at (+-1, 0),
-- falling off steeply (a quartic) away from them.
C.GS = 0.6
function C.g(x, y)
  local a = (x - 1) ^ 2 + y * y
  local b = (x + 1) ^ 2 + y * y
  return -a * b / 2 - 0.4
end
function C.grad_g(x, y)
  local a = (x - 1) ^ 2 + y * y
  local b = (x + 1) ^ 2 + y * y
  return -((x - 1) * b + (x + 1) * a), -(y * b + y * a)
end

--- The camera the video's graph scenes look from: nearly level with the
--- input plane, the graph right of the board.
C.GRAPH_CAMERA = { phi = 74 * DEG, theta = -55 * DEG, zoom = 0.95, focus = { 0, 0, 1.1 } }

--- `over` on top of GRAPH_CAMERA, with the graph moved `dx` (1.3) frame
--- units right on screen, leaving the left to the board.
function C.camera(over, dx)
  local c = {}
  for k, v in pairs(C.GRAPH_CAMERA) do c[k] = v end
  for k, v in pairs(over or {}) do c[k] = v end
  local right = m.vec(-sin(c.theta), cos(c.theta), 0)
  c.focus = m.vec(c.focus[1], c.focus[2], c.focus[3]) - right * ((dx or 1.3) / c.zoom)
  return c
end

--- x, y and z axes with letter labels (z up).
function C.axes(opts)
  opts = opts or {}
  local r, zr = opts.radius or 3, opts.z_range or { -0.5, 3.5, 1 }
  local axes = m.ThreeDAxes({
    x_range = { -r, r, 1 }, y_range = { -r, r, 1 }, z_range = zr,
    x_length = 2 * r, y_length = 2 * r, z_length = zr[2] - zr[1],
    axis_config = { color = m.YELLOW },
  })
  local labels = m.VGroup(
    m.Tex('x', { font_size = 32, color = m.YELLOW }):move_to({ r + 0.35, 0, 0 }),
    m.Tex('y', { font_size = 32, color = m.YELLOW }):move_to({ 0, r + 0.35, 0 }),
    m.Tex('z', { font_size = 32, color = m.YELLOW }):move_to({ 0, 0, zr[2] + 0.35 })
  )
  return axes, labels
end

--- The bowl z = ZS (x^2 + y^2) over the disc of radius `r` (2.2), in the
--- video's blue checkerboard (faces in rings and slices, as its grapher).
function C.paraboloid(opts)
  opts = opts or {}
  local r = opts.radius or 2.2
  return m.FacetedSurface(function(u, v) return { u * cos(v), u * sin(v), C.ZS * u * u } end, {
    u_range = { 0, r }, v_range = { 0, 2 * PI }, resolution = { 18, 44 },
    checkerboard_colors = { m.BLUE_C, m.BLUE_E }, fill_opacity = opts.opacity or 1, stroke_width = 0,
  })
end

--- The grey input plane under the graph: a square of half-side `r` (2.2).
function C.input_plane(r, opts)
  r = r or 2.2
  opts = opts or {}
  return m.Surface(function(u, v) return { u, v, opts.z or 0 } end, {
    u_range = { -r, r }, v_range = { -r, r }, resolution = { 1, 1 },
    color = m.GREY_B, opacity = opts.opacity or 0.7,
  })
end

--- The gradient field drawn on the input plane: a 9 by 9 grid of arrows
--- coloured by length (blue short, then green, yellow, red).
function C.plane_field(grad, max_magnitude, r)
  r = r or 2
  return m.VectorField(function(p) return m.vec(grad(p[1], p[2])) end, {
    x_min = -r, x_max = r, y_min = -r, y_max = r, delta_x = 0.5, delta_y = 0.5,
    max_magnitude = max_magnitude, z = 0.03,
    vector_config = { stroke_width = 3, tip_length = 0.12, max_tip_length_to_length_ratio = 0.3 },
  })
end

--- The board the video writes on the left: f, the gradient as the vector
--- of partial derivatives, and = (2x, 2y). Pieces: `f`, `nabla`, `partials`
--- (a Matrix), `eq`, `result` (a Matrix); HUD, fixed in frame.
function C.board()
  local B = {}
  B.f = m.Tex('f(x, y) =', 'x^2', '+', 'y^2', { font_size = 34, color = m.YELLOW })
  B.f:to_corner(m.UL, 0.3)
  B.nabla = m.Tex('\\nabla f(x, y) =', { font_size = 34 })
  B.partials = m.Matrix({ { '\\frac{\\partial f}{\\partial x}' }, { '\\frac{\\partial f}{\\partial y}' } }, { v_buff = 1.7 })
  B.partials:scale(0.7)
  B.row = m.VGroup(B.nabla, B.partials)
  B.row:arrange(m.RIGHT, 0.12)
  B.row:next_to(B.f, m.DOWN, 0.3, m.LEFT)
  B.eq = m.Tex('=', { font_size = 34 })
  B.result = m.Matrix({ { '2x' }, { '2y' } }, { v_buff = 1.0 })
  B.result:scale(0.7)
  local row2 = m.VGroup(B.eq, B.result)
  row2:arrange(m.RIGHT, 0.15)
  row2:next_to(B.row, m.DOWN, 0.3)
  row2:align_to(B.nabla, m.LEFT):shift(m.RIGHT * 0.8)
  B.all = m.VGroup(B.f, B.nabla, B.partials, B.eq, B.result)
  B.all:fix_in_frame()
  return B
end

--- The video's note top right, from 4:08 on: "direction of steepest ascent".
function C.steepest_note()
  local note = m.VGroup(
    m.TexText('direction of', { font_size = 40, color = m.YELLOW }),
    m.TexText('steepest', { font_size = 40, color = m.YELLOW }),
    m.TexText('ascent', { font_size = 40, color = m.YELLOW })
  )
  note:arrange(m.DOWN, 0.08)
  note:to_corner(m.UR, 0.35)
  note:fix_in_frame()
  return note
end

--- The graph z = GS g(x, y) over [-x_r, x_r] x [-y_r, y_r] (2, 2), light
--- blue as the video's, cut off below `floor` (it runs off screen there).
function C.two_peaks(opts)
  opts = opts or {}
  local xr, yr, floor = opts.x_radius or 2, opts.y_radius or 2, opts.floor or -4
  local s = m.Surface(function(u, v)
    local z = C.GS * C.g(u, v)
    -- Bend the cliff edges smoothly into the floor instead of clamping.
    if z < floor + 1 then z = floor + math.exp(z - floor - 1) end
    return { u, v, z }
  end, {
    u_range = { -xr, xr }, v_range = { -yr, yr }, resolution = { 48, 48 },
    color = m.BLUE_B, opacity = opts.opacity or 1,
  })
  return s
end

return C
