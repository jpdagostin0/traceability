-- DivergenceAtSlowFastPoint: a flow to the right that speeds up; around a
-- point, slow flow in and fast flow out still make the divergence positive.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Slow flow in, fast flow out', { source = 181 })
  scene:clear()
  local function func(p) return m.vec(3 * m.sigmoid(p[1]), 0, 0) end
  local field = m.VectorField(func, { length_func = function(n) return 0.1 + 0.4 * n / 4 end,
    min_magnitude = 0, max_magnitude = 3 })
  local circle = m.Circle({ color = m.WHITE })
  local slow_words, fast_words = m.TexText('Slow flow in'), m.TexText('Fast flow out')
  for i, word in ipairs({ slow_words, fast_words }) do
    word:add_background_rectangle()
    word:next_to(circle, i == 1 and m.LEFT or m.RIGHT)
  end
  local div_tex = m.Tex('\\text{div}\\,\\textbf{F}(x, y) > 0')
  div_tex:add_background_rectangle()
  div_tex:next_to(circle, m.UP)
  scene:add(field)
  scene:add_foreground_mobjects(circle, div_tex)
  -- begin_flow
  local _, flow = D.stream(func, { delta = 0.45, virtual_time = 1, min_magnitude = 0, max_magnitude = 3, warm_up = 3 })
  scene:add(flow)
  scene:wait(2)
  for _, word in ipairs({ slow_words, fast_words }) do
    scene:add_foreground_mobjects(word)
    scene:remove(word)
    scene:play(m.Write(word))
  end
  scene:wait(8)
end
