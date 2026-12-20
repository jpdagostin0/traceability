-- ShowNumericalDotProduct: two lists of numbers of the same length, their
-- pairs multiplied and the products added. TwoDDotProductExample and
-- FourDDotProductExample run it with other CONFIG.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local N = {}

N.CONFIG = { v1 = { 2, 7, 1 }, v2 = { 8, 2, 8 }, write_dot_product_words = true }

function N.run(scene, cfg)
  local o = {}
  for k, v in pairs(N.CONFIG) do o[k] = v end
  for k, v in pairs(cfg or {}) do o[k] = v end
  scene:clear()
  local v1, v2 = m.Matrix(o.v1), m.Matrix(o.v2)
  local inter_array_dot = m.Tex('\\cdot'):scale(1.5)
  local dot_product = m.VGroup(v1, inter_array_dot, v2)
  dot_product:arrange(m.RIGHT, m.MED_SMALL_BUFF / 2)
  dot_product:to_edge(m.LEFT)
  local e1, e2 = v1:get_entries(), v2:get_entries()
  local colors = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR, m.PINK }
  local n = #o.v1
  for i = 1, n do
    e1[i]:set_color(colors[i])
    e2[i]:set_color(colors[i])
  end

  local products = m.VGroup()
  for i = 1, n do
    products:add(m.VGroup(e1[i]:copy(), m.Tex('\\cdot'), e2[i]:copy()):arrange(m.RIGHT, m.SMALL_BUFF))
  end
  products:arrange(m.DOWN, m.LARGE_BUFF)
  products:next_to(dot_product, m.RIGHT, m.LARGE_BUFF)

  local target = products:copy()
  local symbols = m.VGroup(m.Tex('='))
  for _ = 2, n do symbols:add(m.Tex('+')) end
  local final_sum = m.VGroup()
  for i = 1, n do final_sum:add(symbols[i], target[i]) end
  final_sum:arrange(m.RIGHT, m.SMALL_BUFF)
  final_sum:next_to(dot_product, m.RIGHT)

  local title = m.TexText('Two vectors of the same dimension')
  title:to_edge(m.UP)
  local arrow = m.Arrow(m.DOWN, m.UP):next_to(inter_array_dot, m.DOWN)
  local words = m.TexText('Dot product')
  words:set_color(m.YELLOW)
  words:next_to(arrow, m.DOWN)
  words:shift_onto_screen()

  scene:play(m.Write(v1), m.Write(v2), m.FadeIn(inter_array_dot), m.FadeIn(title))
  scene:wait()
  if o.write_dot_product_words then
    scene:play(inter_array_dot:animate():set_color(m.YELLOW), m.ShowCreation(arrow),
      m.Write(words, { run_time = 2 }))
    scene:wait()
  end
  local moves = {}
  for i = 1, n do
    moves[#moves + 1] = m.TransformFromCopy(e1[i], products[i][1], { path_arc = -math.pi / 2 })
    moves[#moves + 1] = m.TransformFromCopy(e2[i], products[i][3], { path_arc = -math.pi / 2 })
    moves[#moves + 1] = m.FadeIn(products[i][2])
  end
  moves[#moves + 1] = { run_time = 2 }
  scene:play(unpack(moves))
  scene:add(products)
  scene:wait()
  scene:play(m.Write(symbols), m.Transform(products, target, { path_arc = math.pi / 2 }))
  scene:wait()
end

return N
