-- The span example again, thought of as points (the video shows it between
-- HowToThinkVectorsVsPoint and the 3D scenes; no class in chapter2.py, so
-- rebuilt from VectorScene pieces): for most pairs the span is the whole
-- sheet of the plane, and when they line up, a line.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The span as points', { source = 345 })
  scene:clear()
  scene:lock_in_faded_grid()
  local v = scene:add_vector({ 1, 2 }, { color = C.V_COLOR, animate = false })
  local w = scene:add_vector({ 3, -1 }, { color = C.W_COLOR, animate = false })
  local sheet = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.PINK, fill_opacity = 0.3 })
  scene:play(m.FadeIn(sheet, { run_time = 2 }))
  scene:wait(2)
  local line = m.Line({ -2, -4, 0 }, { 2, 4, 0 }, { color = m.PINK, stroke_width = 6 })
  scene:play(m.FadeOut(sheet), m.Transform(w, m.Vector({ 0.5, 1 }, { color = C.W_COLOR })))
  scene:play(m.ShowCreation(line, { run_time = 2 }))
  scene:wait(3)
end
