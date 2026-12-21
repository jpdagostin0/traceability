-- LengthOfDayGraph: hours of daylight over a year, a sine wave; solar
-- panels, summer and winter months, and the constants in the formula.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Hours of daylight', { source = 46 })
  scene:clear()
  local nums = function(a, b, step)
    local out = {}
    for k = a, b, step do out[#out + 1] = k end
    return out
  end
  local axes = m.GraphAxes({
    x_min = 0, x_max = 365, x_axis_width = 12, x_tick_frequency = 25, x_labeled_nums = nums(50, 364, 50),
    x_axis_label = 'Days since March 21', y_min = 0, y_max = 16, y_axis_height = 6, y_tick_frequency = 1,
    y_labeled_nums = nums(2, 14, 2), y_axis_label = 'Hours of daylight', graph_origin = m.LEFT * 6 + m.DOWN * 3,
  })
  local function graph_origin() return axes:c2p(0, 0) end

  -- add_graph
  local x_label, y_label = axes.x_axis_label_mob, axes.y_axis_label_mob
  axes.x_axis:remove(x_label)
  axes.y_axis:remove(y_label)
  x_label:shift_onto_screen()
  -- GraphScene put it above the tick marks, not the axis line.
  x_label:shift(m.UP * 0.2)
  scene:add(axes)
  local graph = axes:get_graph(function(x) return 2.7 * math.sin(2 * math.pi * x / 365) + 12.4 end,
    { color = m.GREEN, x_range = { 0, 365 } })
  -- The source's one string has a binary + (medium spaces around it).
  local graph_label = m.Tex('2.7', '\\sin', '(', '2\\pi', 'x', '/', '365', ')\\:+\\:', '12.4')
  graph_label:to_corner(m.UR):shift(m.LEFT)
  graph_label:get_part_by_tex('sin'):set_color(graph:get_color())
  graph_label:get_part_by_tex('x', { substring = false }):set_color(m.YELLOW)
  for _, label in ipairs({ y_label, x_label }) do
    scene:play(m.FadeIn(label, { run_time = 2, lag_ratio = 0.5 }))
  end
  scene:play(m.Create(graph, { rate_func = m.linear }),
    m.FadeIn(graph_label, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1), lag_ratio = 0.5 }), { run_time = 3 })
  scene:wait()

  -- show_solar_pannel
  scene:section('Solar panels', { source = 56 })
  local randy = m.Randolph():to_edge(m.DOWN)
  local function panel()
    local p = m.VGroup()
    for _ = 1, 6 do
      p:add(m.Rectangle({ height = 0.7, width = 0.25, fill_color = m.GREY_D, fill_opacity = 1, stroke_width = 1,
        stroke_color = m.GREY }))
    end
    p:arrange(m.RIGHT, m.SMALL_BUFF)
    p:center()
    return p
  end
  local panels = m.VGroup(panel(), panel(), panel())
  panels:arrange(m.DOWN)
  panels:rotate(4 * math.pi / 12, { axis = m.DOWN })
  panels:rotate(-math.pi / 6, { axis = m.OUT })
  -- RIGHT turned 4 pi / 12 about DOWN, then -pi / 3 about OUT.
  local side_vect = m.vec(0.5 * math.cos(-math.pi / 3), 0.5 * math.sin(-math.pi / 3), math.sin(4 * math.pi / 12))
  panels:next_to(randy:get_corner(m.UR), m.RIGHT)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change('thinking', panels:get_right()), m.FadeIn(panels, { run_time = 2, lag_ratio = 0.5 }))
  for _, angle in ipairs({ -math.pi / 4, math.pi / 4 }) do
    local turns = {}
    for i = 1, panels:len() do
      local a = 0.1 * (i - 1)
      turns[#turns + 1] = m.Rotate(panels[i], angle, { axis = side_vect, run_time = 2,
        rate_func = m.squish_rate_func(m.smooth, a, a + 0.8) })
    end
    scene:play(unpack(turns))
  end
  scene:play(m.Blink(randy))
  scene:play(m.FadeOut(randy), m.FadeOut(panels))

  -- set_color_summer_months
  scene:section('Summer and winter months', { source = 62 })
  local summer_rect = m.Rectangle({ stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.25 })
  summer_rect:replace(m.Line(graph_origin(), axes:c2p(365 / 2, 15.5)), nil, true)
  summer_rect:set_fill(m.YELLOW, 0.25)
  local winter_rect = m.Rectangle({ stroke_width = 0, fill_color = m.BLUE, fill_opacity = 0.25 })
  winter_rect:replace(m.Line(axes:c2p(365 / 2, 15.5), axes:c2p(365, 0)), nil, true)
  winter_rect:set_fill(m.BLUE, 0.25)
  for _, entry in ipairs({ { 'Summer', summer_rect }, { 'Winter', winter_rect } }) do
    local words = m.TexText(entry[1] .. ' \\\\ months'):move_to(entry[2])
    scene:play(m.FadeIn(entry[2]), m.Write(words, { run_time = 2 }))
  end
  scene:wait()

  -- mention_constants
  scene:section('The constants', { source = 73 })
  local constants = { graph_label:get_part_by_tex('2.7'), graph_label:get_part_by_tex('2\\pi'),
    graph_label:get_part_by_tex('365'), graph_label:get_part_by_tex('12.4') }
  local bumps = {}
  for i, constant in ipairs(constants) do
    local a = 0.1 * (i - 1)
    bumps[#bumps + 1] = m.ApplyFunction(function(c) return c:scale(0.9):shift(m.DOWN * m.SMALL_BUFF):set_color(m.RED) end,
      constant, { run_time = 3, rate_func = m.squish_rate_func(m.there_and_back, a, a + 0.7) })
  end
  scene:play(unpack(bumps))
  scene:wait()
end
