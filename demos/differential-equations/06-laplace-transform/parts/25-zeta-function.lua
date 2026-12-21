-- The zeta function's graph (from another video, laid in by editing): poles
-- hold hidden information. The video shows zeta'/zeta over the s-plane, a
-- row of spikes up the imaginary direction (the pole at s = 1 and the
-- zeros of zeta at 1/2 + i gamma).
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE. The graph is
-- drawn from the poles' locations (1, and the first five zeros of zeta),
-- the shape that matters here.
local m = require 'manim'
local L = require 'parts.laplace'

local GAMMAS = { 14.1347, 21.0220, 25.0109, 30.4249, 32.9351 }

--- A function with simple poles where zeta'/zeta has them (in this range).
local function poles(a, b)
  local re, im = L.cdiv(1, 0, a - 1, b)
  for _, g in ipairs(GAMMAS) do
    local r1, i1 = L.cdiv(1, 0, a - 0.5, b - g)
    re, im = re + r1, im + i1
  end
  return re, im
end

return function(scene)
  scene:section('Hidden information in poles', { source = 1347 })
  scene:clear()
  local plane = L.plane({ -1, 3 }, { -1, 35 }, { width = 4, labels = false })
  plane:move_to(m.ORIGIN)
  local graph = m.get_complex_graph(plane, poles, { resolution = { 41, 181 }, max_height = 5, mesh_resolution = { 9, 37 } })
  local formula = L.tex('\\frac{\\zeta\'({s})}{\\zeta({s})} = -\\sum_{p \\text{ prime}} \\sum_{k=1}^\\infty \\frac{\\ln p}{p^{k{s}}}',
    { font_size = 40 }):to_corner(m.UR, m.MED_SMALL_BUFF):add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 })
  formula:fix_in_frame()
  L.reorient(scene, -60, 70, { 0, -6, 1 }, 16)
  scene:add(plane)
  scene:play(m.FadeIn(graph))
  scene:play(m.Write(formula))
  L.reorient(scene, -20, 75, { 0.5, 4, 1.5 }, 14, 9)
end
