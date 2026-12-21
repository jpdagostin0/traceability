-- GeneralMultiplication: the same reasoning with letters, giving the
-- general formula for a 2x2 product.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local V = require 'parts.12-more-complicated-example-visually'
local N = require 'parts.13-more-complicated-example-numerically'

local function get_result()
  local entries = {}
  for k, s in ipairs({ { 'a', 'e', 'b', 'g' }, { 'a', 'f', 'b', 'h' }, { 'c', 'e', 'd', 'g' }, { 'c', 'f', 'd', 'h' } }) do
    local mob = m.Tex(s[1], s[2], '+', s[3], s[4])
    mob[1]:set_color(m.PINK)
    mob[4]:set_color(m.PINK)
    local color = (k % 2 == 1) and m.X_COLOR or m.Y_COLOR
    mob[2]:set_color(color)
    mob[5]:set_color(color)
    entries[k] = mob
  end
  return { { entries[1], entries[2] }, { entries[3], entries[4] } }
end

local function get_matrices(scene, result)
  local m1, m2, comp = V.get_matrices()
  scene:add(m1, m2, m1.label, m2.label, comp)
  local function letters(matrix, chars)
    local targets = m.VGroup()
    for k, entry in ipairs(matrix:get_entries().submobjects) do
      local t = m.Tex(chars:sub(k, k))
      t:move_to(entry)
      t:set_color(entry:get_color())
      targets:add(t)
    end
    return targets
  end
  local m1_entries, m2_entries = m1.matrix:get_entries(), m2.matrix:get_entries()

  local words = m.TexText('This method works generally')
  scene:play(m.Write(words, { run_time = 2 }))
  scene:play(m.Transform(m1_entries, letters(m1.matrix, 'efgh'), { lag_ratio = 0.5 }))
  scene:play(m.Transform(m2_entries, letters(m2.matrix, 'abcd'), { lag_ratio = 0.5 }))
  scene:wait()

  local new_comp = m.MobjectMatrix({ { result[1][1]:copy(), result[1][2]:copy() }, { result[2][1]:copy(), result[2][2]:copy() } },
    { h_buff = 2.7 }) -- 2016's h_buff 1 between entries' edges
  new_comp:next_to(comp.equals, m.RIGHT)
  new_comp:get_entries():set_color(m.BLACK)
  local anims = { m.Transform(comp.matrix:get_brackets(), new_comp:get_brackets()) }
  local q_marks = comp.matrix:get_entries().submobjects
  for k, entry in ipairs(new_comp:get_entries().submobjects) do
    anims[#anims + 1] = q_marks[k]:animate():move_to(entry)
  end
  scene:play(unpack(anims))
  scene:wait()
  scene:play(m.FadeOut(words))
  return m1, m2, comp
end

return function(scene)
  scene:section('With variable entries', { source = 356 })
  scene:clear()
  local result = get_result()
  N.construct(scene, function(s) return get_matrices(s, result) end, result, { { 374, 382 }, { 402, 408 } },
    { V.t_matrix1, V.t_matrix2 })
end
