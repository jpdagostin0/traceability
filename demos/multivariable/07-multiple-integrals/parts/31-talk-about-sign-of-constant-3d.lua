-- TalkAboutSignOfConstant3D: f(r) = e^{cr^2} in 3D: c must be negative, and sets the spread.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/herschel.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- VariableCWithF, the same in 2D, follows as the video shows it.
-- Changes for the port: a 17 x 17 mesh (the source: 31 x 31); the graph is
-- clipped at height 1.5 where c > 0 makes it blow up.
local m = require 'manim'
local C = require 'parts.common'

local G = require 'parts.gauss'
local H = require 'parts.herschel'
local X = require 'parts.herschel_cutaways'
local exp = math.exp

return function(scene)
  C.start(scene, 'The sign of c', 1268)
  scene:set_camera_orientation(G.orient(20, 75, { focus = m.ORIGIN }))
  local axes = m.ThreeDAxes({ x_range = { -4, 4, 1 }, y_range = { -4, 4, 1 }, z_range = { 0, 1, 1 },
    width = 10, height = 10, z_length = 2, axis_config = { color = m.GREY_C } })
  axes:shift(-axes:c2p(0, 0, 0.5))
  scene:add(axes)

  local label = H.tex('f({r}) = e^{{c}{r}^2}', { font_size = 72 })
  label:next_to(m.ORIGIN, m.LEFT):to_edge(m.UP)
  label:fix_in_frame()
  local c_tracker = m.ValueTracker(-1)
  local get_c = function() return c_tracker:get_value() end
  local interval = m.NumberLine({ x_range = { -1, 1, 0.25 }, length = 3, tick_size = 0.05, include_tip = false })
  interval:add_numbers({ -1, 0, 1 }, { num_decimal_places = 1, font_size = 16, include_zero = true })
  interval:next_to(label, m.RIGHT, m.LARGE_BUFF):shift(0.5 * m.DOWN)
  interval:fix_in_frame()
  local c_group = m.always_redraw(function()
    local p = interval:n2p(get_c())
    local tip = m.Triangle({ fill_color = m.RED, fill_opacity = 1, stroke_width = 0 }):set_height(0.2):rotate(math.pi)
    tip:move_to(p, m.DOWN)
    local text = H.tex(string.format('{c} = %.2f', get_c()), { font_size = 36 }):next_to(tip, m.UP, m.SMALL_BUFF, m.LEFT)
    return m.VGroup(tip, text):fix_in_frame()
  end)

  local function z(x, y, c) return math.min(exp(c * (x * x + y * y)), 1.5) end
  local graph = m.always_redraw(function()
    local c = get_c()
    local surface = m.Surface(function(x, y) return axes:c2p(x, y, z(x, y, c)) end,
      { u_range = { -4, 4 }, v_range = { -4, 4 }, resolution = { 32, 32 }, color = m.BLUE_E, opacity = 0.5 })
    local mesh = m.SurfaceMesh(surface, { resolution = { 17, 17 }, stroke_color = m.WHITE, stroke_width = 0.5, stroke_opacity = 0.5 })
    local pts = {}
    for i = 0, 80 do
      local t = -4 + 8 * i / 80
      pts[#pts + 1] = axes:c2p(t, 0, z(t, 0, c))
    end
    return m.Group(mesh, surface, m.VMobject(pts, { color = m.RED, stroke_width = 2 }))
  end)
  scene:add(graph, interval, c_group, label)
  -- The ambient sway, frame.reorient(20 cos(0.1 t), 75), as slow camera moves.
  local values = { -0.5, -0.8, -0.3, 0.05, 0.1, -0.3, -1.0 }
  for i, value in ipairs(values) do
    if i == 4 then scene:section('c positive blows up', { source = 1275 }) end
    if i == 6 then scene:section('c must be negative', { source = 1283 }) end
    local theta = 20 * math.cos(0.1 * (scene.time + 4))
    scene:move_camera(G.orient(theta, 75, { run_time = 4, added_anims = { m.ChangeValue(c_tracker, value, { run_time = 4 }) } }))
    scene:wait()
  end

  scene:section('c sets the spread', { source = 1288 })
  C.cutaway(scene, function(s) X.variable_c(s, true) end)
end
