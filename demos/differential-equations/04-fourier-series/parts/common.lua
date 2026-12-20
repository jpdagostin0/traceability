-- ComplexFourierSeriesExample (fourier_series_scenes.py), the base of the
-- rotating-vector scenes: FourierCirclesScene with a complex plane, a top
-- row of the first vectors each turning on its own, and the c_n e^{n 2 pi i t}
-- labels.
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- _2019/diffyq/part4 of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.shapes'

local C = {}

C.CONFIG = {
  n_vectors = 200,
  slow_factor = 0.1,
  max_circle_stroke_width = 0.75,
  drawing_height = 5,
  center_point = m.DOWN,
  top_row_center = m.UP * 3,
  top_row_label_y = 2,
  top_row_x_spacing = 1.75,
  top_row_copy_scale_factor = 0.9,
  start_drawn = false,
  plane_config = { unit_size = 2, x_min = -2.5, x_max = 2.5, y_min = -1.25, y_max = 1.25 },
  top_rect_height = 2.5,
}

--- A FourierCirclesScene with ComplexFourierSeriesExample's CONFIG and `opts`.
function C.new(scene, opts)
  local cfg = {}
  for k, v in pairs(C.CONFIG) do cfg[k] = v end
  for k, v in pairs(opts or {}) do cfg[k] = v end
  -- Vectors and circles under a hundredth of a unit are invisible at this
  -- zoom; skipping them keeps 300-vector frames cheap.
  local vc = { min_length = 0.01 }
  for k, v in pairs(cfg.vector_config or {}) do vc[k] = v end
  cfg.vector_config = vc
  local fc = m.FourierCirclesScene(scene, cfg)
  return fc
end

--- `setup_plane`: the complex plane at center_point with coordinates, and a
--- black band over the top for the top row.
function C.setup_plane(fc)
  local pc = fc.plane_config
  local u = pc.unit_size
  local plane = m.ComplexPlane({
    x_range = { pc.x_min, pc.x_max, 1 }, y_range = { pc.y_min, pc.y_max, 1 },
    x_length = (pc.x_max - pc.x_min) * u, y_length = (pc.y_max - pc.y_min) * u,
    background_line_style = { stroke_color = m.GREY_B, stroke_width = 1 },
    axis_config = { color = pc.axis_color or m.WHITE },
  })
  plane:shift(fc.center_point - plane:n2p(0))
  plane:add_coordinates(nil, nil, { font_size = 20 })
  local top_rect = m.Rectangle({ width = 3 * m.FRAME_WIDTH, height = fc.top_rect_height, fill_color = m.BLACK,
    fill_opacity = 1, stroke_width = 0 })
  top_rect:move_to(m.vec(0, 4 - fc.top_rect_height / 2, 0))
  -- The reader's pane shows more than the frame above it: cover that too.
  top_rect:stretch_to_fit_height(fc.top_rect_height + 4):shift(m.UP * 2)
  fc.plane, fc.top_rect = plane, top_rect
  fc.scene:add(plane, top_rect)
  return plane
end

--- `add_vectors_circles_path` for a closed outline (flat xyz list).
local coef_cache = {}

--- `get_coefficients_of_path`, remembered per outline and frequency count
--- (several scenes draw the same path).
function C.coefficients(fc, path, freqs)
  freqs = freqs or fc:get_freqs()
  local key = tostring(path) .. ':' .. #freqs .. ':' .. fc.center_point[1] .. ',' .. fc.center_point[2]
  if not coef_cache[key] then coef_cache[key] = fc:get_coefficients_of_path(path, { freqs = freqs }) end
  return coef_cache[key]
end

function C.add_vectors_circles_path(fc, path)
  fc.path_points = path
  local coefs = C.coefficients(fc, path)
  local vectors = fc:get_rotating_vectors({ coefficients = coefs })
  local circles = fc:get_circles(vectors)
  fc:set_decreasing_stroke_widths(circles)
  local drawn_path = fc:get_drawn_path(vectors)
  if fc.start_drawn then fc.vector_clock:increment_value(1) end
  fc.scene:add(vectors, circles, drawn_path)
  fc.vectors, fc.circles, fc.drawn_path = vectors, circles, drawn_path
  return vectors, circles, drawn_path
end

--- `get_path` of ComplexFourierSeriesExample: `shape` (an outline) at
--- drawing_height on the bottom edge.
function C.get_path(fc, shape, opts)
  opts = opts or {}
  local h = opts.height or fc.drawing_height
  local center = opts.center or m.vec(0, -4 + 0.5 + h / 2, 0)
  return S.place(shape, h, center)
end

--- `get_top_row`: copies of the vectors with |freq| <= max_freq turning
--- about their own centres in a row, their circles, dots and labels.
function C.get_top_row(fc, vectors, circles, max_freq)
  max_freq = max_freq or 3
  local vcopies, ccopies, labels = m.VGroup(), m.VGroup(), m.VGroup()
  local sf = fc.top_row_copy_scale_factor
  for i, v in ipairs(vectors.submobjects) do
    local f = v.freq
    if math.abs(f) <= max_freq then
      local center = fc.top_row_center + m.RIGHT * (f * fc.top_row_x_spacing)
      local vc = vectors:get_vector_copy(i, center, { scale = sf })
      vc.center_point = center
      local cc = fc:get_circle(vectors, i, {
        center = center, scale = sf, color = fc.colors[(i - 1) % #fc.colors + 1],
        stroke_width = circles[i] and circles[i].stroke_width or 1,
      })
      cc.center_point = center
      vcopies:add(vc)
      ccopies:add(cc)
      labels:add(m.Integer(f):move_to(m.vec(f * fc.top_row_x_spacing + fc.top_row_center[1], fc.top_row_label_y, 0)))
    end
  end
  local span = max_freq * fc.top_row_x_spacing + 0.9
  local dots = m.VGroup(
    m.Tex('\\dots'):move_to(fc.top_row_center + m.LEFT * (span + 0.4)),
    m.Tex('\\dots'):move_to(fc.top_row_center + m.RIGHT * (span + 0.4))
  )
  local row = m.VGroup(vcopies, ccopies, dots, labels)
  row.vectors, row.circles, row.dots, row.labels = vcopies, ccopies, dots, labels
  return row
end

function C.add_top_row(fc, vectors, circles, max_freq)
  fc.top_row = C.get_top_row(fc, vectors, circles, max_freq)
  fc.scene:add(fc.top_row)
  return fc.top_row
end

--- The colour of the frequency `n` in labels (YELLOW) and t (PINK).
C.T_COLOR, C.N_COLOR = '#FF862F', '#FFFF00'
local PINK = m.interpolate_color(m.PINK, m.PINK, 0)
local YELLOW = m.interpolate_color(m.YELLOW, m.YELLOW, 0)
local GREEN = m.interpolate_color(m.GREEN, m.GREEN, 0)
C.PINK, C.YELLOW, C.GREEN = PINK, YELLOW, GREEN

--- `get_exp_tex`: e^{n * 2 pi i t} with n yellow and t pink (n = nil: e^{2 pi i t}).
function C.exp_tex(freq, opts)
  opts = opts or {}
  local n = ''
  if freq ~= nil then n = '{\\textcolor{' .. YELLOW .. '}{' .. tostring(freq) .. '}}\\cdot ' end
  local tex = 'e^{' .. n .. '2\\pi i {\\textcolor{' .. PINK .. '}{t}}}'
  local t = m.Tex(tex, { font_size = opts.font_size or 40 })
  return t
end

--- `c_{n}` in green with n yellow.
function C.cn_tex(n, opts)
  opts = opts or {}
  return m.Tex('{\\textcolor{' .. GREEN .. '}{c}}_{\\textcolor{' .. YELLOW .. '}{' .. tostring(n) .. '}}',
    { font_size = opts.font_size or 40 })
end

--- `c_{n} e^{n 2 pi i t}` as one Tex.
function C.term_tex(n, opts)
  opts = opts or {}
  local tex = '{\\textcolor{' .. GREEN .. '}{c}}_{\\textcolor{' .. YELLOW .. '}{' .. tostring(n) .. '}}'
    .. 'e^{{\\textcolor{' .. YELLOW .. '}{' .. tostring(n) .. '}}\\cdot 2\\pi i {\\textcolor{' .. PINK .. '}{t}}}'
  return m.Tex(tex, { font_size = opts.font_size or 36 })
end

--- The tip of the first `k` vectors of `vectors` at scene time `t`.
function C.chain_end(fc, vectors, k, t)
  local cs = vectors:get_coefficients(t)
  local clock = fc.vector_clock:get_value(t)
  local c = vectors:get_center_point()
  local x, y = c[1], c[2]
  for i = 1, k do
    local f = vectors.freqs[i]
    local a = 2 * math.pi * f * clock
    local q = cs[i]
    x, y = x + q[1] * math.cos(a) - q[2] * math.sin(a), y + q[1] * math.sin(a) + q[2] * math.cos(a)
  end
  return m.vec(x, y, 0)
end

--- `get_vertically_falling_tracing`: the path of the first `k` vectors' tip
--- since now, falling at `rate` units per second (a graph drawn downwards).
function C.falling_tracing(fc, vectors, k, color, opts)
  opts = opts or {}
  local scene = fc.scene
  local start = scene.time
  local rate = opts.rate or 0.25
  local width = m.ValueTracker(opts.stroke_width or 3)
  local trace = m.always_redraw(function()
    local now = C.now(scene)
    local pts = {}
    local n = math.max(1, math.floor((now - start) * 8))
    for i = 0, n do
      local s = start + (now - start) * i / n
      local p = C.chain_end(fc, vectors, k, s)
      pts[#pts + 1] = p + m.DOWN * (rate * (now - s))
    end
    return m.VMobject(pts, { color = color, stroke_width = width:get_value() })
  end)
  trace.width = width
  return trace
end

--- The time being drawn (or the scene's time while building).
function C.now(scene)
  local I = require('manim.shared').I
  if I.drawing and I.drawing.time then return I.drawing.time end
  return scene.time
end

--- A scene class that keeps rotating vectors: clears the scene and returns a
--- fresh helper.
function C.fresh(scene, opts)
  scene:clear()
  return C.new(scene, opts)
end

return C
