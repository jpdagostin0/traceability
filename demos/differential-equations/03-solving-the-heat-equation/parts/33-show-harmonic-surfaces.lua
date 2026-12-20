-- ShowHarmonicSurfaces (_2019/diffyq/part3/temperature_graphs.py): the
-- solution surfaces cos(n (pi / L) x) e^{-alpha (n pi / L)^2 t} for
-- n = 1, 2, ...: an infinite family satisfying both the PDE and the
-- boundary condition, the higher ones dying off faster.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local MS = require 'parts.manipulate-surface'

local PI = math.pi

-- get_formula(n_str)
local function formula(n_str)
  local n = '{\\textcolor{' .. MS.OMEGA_HEX .. '}{' .. n_str .. '}}'
  local piL = '{\\textcolor{' .. MS.OMEGA_HEX .. '}{\\pi / L}}'
  local f = m.Tex(H.c('\\cos\\left(' .. n .. '(' .. piL .. '){x}\\right) e^{-\\alpha (' .. n .. piL .. ')^2 {t}}'))
  f:to_edge(m.UP)
  f:fix_in_frame()
  return f
end

return function(scene)
  H.begin(scene, 'An infinite family of solutions', 746, { three_d = true })
  local axes, y_axis = MS.setup_axes()
  local tr = MS.trackers(0, PI / 10)
  local surface = MS.surface(axes, tr)
  local graph = MS.graph(axes, tr)
  scene:add(axes, y_axis, surface, graph)
  scene:set_camera_orientation({ phi = 82 * H.DEG, theta = -80 * H.DEG, zoom = 0.6, focus = { 0, 6, -0.3 } })
  scene:begin_ambient_camera_rotation(0.01)
  local f = formula('1')
  scene:add(f)
  scene:wait(2)
  for n = 2, 7 do
    local new = formula(n > 5 and 'n' or tostring(n))
    scene:play(m.FadeTransform(f, new), m.ChangeValue(tr.omega, n * PI / 10))
    f = new
    scene:wait(n == 7 and 15 or 3)
  end
  scene:stop_ambient_camera_rotation()
end
