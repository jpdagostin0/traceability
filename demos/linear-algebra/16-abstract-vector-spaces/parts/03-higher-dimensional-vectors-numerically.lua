-- HigherDimensionalVectorsNumerically: 4D, 5D and 100D vectors as lists of numbers.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Lists of numbers in any dimension', { source = 42 })
  scene:clear()
  local words = m.VGroup(m.TexText('4D vector'), m.TexText('5D vector'), m.TexText('100D vector'))
  words:arrange(m.RIGHT, m.LARGE_BUFF * 2)
  words:to_edge(m.UP)
  local vectors = m.VGroup(
    m.Matrix({ 3, 1, 4, 1 }),
    m.Matrix({ 5, 9, 2, 6, 5 }),
    m.Matrix({ 3, 5, 8, '\\vdots', 0, 8, 6 })
  )
  local colors = { m.YELLOW, m.MAROON_B, m.GREEN }
  for i = 1, 3 do
    vectors[i]:shift(m.RIGHT * words[i]:get_center()[1])
    words[i]:set_color(colors[i])
    vectors[i]:set_color(colors[i])
  end
  for i = 1, 3 do scene:play(m.FadeIn(words[i])) end
  scene:play(m.Write(vectors))
  scene:wait()
  for _, spec in ipairs({ { 1, 4, m.RIGHT }, { 3, 100, m.LEFT } }) do
    local v, dim, direction = vectors[spec[1]], spec[2], spec[3]
    local brace = m.Brace(v, direction)
    brace:move_to(v)
    local target = v:copy()
    target:next_to(brace, -direction)
    local text = m.TexText(string.format('%d numbers', dim))
    text:next_to(brace, direction)
    scene:play(m.Transform(v, target), m.GrowFromCenter(brace), m.Write(text))
    local entries = v:get_entries()
    local n = #entries.submobjects
    local anims = {}
    for i = 1, n do
      local e = entries[i]
      local a = (i - 1) / (2 * n)
      anims[#anims + 1] = m.ApplyMethod(e, function(c) c:scale(1.2):set_color(m.WHITE) end,
        { rate_func = m.squish_rate_func(m.there_and_back, a, a + 0.5), run_time = 2 })
    end
    scene:play(unpack(anims))
    scene:wait()
  end
end
