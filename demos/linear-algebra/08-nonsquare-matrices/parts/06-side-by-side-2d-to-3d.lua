-- PlaneStartState, ShowSideBySide2dTo3d and AnimationLaziness: the input
-- plane on the left, the output in space on the right, and the inputs never
-- move over to the outputs. ShowSideBySide2dTo3d is not in footnote2.py;
-- this part redraws it: a vector sweeping round the input plane and its
-- image in space.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local THETA, ZOOM = -60 * m.DEGREES, 0.55

return function(scene)
  scene:section('Input space beside output space', { source = 60 })
  local panel, at = C.input_panel({ -4.4, -0.6, 0 }, 0.6, 3)
  panel:fix_in_frame()
  local title = C.hud_title('Input space'):move_to({ -4.4, 3.4, 0 })
  local out_title = C.hud_title('Output in 3d'):move_to({ 3.2, 3.4, 0 })
  local labels = m.VGroup(
    m.Tex('\\hat{\\imath}', { color = C.X_COLOR, font_size = 36 }):next_to(panel.i_hat, m.DOWN, 0.1),
    m.Tex('\\hat{\\jmath}', { color = C.Y_COLOR, font_size = 36 }):next_to(panel.j_hat, m.LEFT, 0.1)
  ):fix_in_frame()
  scene:move_camera({ theta = THETA, zoom = ZOOM, focus = C.focus_right_of(3.2, THETA, ZOOM), run_time = 1.5,
    added_anims = { m.FadeIn(panel), m.FadeIn(title), m.FadeIn(out_title) } })
  scene:play(m.Write(labels))
  scene:wait()

  -- A vector going round the input plane, and where it lands.
  local s = m.ValueTracker(0)
  local function v() local a = s:get_value() return { 2 * math.cos(a) + 0.5, 1.5 * math.sin(a) + 0.5 } end
  local input_vector = m.always_redraw(function()
    local p = v()
    return m.Arrow(at(0, 0), at(p[1], p[2]), { buff = 0, color = m.YELLOW, tip_length = 0.2, stroke_width = 5 })
      :fix_in_frame()
  end)
  local output_vector = m.always_redraw(function()
    return m.Vector(C.apply(C.M32, v()), { color = m.YELLOW, tip_length = 0.3 })
  end)
  scene:add(input_vector, output_vector)
  scene:play(m.ChangeValue(s, math.pi, { run_time = 2.5, rate_func = m.linear }))

  scene:section('Not just animation laziness', { source = 66 })
  local laziness = C.hud_title('But there is some animation laziness...', { font_size = 48 })
  laziness.background_rectangle:set_fill(m.BLACK, 1)
  laziness.background_rectangle:stretch_to_fit_width(m.FRAME_WIDTH + 1)
  laziness.background_rectangle:stretch_to_fit_height(m.FRAME_HEIGHT + 1)
  laziness:move_to(m.ORIGIN)
  scene:add(laziness)
  scene:wait(2.5)
  scene:remove(laziness)

  scene:section('Separate, unconnected spaces', { source = 71 })
  scene:play(m.ChangeValue(s, 3 * math.pi, { run_time = 8, rate_func = m.linear }))
  scene:wait()
end
