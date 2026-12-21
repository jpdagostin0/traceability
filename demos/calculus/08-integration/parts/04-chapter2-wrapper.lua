-- Chapter2Wrapper: a frame for chapter 2, where distance was known and
-- velocity was wanted. The video fills the frame with chapter 2's footage:
-- GraphCarTrajectory's axes, the two-step distance function s(t) and a
-- velocity bump v(t) (rebuilt as a still in parts/wrapper.lua).
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('Chapter 2 in reverse', { source = 108 })
  scene:clear()
  local title, rect = W.frame()
  scene:add(title)
  scene:play(m.Create(rect))
  -- The footage in the screen: s(t) and the velocity bump the video shows.
  local axes, graph, label = W.trajectory()
  local v_graph = axes:get_graph(function(t) return 70 * math.exp(-((t - 5) / 0.85) ^ 2 / 2) end,
    { x_range = { 0, 10 }, color = V.VELOCITY_COLOR })
  local v_label = m.Tex('v(t)', { color = V.VELOCITY_COLOR })
  v_label:next_to(axes:c2p(5, 70), m.UP, m.SMALL_BUFF)
  local content = W.into(m.VGroup(axes, graph, label, v_graph, v_label), rect)
  scene:play(m.FadeIn(content))
  scene:wait(3)
end
