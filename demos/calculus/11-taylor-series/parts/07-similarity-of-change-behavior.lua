-- SimilarityOfChangeBehavior: dots and tangent lines riding cos(x) and
-- its quadratic approximation away from 0 change in step.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Q = require 'parts.quadratic'
local G = require 'parts.graph'

return function(scene)
  scene:section('Changing alike', { source = 369 })
  scene:clear()
  local colors = { m.YELLOW, m.WHITE }
  local max_x = math.pi / 2
  local p = Q.new()
  Q.setup_axes(scene, p)
  local cosine_graph = G.graph(p, math.cos, p.colors[1])
  local quadratic_graph = Q.get_quadratic_graph(p)
  local graphs = { cosine_graph, quadratic_graph }
  local dots = m.VGroup()
  for i, graph in ipairs(graphs) do
    local dot = m.Dot(G.point(p, 0, graph), { color = colors[i] })
    dot.graph = graph
    dots:add(dot)
  end
  local function dot_anims(run_time)
    local anims = {}
    for i, graph in ipairs(graphs) do
      anims[i] = m.UpdateFromAlphaFunc(dots[i], function(d, alpha)
        d:move_to(G.point(p, max_x * alpha, graph))
      end, { run_time = run_time })
    end
    return anims
  end
  local tangent_lines = m.VGroup(Q.get_tangent_line(p, 0, graphs[1], colors[1]),
    Q.get_tangent_line(p, 0, graphs[2], colors[2]))
  scene:add(cosine_graph, quadratic_graph)
  scene:play(m.FadeIn(dots))
  scene:play(unpack(dot_anims(3)))
  scene:play(m.FadeIn(tangent_lines), m.FadeOut(dots))
  for i = 1, 2 do dots[i]:move_to(G.point(p, 0, graphs[i])) end
  local anims = dot_anims(6)
  anims[3] = Q.get_tangent_line_change_anim(p, tangent_lines[1], max_x, graphs[1], { run_time = 6 })
  anims[4] = Q.get_tangent_line_change_anim(p, tangent_lines[2], max_x, graphs[2], { run_time = 6 })
  scene:play(unpack(anims))
  scene:play(m.FadeOut(tangent_lines), m.FadeOut(dots))
  scene:wait()
end
