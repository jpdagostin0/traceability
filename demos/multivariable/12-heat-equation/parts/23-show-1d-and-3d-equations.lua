-- Show1DAnd3DEquations (_2019/diffyq/part2/wordy_scenes.py): the heat
-- equation in one dimension, then beside it in three, whose right-hand side
-- is sometimes written as nabla squared T.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'One dimension and three', 457)
  local d1, d3 = C.d1_group(), C.d3_group()
  local groups = m.VGroup(d1, d3)
  groups:arrange(m.RIGHT, 1.0)
  groups:set_width(math.min(groups:get_width(), 13.5))
  groups:to_edge(m.UP)
  local d1_final = d1:copy()
  d1:center():to_edge(m.UP)

  local d3_rhs = m.VGroup(d3[2][4], d3[2][5], d3[2][6], d3[2][7], d3[2][8])
  local brace = m.Brace(d3_rhs, m.DOWN)
  local nabla_words = m.TexText('Sometimes written as')
  nabla_words:set_width(math.min(nabla_words:get_width(), brace:get_width()))
  nabla_words:next_to(brace, m.DOWN)
  local nabla = C.tex({ '\\nabla^2 {T}' })
  nabla:next_to(nabla_words, m.DOWN)

  scene:play(m.Write(d1[1]), m.FadeIn(d1[2], { shift = m.UP }), { run_time = 1 })
  scene:wait()
  scene:play(m.Transform(d1, d1_final), m.FadeIn(d3, { shift = m.LEFT }))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(nabla_words), m.TransformFromCopy(d3_rhs, nabla), { run_time = 1 })
end
