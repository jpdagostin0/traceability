-- SymbolicInversion: multiply both sides by A inverse to solve for x.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Solving with the inverse', { source = 319 })
  scene:clear()
  local words = m.TexText('Once you have this:')
  words:to_edge(m.UP, 2)
  local inv = m.Tex('A^{-1}')
  inv:set_color(m.GREEN)
  inv:next_to(words, m.RIGHT, nil, m.DOWN)
  local inv2 = inv:copy()

  local start = C.row({ 'A', C.vec('x'), '=', C.vec('v') })
  local interim = C.row({ 'A^{-1}', 'A', C.vec('x'), '=', 'A^{-1}', C.vec('v') })
  local A, x, eq, v = start[1], start[2], start[3], start[4]
  x:set_color(m.PINK)
  v:set_color(m.YELLOW)
  local interim_mobs = { inv, A, x, eq, inv2, v }
  local anims = { m.FadeOut(words) }
  for i, mob in ipairs(interim_mobs) do
    anims[#anims + 1] = m.Transform(mob, mob:copy():move_to(interim[i]))
  end

  scene:add(start)
  scene:play(m.Write(words), m.FadeIn(inv), { run_time = 1 })
  scene:wait()
  scene:play(unpack(anims))
  scene:wait()
  local product = m.VGroup(inv, A)
  local brace = m.Brace(product)
  local product_words = brace:get_text('The “do nothing” matrix')
  product_words:set_color(m.BLUE)
  scene:play(m.GrowFromCenter(brace), m.Write(product_words, { run_time = 1 }),
    m.ApplyMethod(product, function(p) p:set_color(m.BLUE) end))
  scene:wait()
  scene:play(m.FadeOut(product), m.FadeOut(brace), m.FadeOut(product_words))
  scene:wait()
  scene:play(m.ApplyMethod(m.VGroup(x, eq, inv2, v), function(g) g:center():to_edge(m.UP) end))
  scene:wait()
end
