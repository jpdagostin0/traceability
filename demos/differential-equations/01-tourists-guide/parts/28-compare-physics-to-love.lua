-- ComparePhysicsToLove and FramesComparingPhysicsToLove
-- (staging.py): the pendulum equation and the love equations side
-- by side: different laws, the same structure in phase space.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Physics and love', { source = 1341 })
  C.reset(scene)
  local ode = C.get_ode():to_edge(m.UP)
  local love = m.VGroup(C.get_love_equation(1), C.get_love_equation(2)):scale(0.5)
  love:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT }):move_to(m.DOWN)
  local arrow = m.DoubleArrow(love:get_top(), ode:get_bottom())
  scene:play(m.FadeIn(ode, { shift = m.DOWN }))
  scene:play(m.FadeIn(love, { shift = m.UP }))
  scene:wait()
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(ode[1])),
    m.ShowCreationThenDestruction(m.SurroundingRectangle(ode[4])))
  local hearts = m.VGroup()
  for _, eq in ipairs(love.submobjects) do hearts:add(eq[1].heart, eq[4]) end
  local rects = m.VGroup()
  for _, h in ipairs(hearts.submobjects) do rects:add(m.SurroundingRectangle(h)) end
  scene:play(m.ShowCreationThenDestruction(rects, { lag_ratio = 0.2 }))
  scene:wait()
  scene:play(m.Create(arrow))
  scene:wait(16)

  -- FramesComparingPhysicsToLove
  scene:section('Similar phase spaces', { source = 1367 })
  C.reset(scene)
  scene:add(C.grey_background())
  local frames = m.VGroup()
  for _ = 1, 2 do
    frames:add(m.ScreenRectangle({ height = 3.5, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 1,
      stroke_color = m.WHITE }))
  end
  frames:arrange(m.RIGHT, m.LARGE_BUFF):shift(m.DOWN)
  local ode2 = C.get_ode():next_to(frames[1], m.UP)
  if ode2:get_width() > frames[1]:get_width() then ode2:set_width(frames[1]:get_width()) end
  local love2 = m.VGroup(C.get_love_equation(1), C.get_love_equation(2)):scale(0.5)
  love2:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT }):next_to(frames[2], m.UP)
  -- Inside the frames: a few spirals of each field.
  local function spirals(frame, f)
    local g = m.VGroup()
    for _, s in ipairs({ { 1.2, 0 }, { 2.2, 0 }, { -0.6, 1.5 } }) do
      local path = m.flow_trajectory(f, m.vec(s[1], s[2], 0), 25, 250)
      local pts = {}
      for j = 0, #path / 3 - 1 do pts[#pts + 1] = m.vec(path[3 * j + 1], path[3 * j + 2], 0) end
      g:add(m.VMobject(pts, { color = m.BLUE, stroke_width = 1.5 }))
    end
    g:scale(0.55, { about_point = m.ORIGIN }):shift(frame:get_center())
    return g
  end
  local pend = spirals(frames[1], function(p) return m.vec(p[2], -math.sin(p[1]) * 1.75 - 0.2 * p[2], 0) end)
  local lov = spirals(frames[2], function(p) return m.vec(0.5 * p[2], -0.2 * p[2] - 0.3 * p[1], 0) end)
  scene:add(frames, ode2, love2, pend, lov)
  scene:wait(10)
end
