-- ShowLaplacian (_2019/diffyq/part2/wordy_scenes.py): the heat equation
-- gains the second derivatives in y and z; together they are the
-- Laplacian, nabla squared T.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The Laplacian', 871)
  local eq = C.d3_equation()
  eq:to_edge(m.UP, m.MED_SMALL_BUFF)
  local rp = eq[9]
  local parts = { eq[4], eq[6], eq[8] }
  local colors = { m.GREEN, m.RED, m.BLUE }
  local rp_spots = {}
  for k, part in ipairs(parts) do rp_spots[k] = rp:copy():next_to(part, m.RIGHT, 0.15) end
  rp:move_to(rp_spots[1])
  scene:add(eq[1], eq[2], eq[3], eq[4], rp)
  for k = 2, 3 do
    local rect = m.SurroundingRectangle(parts[k], { color = colors[k] })
    scene:play(m.Transform(rp, rp_spots[k]), m.FadeIn(parts[k], { shift = m.LEFT }), m.Write(eq[2 * k + 1]),
      m.Create(rect))
    scene:play(m.FadeOut(rect))
    scene:wait()
  end
  local group = m.VGroup(eq[4], eq[5], eq[6], eq[7], eq[8])
  local brace = m.Brace(group, m.DOWN)
  local laplacian = m.Tex('\\nabla^2 T', { font_size = 60 })
  laplacian:next_to(brace, m.DOWN)
  local name = m.TexText('“Laplacian”')
  name:next_to(laplacian, m.DOWN)
  scene:play(m.GrowFromCenter(brace))
  scene:play(m.Write(name))
  scene:play(m.TransformFromCopy(group, laplacian))
  scene:wait(3)
end
