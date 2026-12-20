-- Helpers shared by the parts: the module-level functions of
-- _2021/matrix_exp.py (get_matrix_exponential, mat_exp, get_1d_equation,
-- get_2d_equation) and the VideoWrapper scene.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

--- e raised to `matrix` (rows of numbers or strings), `height` (1.5) tall,
--- with `scalar_tex` ('t'; false for none) after it: VGroup(base, matrix,
--- scalar).
function C.get_matrix_exponential(matrix, opts)
  opts = opts or {}
  local height = opts.height or 1.5
  local elem = matrix[1][1]
  local mat
  if type(elem) == 'string' then
    mat = m.Matrix(matrix, opts.matrix_config)
  elseif math.floor(elem) == elem then
    mat = m.IntegerMatrix(matrix, opts.matrix_config)
  else
    mat = m.DecimalMatrix(matrix, opts.matrix_config)
  end
  local base = m.Tex('e')
  base:set_height(0.4 * height)
  mat:set_height(0.6 * height)
  mat:move_to(base:get_corner(m.UR), m.DL)
  local result = m.VGroup(base, mat)
  local scalar_tex = opts.scalar_tex
  if scalar_tex == nil then scalar_tex = 't' end
  if scalar_tex then
    local scalar = m.Tex(scalar_tex)
    scalar:set_height(0.7 * base:get_height())
    scalar:next_to(mat, m.RIGHT, m.SMALL_BUFF, m.DOWN)
    result:add(scalar)
  end
  return result
end

--- The partial sums of e^matrix for a 2x2 (rows) matrix, N terms.
function C.mat_exp(A, N)
  N = N or 100
  local a, b, c, d = 1, 0, 0, 1
  local sa, sb, sc, sd = 1, 0, 0, 1
  for n = 1, N - 1 do
    a, b, c, d = (a * A[1][1] + b * A[2][1]) / n, (a * A[1][2] + b * A[2][2]) / n,
      (c * A[1][1] + d * A[2][1]) / n, (c * A[1][2] + d * A[2][2]) / n
    sa, sb, sc, sd = sa + a, sb + b, sc + c, sd + d
  end
  return { { sa, sb }, { sc, sd } }
end

--- d/dt x(t) = r . x(t), the t's grey and r blue.
function C.get_1d_equation(r)
  r = r or 'r'
  return m.Tex('{d \\over dt}', 'x(t)', '=', r, '\\cdot', 'x(t)', { display = true })
    :set_color_by_tex_to_color_map({ [r] = m.BLUE })
end

--- d/dt [x(t), y(t)] = M [x(t), y(t)], M teal: VGroup(deriv, vect, equals,
--- matrix, vect).
function C.get_2d_equation(matrix)
  matrix = matrix or { { 'a', 'b' }, { 'c', 'd' } }
  local vect = m.Matrix({ { 'x(t)' }, { 'y(t)' } }, { bracket_h_buff = m.SMALL_BUFF, bracket_v_buff = m.SMALL_BUFF })
  local deriv = m.Tex('{d \\over dt}', { display = true })
  local equals = m.Tex('=')
  local mat = m.Matrix(matrix, { h_buff = 0.8 })
  mat:set_color(m.TEAL)
  local equation = m.VGroup(deriv, vect, equals, mat, vect:copy())
  equation:arrange(m.RIGHT)
  return equation
end

--- VideoWrapper: a dark backdrop, a 16:9 screen and `title` above it, for
--- the 3b1b clips the port shows as titled cards.
function C.video_wrapper(scene, title, caption)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local screen = m.ScreenRectangle({ height = 6, color = m.BLUE_D, stroke_width = 1, fill_color = m.BLACK, fill_opacity = 1 })
  screen:to_edge(m.DOWN)
  scene:add(screen)
  local t = m.TexText(title, { font_size = 90 })
  if t:get_width() > screen:get_width() then t:set_width(screen:get_width()) end
  t:next_to(screen, m.UP)
  scene:play(m.Write(t))
  if caption then
    local card = m.TexText(caption):set_color(m.GREY_B):move_to(screen)
    scene:play(m.FadeIn(card))
  end
  scene:wait()
  return screen, t
end

--- A titled card for a clip the port cannot show (external animation).
function C.clip_card(title, caption)
  return m.ImageMobject(title, { height = 6, aspect = 16 / 9, caption = caption })
end

--- A red heart (the "hearts" SVG of the video), 1 unit tall.
function C.heart()
  local pts = {}
  for i = 0, 63 do
    local t = 2 * math.pi * i / 64
    local x = 16 * math.sin(t) ^ 3
    local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
    pts[#pts + 1] = { x / 34, y / 34, 0 }
  end
  return m.VMobject(pts, { closed = true, fill_color = m.RED, fill_opacity = 1, stroke_color = m.MAROON_B, stroke_width = 1 })
end

return C
