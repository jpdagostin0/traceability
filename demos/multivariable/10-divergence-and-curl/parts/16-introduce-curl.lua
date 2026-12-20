-- IntroduceCurl: the four-swirl field and its flow; arrows turning around
-- points where the flow rotates counterclockwise (curl F > 0) or clockwise
-- (curl F < 0), each pair singled out in turn.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

-- get_rotation_arrows: four quarter arcs around a circle `width` wide.
local function rotation_arrows(clockwise, color, stroke_width)
  local g = m.VGroup()
  local r, gap = 0.5, 0.2
  for k = 0, 3 do
    local a0 = k * math.pi / 2 + gap
    local arc = m.Arc({ radius = r, start_angle = a0, angle = math.pi / 2 - 2 * gap, color = color,
      stroke_width = stroke_width })
    arc:add_tip({ tip_length = 0.12 })
    g:add(arc)
  end
  if clockwise then g:flip(m.UP) end
  return g
end

return function(scene)
  scene:section('Curl', { source = 272 })
  scene:clear()
  local title = m.Title('Curl', { match_underline_width_to_text = true, scale_factor = 1.5 })
  title:add_background_rectangle()
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  scene:add_foreground_mobjects(title)

  -- show_vector_field
  local field = m.VectorField(D.four_swirls_function, D.vector_field_config)
  table.sort(field.submobjects, function(a, b) return a:get_length() < b:get_length() end)
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }))
  scene:wait()
  -- begin_flow
  local _, flow = D.stream(D.four_swirls_function, { virtual_time = 1 })
  scene:add(flow)
  scene:wait(3)

  -- show_rotation
  scene:section('Rotation', { source = 279 })
  local pulse = { m.ValueTracker(0), m.ValueTracker(0) }
  local groups = { {}, {} }
  local specs = {
    { u = 1, cw = false, points = { m.LEFT * 4, m.RIGHT * 4 }, pulse = pulse[1], group = groups[1] },
    { u = -1, cw = true, points = { m.UP * 2, m.DOWN * 2 }, pulse = pulse[2], group = groups[2] },
  }
  for _, spec in ipairs(specs) do
    for _, point in ipairs(spec.points) do
      local start
      local arrows = m.always_redraw(function()
        local t = m.scene_time() or start
        local a = spec.pulse:get_value()
        local g = rotation_arrows(spec.cw, m.interpolate_color(m.WHITE, m.PINK, a), 5 + 5 * a)
        g:rotate(spec.u * 30 * math.pi / 180 * (t - start), { about_point = m.ORIGIN })
        g:move_to(point)
        return g
      end)
      local label = m.Tex('\\text{curl} \\, \\textbf{F}', spec.u > 0 and '>' or '<', '0')
      label:add_background_rectangle()
      label:next_to(rotation_arrows(false):move_to(point), m.DOWN)
      scene:add_foreground_mobjects(label)
      scene:remove(label)
      start = scene.time
      local opacity = m.ValueTracker(0)
      local shown = m.always_redraw(function()
        local g = arrows.builder()
        g:set_opacity(opacity:get_value())
        return g
      end)
      scene:add(shown)
      scene:play(m.ChangeValue(opacity, 1), m.FadeIn(label))
      spec.group[#spec.group + 1] = point
    end
  end
  scene:wait(2)
  for _, spec in ipairs(specs) do
    -- FocusOn: a spotlight closing in on the first of the pair.
    local spot = m.Circle({ radius = 4, stroke_width = 0, fill_color = m.GREY, fill_opacity = 0 })
    spot:move_to(spec.points[1])
    local target = m.Circle({ radius = 0.6, stroke_width = 0, fill_color = m.GREY, fill_opacity = 0.4 })
    target:move_to(spec.points[1])
    scene:play(m.Transform(spot, target))
    scene:remove(spot)
    scene:play(m.ChangeValue(spec.pulse, 1, { run_time = 2, rate_func = m.there_and_back }))
    scene:wait()
  end
  scene:wait(6)
end
