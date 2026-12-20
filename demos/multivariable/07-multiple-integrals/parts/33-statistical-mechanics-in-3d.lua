-- StatisticalMechanicsIn3d: gas molecules bouncing in a box, and the 3D Gaussian.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- ThreeDExpression (the 3D density) is laid over it, as in the video.
-- Changes for the port: 60 molecules (the source: 200), moving in
-- straight lines reflected off the walls, computed in closed form.
local m = require 'manim'
local C = require 'parts.common'

local G = require 'parts.gauss'
local H = require 'parts.herschel'

--- A coordinate bouncing between 0 and 1.
local function bounce(p)
  p = p % 2
  return p > 1 and 2 - p or p
end

return function(scene)
  C.start(scene, 'Molecules in a gas', 1304)
  scene:set_camera_orientation(G.orient(20, 70, { zoom = 8 / 2, focus = m.vec(0.5, 0.5, 0.5) }))
  local cube = m.VGroup()
  local corners = {}
  for _, e in ipairs({
    { { 0, 0, 0 }, { 1, 0, 0 } }, { { 0, 1, 0 }, { 1, 1, 0 } }, { { 0, 0, 1 }, { 1, 0, 1 } }, { { 0, 1, 1 }, { 1, 1, 1 } },
    { { 0, 0, 0 }, { 0, 1, 0 } }, { { 1, 0, 0 }, { 1, 1, 0 } }, { { 0, 0, 1 }, { 0, 1, 1 } }, { { 1, 0, 1 }, { 1, 1, 1 } },
    { { 0, 0, 0 }, { 0, 0, 1 } }, { { 1, 0, 0 }, { 1, 0, 1 } }, { { 0, 1, 0 }, { 0, 1, 1 } }, { { 1, 1, 0 }, { 1, 1, 1 } },
  }) do
    cube:add(m.Line(m.vec(unpack(e[1])), m.vec(unpack(e[2])), { color = m.BLUE, stroke_width = 2 }))
  end
  scene:add(cube)
  local normal, uniform = H.normals(17)
  local balls = {}
  for i = 1, 60 do
    balls[i] = { p = { uniform(), uniform(), uniform() }, v = { normal(3) * 0.1, normal(3) * 0.1, normal(3) * 0.1 } }
  end
  local clock = m.ValueTracker(0)
  local dots = m.always_redraw(function()
    local t = clock:get_value()
    local g = m.VGroup()
    for _, b in ipairs(balls) do
      g:add(m.Dot(m.vec(bounce(b.p[1] + b.v[1] * t), bounce(b.p[2] + b.v[2] * t), bounce(b.p[3] + b.v[3] * t)),
        { color = m.BLUE_B, radius = 0.015 }))
    end
    return g
  end)
  scene:add(dots)
  local expr = H.tex('{1 \\over {\\sigma}^3 (2\\pi)^{3/2}} e^{-({x}^2 + {y}^2 + z^2) / 2 {\\sigma}^2}', { font_size = 48 })
  expr:to_corner(m.UL):fix_in_frame()
  scene:move_camera(G.orient(-20, nil, { run_time = 11, rate_func = m.linear, added_anims = {
    m.ChangeValue(clock, 11, { run_time = 11, rate_func = m.linear }),
  } }))
  scene:section('The same logic in 3D', { source = 1311 })
  scene:play(m.FadeIn(expr), m.ChangeValue(clock, 13, { run_time = 2, rate_func = m.linear }))
  scene:play(m.ChangeValue(clock, 17, { run_time = 4, rate_func = m.linear }))
end
