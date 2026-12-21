-- HowToThinkVectorsVsPoint: one vector as an arrow, a set of vectors as
-- points, in Randolph's thought bubble.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Arrows or points?', { source = 336 })
  scene:clear()
  -- Sizes measured on the video: Randy about 2 units tall, the cloud
  -- about 7.8 x 2.7.
  local randy = m.Randolph({ height = 2 }):to_corner(m.DL)
  local room = m.Rectangle({ width = 5.5, height = 1.3, stroke_width = 0 })
  local bubble = randy:get_bubble(room, { kind = 'thought' })
  local text1 = m.TexText('Think of individual vectors as arrows')
  local text2 = m.TexText('Think of sets of vectors as points')
  for _, text in ipairs({ text1, text2 }) do text:to_edge(m.UP) end

  local single_vector = m.Vector({ 2, 1 })
  local vector_group = m.VGroup()
  for k = 0, 4 do vector_group:add(m.Vector({ -2 + k, 1 })) end
  -- bubble.position_mobject_inside: centred in the bubble.
  for _, mob in ipairs({ single_vector, vector_group }) do
    if mob:get_width() > room:get_width() then mob:set_width(room:get_width()) end
    mob:move_to(bubble.content:get_center())
  end
  local dots = m.VGroup()
  for _, v in ipairs(vector_group.submobjects) do dots:add(m.Dot(v:get_end())) end

  scene:add(randy)
  randy:change_mode('pondering')
  scene:play(m.ShowCreation(bubble.shape))
  scene:play(m.FadeIn(text1))
  scene:play(m.ShowCreation(single_vector))
  scene:wait(3)
  scene:play(m.Transform(text1, text2), m.Transform(single_vector, vector_group))
  scene:remove(single_vector)
  scene:add(vector_group)
  scene:wait()
  scene:play(m.Transform(vector_group, dots))
  scene:wait()
end
