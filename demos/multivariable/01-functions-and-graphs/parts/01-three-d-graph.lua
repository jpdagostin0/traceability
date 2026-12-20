-- Opening: the 3D graph the video talks about, drawn on its axes while the
-- camera turns. No scene code exists for this Khan Academy video; built
-- from the captions in the manim style (see parts/graph.lua).
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene, ctx)
  scene:section('Three-dimensional graphs', { source = 0 })
  scene:clear()
  scene:set_camera_orientation(G.VIEW)
  local axes, labels = G.axes()
  local graph = G.graph(axes)
  ctx.axes, ctx.labels, ctx.graph = axes, labels, graph

  local title = G.hud(m.TexText('Three-dimensional graphs', { font_size = 44 }))
  title:to_corner(m.UL)
  scene:play(m.Write(title), m.Create(axes, { run_time = 2 }), m.Write(labels))
  scene:play(m.Create(graph[1], { run_time = 2 }), m.Create(graph[2], { lag_ratio = 0.02, run_time = 2 }))
  scene:begin_ambient_camera_rotation(0.06)
  scene:wait(1.5)
  scene:stop_ambient_camera_rotation()
  scene:play(m.FadeOut(title, { run_time = 0.5 }))
  ctx.title = nil
end
