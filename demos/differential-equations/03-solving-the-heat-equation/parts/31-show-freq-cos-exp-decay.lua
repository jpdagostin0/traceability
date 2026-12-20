-- ShowFreq1CosExpDecay and CompareFreqDecays1to2
-- (_2019/diffyq/part3/temperature_graphs.py, wordy_scenes.py): the cosine
-- surface of frequency 2 pi / 10 with its time slice sweeping back, then
-- frequencies 1 and 2 side by side on two screens: doubling the frequency
-- makes the decay four times as fast. The screens show the two
-- ShowFreqNCosExpDecay renders, turned to look 3D as in AddMultipleSolutions.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'
local MS = require 'parts.manipulate-surface'

local TAU = 2 * math.pi

-- get_formula: cos(f x) e^{-alpha f^2 t}.
local function formula(freq)
  local f = '{\\textcolor{' .. MS.OMEGA_HEX .. '}{' .. freq .. '}}'
  return m.Tex(H.c('\\cos\\left(' .. f .. ' \\cdot {x}\\right) e^{-\\alpha \\cdot ' .. f .. '^2 \\cdot {t}}'))
end

return function(scene)
  H.begin(scene, 'Frequency one', 687, { three_d = true })
  local axes, y_axis = MS.setup_axes()
  local tr = MS.trackers(0, TAU / 10)
  local f = MS.func(tr)
  local surface = TG.get_surface(axes, f, { fine = 2 })
  local plane = TG.get_const_time_plane(axes, tr.t)
  local graph = MS.graph(axes, tr, { stroke_width = 5 })
  scene:add(axes, y_axis, surface, plane, graph)
  scene:set_camera_orientation({ phi = 80 * H.DEG, theta = -85 * H.DEG, zoom = 0.6, focus = { 0, 6, -0.3 } })
  scene:begin_ambient_camera_rotation(0.01)
  scene:play(m.ChangeValue(tr.t, 15, { rate_func = m.linear }), { run_time = 10.5 })
  scene:stop_ambient_camera_rotation()

  -- CompareFreqDecays1to2
  H.begin(scene, 'Frequency one against two', 698)
  local background = m.FullScreenFadeRectangle({ fill_color = m.GREY_E, fill_opacity = 1 })
  local screens = m.VGroup()
  for _ = 1, 2 do
    screens:add(m.ScreenRectangle({ height = 4, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 1,
      color = m.WHITE }))
  end
  screens:arrange(m.RIGHT)
  screens:set_width(m.FRAME_WIDTH - 1)
  local t = m.ValueTracker(0)
  scene:add(background, screens)
  for i, freq in ipairs({ 1, 2 }) do
    local trk = { phi = m.ValueTracker(0), omega = m.ValueTracker(freq * TAU / 10), t = t }
    local a, ya = MS.setup_axes()
    local panel = m.VGroup(a, ya)
    local s = TG.get_surface(a, MS.func(trk), { fine = 2 })
    panel:add(s)
    TG.orient_three_d_mobject(panel, 80 * H.DEG, -85 * H.DEG)
    panel:set_height(screens[i]:get_height() * 0.8)
    panel:move_to(screens[i])
    local slice = MS.graph(a, trk, { stroke_width = 4 })
    local tplane = TG.get_const_time_plane(a, t, { opacity = 0.15 })
    scene:add(panel, tplane, slice)
    local fml = formula(freq)
    fml:next_to(screens[i], m.UP)
    scene:add(fml)
  end
  scene:play(m.ChangeValue(t, 15, { rate_func = m.linear }), { run_time = 8 })
end
