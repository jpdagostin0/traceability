-- ApproximateNearNewPoint: the quartic approximation slides along cos(x)
-- to pi, where the polynomial is written in powers of (x - pi).
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'
local Q = require 'parts.quadratic'
local C = require 'parts.cubic'

return function(scene)
  scene:section('Approximating near another point', { source = 592 })
  scene:clear()
  local p = C.new({ target_approx_centers = { math.pi / 2, math.pi } })
  Q.setup_axes(scene, p)
  local cosine_graph = G.graph(p, math.cos, p.colors[1])
  scene:add(cosine_graph)
  local quartic_graph = C.get_quartic_approximation(p, 0)
  local dot = m.Dot(p.axes:c2p(0, 1), { color = m.YELLOW })
  local targets = p.target_approx_centers
  local v_line = p.axes:get_vertical_line_to_graph(targets[#targets], cosine_graph,
    { line_class = 'DashedLine', color = m.YELLOW })
  local pi = p.x_axis_labels[2]
  pi:add_background_rectangle()
  scene:play(m.ReplacementTransform(cosine_graph:copy(), quartic_graph), m.DrawBorderThenFill(dot, { run_time = 1 }))
  local start = 0
  for i, target in ipairs(targets) do
    local a0 = start
    scene:play(
      m.UpdateFromAlphaFunc(quartic_graph, function(g, alpha)
        g:become(C.get_quartic_approximation(p, a0 + (target - a0) * alpha))
      end),
      m.UpdateFromAlphaFunc(dot, function(d, alpha)
        d:move_to(G.point(p, a0 + (target - a0) * alpha, cosine_graph))
      end),
      { run_time = ({ 3, 4, 4 })[i] })
    start = target
  end
  scene:play(m.Create(v_line))
  scene:add(pi)
  scene:wait()
  scene:section('Powers of x minus pi', { source = 604 })
  local parts = { 'P_{\\pi}(x)', '=', 'c_0' }
  for k = 1, 4 do
    parts[#parts + 1] = '+'
    parts[#parts + 1] = 'c_' .. k
    parts[#parts + 1] = '(x-\\pi)^' .. k
  end
  local poly_around_pi = m.Tex(unpack(parts))
  poly_around_pi[3]:set_color(p.colors[1])
  for k = 1, 4 do poly_around_pi[3 + 3 * k - 1]:set_color(p.colors[k + 1]) end
  poly_around_pi:scale(0.85)
  if poly_around_pi:get_width() > m.FRAME_WIDTH - 1 then poly_around_pi:set_width(m.FRAME_WIDTH - 1) end
  poly_around_pi:add_background_rectangle()
  poly_around_pi:to_corner(m.UL)
  local randy = m.Randolph():to_corner(m.DL)
  scene:play(m.FadeIn(poly_around_pi, { run_time = 4, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change('confused', poly_around_pi))
  scene:play(m.Blink(randy))
  scene:wait(2)
  scene:play(randy:animate():change('happy', poly_around_pi))
  scene:wait(2)
end
