-- ContrastDotAndCross: a T-chart; dot products work in any dimension and
-- give a number, the cross product (only 3d) gives a vector, the 2D
-- version gives a number.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- The source draws random digits; fixed draws here.
local DOT_ARRAYS = {
  { { 4, 7 }, { 2, 5 } },
  { { 3, 8, 1, 6, 2 }, { 5, 0, 7, 4, 9 } },
}
local CROSS_ARRAYS = { { 2, 6, 3 }, { 8, 1, 5 } }
local TWO_D_ARRAYS = { { 3, 7 }, { 5, 2 } }
local COLORS = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR, m.MAROON_B, m.TEAL }

local function colored_matrix(array)
  local matrix = m.Matrix(array)
  for k, entry in ipairs(matrix:get_entries().submobjects) do entry:set_color(COLORS[k]) end
  return matrix
end

local function add_t_chart(scene)
  local title
  for _, entry in ipairs({ { 'Dot', m.LEFT, m.BLUE_C }, { 'Cross', m.RIGHT, m.YELLOW } }) do
    title = m.TexText(entry[1] .. ' product')
    title:shift(entry[2] * m.FRAME_WIDTH / 4)
    title:to_edge(m.UP)
    title:set_color(entry[3])
    scene:add(title)
  end
  local v_line = m.Line(m.UP, m.DOWN):scale(m.FRAME_HEIGHT / 2)
  local l_h_line = m.Line(m.LEFT * m.FRAME_WIDTH / 2, m.ORIGIN)
  local r_h_line = m.Line(m.ORIGIN, m.RIGHT * m.FRAME_WIDTH / 2)
  r_h_line:next_to(title, m.DOWN)
  l_h_line:next_to(r_h_line, m.LEFT, 0)
  scene:add(v_line, l_h_line, r_h_line)
  return l_h_line, r_h_line
end

local function add_dot_products(scene, l_h_line)
  local max_width = m.FRAME_WIDTH / 2 - 1
  local last_mob = l_h_line
  local dot_products = {}
  for _, arrays in ipairs(DOT_ARRAYS) do
    local m1, m2 = colored_matrix(arrays[1]), colored_matrix(arrays[2])
    local e1s, e2s = m1:get_entries().submobjects, m2:get_entries().submobjects
    local syms, pieces, moves = m.VGroup(), {}, {}
    for k = 1, #e1s do
      local sym = m.Tex(k == 1 and '=' or '+')
      local dot = m.Tex('\\cdot')
      syms:add(sym, dot)
      local t1, t2 = e1s[k]:copy(), e2s[k]:copy()
      moves[#moves + 1] = { e1s[k], t1 }
      moves[#moves + 1] = { e2s[k], t2 }
      pieces[#pieces + 1] = sym
      pieces[#pieces + 1] = m.VGroup(t1, dot, t2):arrange(m.RIGHT)
    end
    local result = m.VGroup(unpack(pieces)):arrange(m.RIGHT)
    local dot_prod = m.VGroup(m1, m.Tex('\\cdot'), m2, result)
    dot_prod:arrange(m.RIGHT)
    if dot_prod:get_width() > max_width then dot_prod:set_width(max_width) end
    dot_prod:next_to(last_mob, m.DOWN, m.MED_SMALL_BUFF)
    last_mob = dot_prod
    dot_prod:to_edge(m.LEFT)
    local shown = m.VGroup(dot_prod[1], dot_prod[2], dot_prod[3])
    dot_products[#dot_products + 1] = { shown = shown, syms = syms, moves = moves }
  end
  for _, dp in ipairs(dot_products) do scene:add(dp.shown) end
  for _, dp in ipairs(dot_products) do
    local anims = { m.Write(dp.syms) }
    for _, mv in ipairs(dp.moves) do
      anims[#anims + 1] = m.TransformFromCopy(mv[1], mv[2], { path_arc = -math.pi / 6 })
    end
    anims[#anims + 1] = { run_time = 2 }
    scene:play(unpack(anims))
  end
  scene:wait()
end

-- itertools.permutations(range(3)), 1-based.
local PERMUTATIONS = { { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 }, { 3, 1, 2 }, { 3, 2, 1 } }

local function add_cross_product(scene, r_h_line)
  local m1, m2 = colored_matrix(CROSS_ARRAYS[1]), colored_matrix(CROSS_ARRAYS[2])
  local cross_product = m.VGroup(m1, m.Tex('\\times'), m2)
  cross_product:arrange(m.RIGHT)
  local by_index, syms, moves = { {}, {}, {} }, m.VGroup(), {}
  for _, perm in ipairs(PERMUTATIONS) do
    local a, b, c = perm[1], perm[2], perm[3]
    local e1, e2 = m1:get_entries()[b], m2:get_entries()[c]
    local t1, t2 = e1:copy(), e2:copy()
    moves[#moves + 1] = { e1, t1 }
    moves[#moves + 1] = { e2, t2 }
    local dot = m.Tex('\\cdot')
    syms:add(dot)
    local list = by_index[a]
    list[#list + 1] = m.VGroup(t1, dot, t2):arrange(m.RIGHT)
  end
  local result_entries = {}
  for a = 1, 3 do
    local prod1, prod2 = by_index[a][1], by_index[a][2]
    if a == 2 then prod1, prod2 = prod2, prod1 end
    prod2:arrange(m.LEFT)
    local minus = m.Tex('-')
    syms:add(minus)
    result_entries[a] = m.VGroup(prod1, minus, prod2):arrange(m.RIGHT)
  end
  local result = m.MobjectMatrix(result_entries)
  local equals = m.Tex('=')
  local full_cross_product = m.VGroup(cross_product, equals, result)
  full_cross_product:arrange(m.RIGHT)
  full_cross_product:scale(0.75)
  if full_cross_product:get_width() > m.FRAME_WIDTH / 2 - 0.4 then
    full_cross_product:set_width(m.FRAME_WIDTH / 2 - 0.4)
  end
  full_cross_product:next_to(r_h_line, m.DOWN, m.MED_SMALL_BUFF / 2)
  scene:play(m.Write(m.VGroup(cross_product, equals)))

  local brace = m.Brace(cross_product)
  local brace_text = brace:get_text('Only 3d')
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  local anims = { m.Write(result:get_brackets()), m.Write(syms) }
  for _, mv in ipairs(moves) do anims[#anims + 1] = m.TransformFromCopy(mv[1], mv[2]) end
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:wait()
  return result, brace_text
end

local function add_2d_cross_product(scene, only_3d_text)
  local h_line = m.DashedLine(m.ORIGIN, m.RIGHT * m.FRAME_WIDTH / 2)
  h_line:next_to(only_3d_text, m.DOWN, m.MED_SMALL_BUFF / 2)
  h_line:to_edge(m.RIGHT, 0)
  local m1, m2 = colored_matrix(TWO_D_ARRAYS[1]), colored_matrix(TWO_D_ARRAYS[2])
  local cross_product = m.VGroup(m1, m.Tex('\\times'), m2)
  cross_product:arrange(m.RIGHT)
  local e = m1:get_entries().submobjects
  local f = m2:get_entries().submobjects
  local x1, x2, x3, x4 = e[1], e[2], f[1], f[2]
  local t = { x1:copy(), x2:copy(), x3:copy(), x4:copy() }
  local eq, dot1, minus, dot2 = m.Tex('='), m.Tex('\\cdot'), m.Tex('-'), m.Tex('\\cdot')
  local result = m.VGroup(eq, t[1], dot1, t[4], minus, t[3], dot2, t[2])
  result:arrange(m.RIGHT)
  local full_cross_product = m.VGroup(cross_product, result)
  full_cross_product:arrange(m.RIGHT)
  if full_cross_product:get_width() > m.FRAME_WIDTH / 2 - 0.4 then
    full_cross_product:set_width(m.FRAME_WIDTH / 2 - 0.4)
  end
  full_cross_product:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF / 2)

  scene:play(m.Create(h_line))
  scene:play(m.Write(cross_product))
  scene:play(m.Write(m.VGroup(eq, dot1, minus, dot2)), m.TransformFromCopy(x1, t[1]), m.TransformFromCopy(x2, t[2]),
    m.TransformFromCopy(x3, t[3]), m.TransformFromCopy(x4, t[4]))
  scene:wait()
  return m.VGroup(t[1], dot1, t[4], minus, t[3], dot2, t[2])
end

return function(scene)
  scene:section('Dot versus cross', { source = 304 })
  scene:clear()
  C.flat(scene)
  local l_h_line, r_h_line = add_t_chart(scene)
  add_dot_products(scene, l_h_line)
  local cross_result, only_3d_text = add_cross_product(scene, r_h_line)
  local two_d_result = add_2d_cross_product(scene, only_3d_text)

  local three_d_brace = m.Brace(cross_result)
  local two_d_brace = m.Brace(two_d_result)
  local vector = three_d_brace:get_text('Vector')
  local number = two_d_brace:get_text('Number')
  scene:play(m.GrowFromCenter(two_d_brace), m.Write(number))
  scene:wait()
  scene:play(m.GrowFromCenter(three_d_brace), m.Write(vector))
  scene:wait()
end
