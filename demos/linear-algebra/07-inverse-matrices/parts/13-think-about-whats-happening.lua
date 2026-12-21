-- ThinkAboutWhatsHappening: a pondering Randolph holding a 3x3 system in his head.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Think about what is happening', { source = 179 })
  -- The video zooms into the bubble onto the A x = v plane of LookForX
  -- (its green screen): keep that scene to bring it back after the zoom.
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  local randy = m.Randolph():to_corner(m.DL)
  local content = m.VGroup(m.Tex('3x + 1y + 4z = 1'), m.Tex('5x + 9y + 2z = 6'), m.Tex('5x + 3y + 5z = 8'))
  content:arrange(m.DOWN, nil, { aligned_edge = m.RIGHT })
  local bubble = randy:get_bubble(content, { kind = 'thought' })
  scene:add(randy)
  scene:play(m.ApplyMethod(randy, function(r) r:change_mode('pondering') end))
  scene:play(m.ShowCreation(bubble.shape))
  scene:play(m.Write(bubble.content, { run_time = 2 }))
  scene:play(m.Blink(randy))
  scene:wait()
  local everything = m.VGroup(randy, bubble)
  scene:play(m.ApplyMethod(everything, function(e) e:shift(m.DOWN * 2):scale(5) end),
    m.ApplyMethod(bubble.content, function(c) c:set_color(m.BLACK) end), { run_time = 2 })
  local fades = { m.FadeOut(everything) }
  for _, mob in ipairs(saved) do fades[#fades + 1] = m.FadeIn(mob) end
  scene:play(unpack(fades))
  scene:wait(7)
end
