-- TwoDOneDMatrixMultiplication: a 1x2 matrix times a vector, written as
-- pairs of products; GeneralTwoDOneDMatrixMultiplication and
-- TranslateToTheWorldOfTransformations build on its show_product.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local T = {}

T.CONFIG = { matrix = { { 1, -2 } }, vector = { 4, 3 }, order_left_to_right = false }

function T.color_matrix_and_vector(matrix, vector)
  for _, mat in ipairs({ matrix, vector }) do
    local e = mat:get_entries()
    e[1]:set_color(m.X_COLOR)
    e[2]:set_color(m.Y_COLOR)
  end
end

--- Writes `= a . b + c . d` beside `vector`, each pair moving out of the
--- matrix and vector entries.
function T.show_product(scene, s, matrix, vector)
  local ve, me = vector:get_entries(), matrix:get_entries()
  local pairs_ = {}
  for i = 1, 2 do
    local e1, e2 = ve[i]:copy(), me[i]:copy()
    local pair = m.VGroup(e1, m.Tex('\\cdot'), e2)
    pair:arrange(s.order_left_to_right and m.LEFT or m.RIGHT)
    pair.starts = { ve[i], me[i] }
    pairs_[i] = pair
  end
  local symbols = { m.Tex('='), m.Tex('+') }
  local equation = m.VGroup(symbols[1], pairs_[1], symbols[2], pairs_[2])
  equation:arrange(m.RIGHT)
  equation:next_to(vector, m.RIGHT)

  scene:play(m.Write(m.VGroup(symbols[1], symbols[2])))
  for _, pair in ipairs(pairs_) do
    scene:play(m.TransformFromCopy(pair.starts[1], pair[1], { path_arc = -math.pi / 2 }),
      m.TransformFromCopy(pair.starts[2], pair[3], { path_arc = -math.pi / 2 }), m.FadeIn(pair[2]))
  end
  scene:wait()
  return equation
end

function T.config(cfg)
  local s = {}
  for k, v in pairs(T.CONFIG) do s[k] = v end
  for k, v in pairs(cfg or {}) do s[k] = v end
  return s
end

--- TwoDOneDMatrixMultiplication.construct. Returns the state.
function T.run(scene, cfg)
  local s = T.config(cfg)
  scene:clear()
  local matrix = m.Matrix(s.matrix)
  local vector = m.Matrix(s.vector)
  matrix:next_to(vector, m.LEFT, 0.2)
  ;(s.color or T.color_matrix_and_vector)(matrix, vector)
  local labels = { [matrix] = 'Transform', [vector] = 'Vector' }
  s.extras = {}
  for _, t in ipairs({ { matrix, m.UP, m.BLUE }, { vector, m.DOWN, m.MAROON_B } }) do
    local mat = t[1]
    mat.brace = m.Brace(mat, t[2])
    mat.label = m.TexText(labels[mat]):next_to(mat.brace, t[2], m.SMALL_BUFF)
    mat.label:set_color(t[3])
  end
  for _, mat in ipairs({ vector, matrix }) do
    scene:play(m.Write(mat))
    scene:play(m.GrowFromCenter(mat.brace), m.Write(mat.label), { run_time = 1 })
    scene:wait()
    s.extras[#s.extras + 1] = mat.brace
    s.extras[#s.extras + 1] = mat.label
  end
  s.matrix_mob, s.vector_mob = matrix, vector
  s.equation = T.show_product(scene, s, matrix, vector)
  return s
end

--- An entry `u_x` with u yellow and the subscript in the axis colour.
function T.u_entry(sub, color)
  return '\\textcolor{' .. C.hex(m.YELLOW) .. '}{u}_{\\textcolor{' .. C.hex(color) .. '}{' .. sub .. '}}'
end

--- GeneralTwoDOneDMatrixMultiplication: [u_x u_y] times (x, y), then the
--- same numbers as the dot product of u-hat with (x, y).
function T.run_general(scene)
  local color = function(matrix, vector)
    vector:get_entries():set_color(m.MAROON_B)
  end
  local s = T.run(scene, { matrix = { { T.u_entry('x', m.X_COLOR), T.u_entry('y', m.Y_COLOR) } },
    vector = { 'x', 'y' }, order_left_to_right = true, color = color })
  local everything = m.VGroup(s.matrix_mob, s.vector_mob, s.equation)
  local fades = {}
  for _, mob in ipairs(s.extras) do fades[#fades + 1] = m.FadeOut(mob) end

  local u = m.Matrix({ T.u_entry('x', m.X_COLOR), T.u_entry('y', m.Y_COLOR) })
  local v = m.Matrix({ 'x', 'y' })
  color(u, v)
  local dot_product = m.VGroup(u, m.Tex('\\cdot'), v)
  dot_product:arrange(m.RIGHT)
  dot_product:shift(2 * m.RIGHT + m.DOWN)
  local words = m.VGroup(m.TexText('Matrix-vector product'), m.Tex('\\Updownarrow'), m.TexText('Dot product'))
  words[1]:set_color(m.BLUE)
  words[3]:set_color(m.GREEN)
  words:arrange(m.DOWN)
  words:to_edge(m.LEFT)

  local target = everything:copy():to_corner(m.UR)
  fades[#fades + 1] = m.Transform(everything, target)
  scene:play(unpack(fades))
  scene:play(m.Write(words, { run_time = 2 }))
  scene:play(m.ShowCreation(dot_product))
  T.show_product(scene, s, u, v)
end

return T
