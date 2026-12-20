-- ShearCurl: a flow that is slow below and fast above; a twig dropped in it
-- turns clockwise.
--
-- Change: the last wait is 9 s instead of 16, to keep the video's pace.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function func(p) return m.vec(0.5 * p[2], 0, 0) end

return function(scene)
  scene:section('Shear', { source = 297 })
  scene:clear()
  local field = m.VectorField(func, D.vector_field_config)
  table.sort(field.submobjects, function(a, b) return a:get_length() < b:get_length() end)
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  local _, flow = D.stream(func, { virtual_time = 1 })
  scene:add(flow)
  scene:wait(3)
  scene:wait(2)

  -- comment_on_relevant_region
  scene:section('Slow below, fast above', { source = 303 })
  local circle = m.Circle({ color = m.WHITE, radius = 0.75 })
  circle:next_to(m.ORIGIN, m.UP, m.LARGE_BUFF)
  scene:play(m.Create(circle))
  local words = { m.TexText('Slow flow below'), m.TexText('Fast flow above') }
  for i, word in ipairs(words) do
    word:add_background_rectangle({ buff = m.SMALL_BUFF })
    word:next_to(circle, i == 1 and m.DOWN or m.UP)
    scene:add_foreground_mobjects(word)
    scene:remove(word)
    scene:play(m.Write(word))
    scene:wait()
  end
  local twig = m.Rectangle({ height = 0.8 * 2 * 0.75, width = m.SMALL_BUFF, stroke_width = 0,
    fill_color = m.GREY_BROWN, fill_opacity = 1 })
  twig:add(m.Dot(twig:get_center()))
  twig:move_to(circle)
  scene:play(m.FadeIn(twig, { shift = m.UP }))
  scene:remove(twig)
  local turning = m.always_rotate(twig, { rate = -math.pi / 2 })
  scene:add_foreground_mobjects(turning)
  scene:wait(9)
end
