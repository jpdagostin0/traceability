-- ShowCrossProductFormula: the formula for v cross w, each product of
-- coordinates moving into place.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- itertools.permutations(range(3)) (1-based) and their signs.
local PERMUTATIONS = {
  { 1, 2, 3, 1 }, { 1, 3, 2, -1 }, { 2, 1, 3, -1 }, { 2, 3, 1, 1 }, { 3, 1, 2, 1 }, { 3, 2, 1, -1 },
}

return function(scene)
  scene:section('A formula to memorize', { source = 405 })
  scene:clear()
  C.flat(scene)
  local colors = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR }
  local matrices = {}
  for k, s in ipairs({ 'v', 'w' }) do
    local mx = m.Matrix({ s .. '_1', s .. '_2', s .. '_3' })
    for i, entry in ipairs(mx:get_entries().submobjects) do entry:set_color(colors[i]) end
    matrices[k] = mx
  end
  local m1, m2 = matrices[1], matrices[2]
  local cross_product = m.VGroup(m1, m.Tex('\\times'), m2)
  cross_product:arrange(m.RIGHT)
  cross_product:shift(m.LEFT * 2)

  local entry_dicts = { {}, {}, {} }
  local movement_sets = {}
  for _, perm in ipairs(PERMUTATIONS) do
    local a, b, c, sign = perm[1], perm[2], perm[3], perm[4]
    local e1, e2 = m1:get_entries()[b], m2:get_entries()[c]
    local t1, t2 = e1:copy(), e2:copy()
    local dot = m.Tex('\\cdot')
    local syms = m.VGroup(dot)
    local cross_entry
    if sign < 0 then
      local minus = m.Tex('-')
      syms:add(minus)
      cross_entry = m.VGroup(minus, t2, dot, t1)
      entry_dicts[a].negative = cross_entry
    else
      cross_entry = m.VGroup(t1, dot, t2)
      entry_dicts[a].positive = cross_entry
    end
    cross_entry:arrange(m.RIGHT, 0.1)
    movement_sets[#movement_sets + 1] = { e1, t1, e2, t2, syms }
  end
  local rows = {}
  for a = 1, 3 do
    rows[a] = m.VGroup(entry_dicts[a].positive, entry_dicts[a].negative):arrange(m.RIGHT)
  end
  local result = m.MobjectMatrix(rows)
  local equals = m.Tex('='):next_to(cross_product, m.RIGHT)
  result:next_to(equals, m.RIGHT)

  scene:play(m.FadeIn(cross_product))
  scene:play(m.Write(equals), m.Write(result:get_brackets()))
  scene:wait()
  movement_sets[3], movement_sets[4] = movement_sets[4], movement_sets[3]
  for _, set in ipairs(movement_sets) do
    local e1, t1, e2, t2, syms = set[1], set[2], set[3], set[4], set[5]
    local e1_saved, e2_saved = e1:copy(), e2:copy()
    scene:play(e1:animate():scale(1.5), e2:animate():scale(1.5))
    scene:play(m.TransformFromCopy(e1, t1), m.TransformFromCopy(e2, t2), m.Write(syms),
      m.Transform(e1, e1_saved), m.Transform(e2, e2_saved), { path_arc = -math.pi / 2 })
  end
  scene:wait()
end
