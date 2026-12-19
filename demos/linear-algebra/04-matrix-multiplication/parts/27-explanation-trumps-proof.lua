-- ExplanationTrumpsProof: good explanation > symbolic proof.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A good explanation', { source = 559 })
  scene:clear()
  local greater = m.Tex('>')
  greater:shift(m.RIGHT)
  local explanation = m.TexText('Good explanation', { color = m.BLUE })
  local proof = m.TexText('Symbolic proof', { color = m.LIGHT_BROWN })
  explanation:next_to(greater, m.LEFT)
  proof:next_to(greater, m.RIGHT)
  scene:play(m.Write(explanation), m.Write(greater), m.Write(proof), { run_time = 1 })
  scene:play(m.ApplyMethod(explanation, function(c) c:scale(1.5, { about_edge = m.RIGHT }) end),
    m.ApplyMethod(proof, function(c) c:scale(0.7, { about_edge = m.LEFT }) end))
  scene:wait()
end
