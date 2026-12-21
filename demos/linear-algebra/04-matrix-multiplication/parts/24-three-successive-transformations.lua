-- ThreeSuccessiveTransformations (and its AltParens and Simple variants):
-- C, then B, then A, whatever the parentheses say.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local T = {}

local c, s = math.cos(-math.pi / 6), math.sin(-math.pi / 6)
T.t_matrices = { { { 2, 1 }, { 1, 2 } }, { { c, s }, { -s, c } }, { { 1, 0 }, { 1, 1 } } }

function T.show(scene, symbols_str)
  local lt = C.lt(scene, { include_background_plane = false })
  local symbols = m.VGroup()
  local by_letter = {}
  for ch in symbols_str:gmatch('.') do
    local mob = m.Tex(ch)
    symbols:add(mob)
    by_letter[ch] = mob
  end
  symbols:arrange(m.RIGHT, 0.05)
  symbols:scale(1.5)
  symbols:to_edge(m.UP)
  symbols:add_background_rectangle()
  lt:add_foreground_mobject(symbols)

  local brace = m.Brace(by_letter.C, m.DOWN)
  local words = m.TexText('Apply this transformation')
  words:add_background_rectangle()
  words:next_to(brace, m.DOWN)
  local group = m.VGroup(brace, words)

  scene:play(m.Write(group, { run_time = 1 }))
  lt:add_foreground_mobject(group)
  local last = m.VectorizedPoint()
  for k, letter in ipairs({ 'C', 'B', 'A' }) do
    local sym = by_letter[letter]
    local shift = sym:get_center()[1] - brace:get_center()[1]
    scene:play(group:animate():shift(m.RIGHT * shift), m.ApplyMethod(sym, function(x) x:set_color(m.YELLOW) end),
      m.ApplyMethod(last, function(x) x:set_color(m.WHITE) end))
    lt:apply_transposed_matrix(T.t_matrices[k], { run_time = 1 })
    last = sym
  end
  scene:wait()
end

function T.run(scene)
  scene:section('Can you see why?', { source = 535 })
  -- The video plays the class's own A(BC) first, then (AB)C, then ABC.
  T.show(scene, 'A(BC)')
end

return T
