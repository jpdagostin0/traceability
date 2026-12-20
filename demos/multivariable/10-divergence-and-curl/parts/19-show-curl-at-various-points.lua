-- ShowCurlAtVariousPoints: on the four-swirl field and its flow, a probe
-- reads curl F(x, y) at several points.
--
-- Change: the probe moves in 2 s and pauses 1 s (3 s and 2 s in the
-- original), to keep the video's pace.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local SAMPLE_POINTS = {
  m.RIGHT * 4, m.UP * 2, m.LEFT * 4, m.DOWN * 2, m.ORIGIN, m.vec(3, 2, 0), m.vec(-3, 2, 0),
}

return function(scene)
  scene:section('Curl at various points', { source = 337 })
  scene:clear()
  local plane = m.NumberPlane()
  plane:add_coordinates()
  scene:add(plane)
  local field = m.VectorField(D.four_swirls_function, D.vector_field_config)
  field:set_opacity(0.75)
  table.sort(field.submobjects, function(a, b) return a:get_length() < b:get_length() end)
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  scene:wait()
  local _, flow = D.stream(D.four_swirls_function, { virtual_time = 5 })
  scene:add(flow)
  scene:wait(3)

  -- show_curl_at_points
  local curl_func = D.two_d_curl(D.four_swirls_function)
  local dot = m.Dot()
  local probe = m.always_redraw(function()
    local c = dot:get_center()
    local circle = m.Circle({ radius = 0.25, color = m.WHITE })
    circle:move_to(c)
    local label = m.VGroup(m.Tex('\\text{curl} \\, \\textbf{F}(x, y) = '),
      m.DecimalNumber(curl_func(c), { include_sign = true }))
    label:arrange(m.RIGHT, 0.05)
    label:add_background_rectangle({ buff = 0.025 })
    label:next_to(circle, m.UP, m.SMALL_BUFF)
    return m.VGroup(circle, label)
  end)
  scene:play(dot:animate():move_to(SAMPLE_POINTS[1]))
  scene:add_foreground_mobjects(dot, probe)
  scene:wait()
  for i = 2, #SAMPLE_POINTS do
    scene:play(dot:animate():move_to(SAMPLE_POINTS[i]), { run_time = 2 })
    scene:wait(1)
  end
  scene:wait(2)
end
