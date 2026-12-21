-- CoordinateSystemWalkthrough: the x- and y-axes, the origin, unit ticks
-- and the grid, then a vector's coordinates as walking instructions, both
-- ways (coordinates to arrow, arrow to coordinates).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function introduce_coordinate_plane(scene)
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -8, 8, 1 } })
  local x_axis, y_axis = plane.x_axis:copy(), plane.y_axis:copy()
  local axis_labels = plane:get_axis_labels()
  local x_label, y_label = axis_labels[1], axis_labels[2]
  local x_tick_marks = m.NumberLine({ x_range = { -10, 10, 1 } }).ticks
  local y_tick_marks = m.NumberLine({ x_range = { -8, 8, 1 } }).ticks:rotate(math.pi / 2, { about_point = m.ORIGIN })
  local tick_marks = m.VGroup(x_tick_marks, y_tick_marks)
  tick_marks:set_color(m.WHITE)
  local origin_words = m.TexText('Origin')
  origin_words:shift(m.UP * 2 + m.LEFT * 2)
  local dot = m.Dot(m.ORIGIN, { radius = 0.1, color = m.RED })
  local line = m.Line(origin_words:get_bottom(), dot:get_corner(m.UL))

  local unit_brace = m.Brace(m.Line(m.RIGHT, m.RIGHT * 2))
  local one = m.Tex('1'):next_to(unit_brace, m.DOWN)

  scene:add(x_axis, x_label)
  scene:section('The x-axis', { source = 172 })
  scene:wait()
  scene:section('The y-axis', { source = 176 })
  scene:play(m.ShowCreation(y_axis))
  scene:play(m.Write(y_label, { run_time = 1 }))
  scene:wait(2)
  scene:section('The origin', { source = 180 })
  scene:play(m.Write(origin_words), m.GrowFromCenter(dot), m.ShowCreation(line), { run_time = 1 })
  scene:wait(2)
  scene:play(m.FadeOut(m.VGroup(origin_words, dot, line)))
  scene:wait()
  scene:section('Unit tick marks', { source = 186 })
  scene:play(m.ShowCreation(tick_marks))
  scene:play(m.GrowFromCenter(unit_brace), m.Write(one, { run_time = 1 }))
  scene:wait(2)
  scene:remove(unit_brace, one)
  scene:section('Grid lines', { source = 192 })
  local grows = {}
  for _, group in ipairs({ plane.faded_lines, plane.background_lines }) do
    for _, l in ipairs(group.submobjects) do grows[#grows + 1] = m.GrowFromCenter(l) end
  end
  -- The grid grows under the axes (manim's Animation(x_axis), ...).
  local grid = m.VGroup(plane.faded_lines, plane.background_lines)
  C.add_to_back(scene, grid)
  scene:play(unpack(grows))
  -- Longer than the source (1 s), so the narration over the grid keeps its
  -- pace.
  scene:wait(7.5)
  scene:section('In the way', { source = 199.4 })
  scene:play(m.FadeOut(grid))
  scene:add(tick_marks)
end

local function show_vector_coordinates(scene)
  local starting = { unpack(scene.mobjects) }
  local vector = m.Vector({ -2, 3 }, { color = m.YELLOW })
  local x_line = m.Line(m.ORIGIN, m.LEFT * 2, { color = m.X_COLOR })
  local y_line = m.Line(m.LEFT * 2, m.LEFT * 2 + m.UP * 3, { color = m.Y_COLOR })

  local array = m.vector_coordinate_label(vector)
  local x_label, y_label = array:get_mob_matrix()[1][1], array:get_mob_matrix()[2][1]
  local x_label_copy = x_label:copy():set_color(m.X_COLOR)
  local y_label_copy = y_label:copy():set_color(m.Y_COLOR)

  local point = m.Dot(m.LEFT * 4 + m.UP * 2)
  local point_word = m.TexText('(-4, 2) as \\\\ a point')
  point_word:scale(0.7)
  point_word:next_to(point, m.DOWN)
  point:add(point_word)

  scene:play(m.ShowCreation(vector))
  scene:play(m.Write(array))
  scene:wait(2)
  scene:section('Walk along the x-axis', { source = 210 })
  scene:play(x_label_copy:animate():next_to(x_line, m.DOWN))
  scene:play(m.ShowCreation(x_line))
  scene:wait(2)
  scene:section('Then parallel to the y-axis', { source = 220 })
  scene:play(y_label_copy:animate():next_to(y_line, m.LEFT))
  scene:play(m.ShowCreation(y_line))
  scene:wait(2)
  scene:section('Vectors are not points', { source = 228 })
  scene:play(m.FadeIn(point))
  scene:wait()
  scene:play(m.ApplyFunction(function(b) return b:scale(1.25):set_color(m.YELLOW) end, array:get_brackets(),
    { rate_func = m.there_and_back }))
  scene:wait()
  scene:play(m.FadeOut(point))
  scene:remove(point)
  scene:wait()
  scene:clear()
  scene:add(unpack(starting))
end

--- The video's cut between the vectors and the coordinate system: the
--- physics and CS students either side of [2, 1] <=> its arrow (an edit
--- reusing DifferentConceptions' creatures).
local function students_cutaway()
  local physy, compy = C.Physicist(), C.ComputerScientist()
  physy.title = m.TexText('Physics student'):to_corner(m.DL)
  compy.title = m.TexText('CS student'):to_corner(m.DR)
  physy:next_to(physy.title, m.UP)
  compy:next_to(compy.title, m.UP)
  local array = m.Matrix({ '2', '1' })
  local iff = m.Tex('\\Leftrightarrow')
  local start = m.vec(-0.2, -0.4, 0)
  local arrow = m.Vector({ 2, 1 }, { color = m.YELLOW, stroke_width = 3 }):shift(start)
  local x_leg = m.Line(start, start + m.RIGHT * 2, { color = m.X_COLOR, stroke_width = 3 })
  local y_leg = m.Line(start + m.RIGHT * 2, start + m.vec(2, 1, 0), { color = m.Y_COLOR, stroke_width = 3 })
  local two = m.Tex('2'):next_to(x_leg, m.DOWN, m.SMALL_BUFF)
  local one = m.Tex('1'):next_to(y_leg, m.RIGHT, m.SMALL_BUFF)
  iff:next_to(m.VGroup(x_leg, arrow), m.LEFT)
  array:next_to(iff, m.LEFT)
  return m.VGroup(physy, physy.title, compy, compy.title, array, iff, x_leg, y_leg, arrow, two, one)
end

return function(scene)
  scene:section('The coordinate system', { source = 161 })
  -- HowIWantYouToThinkAboutVectors' picture (with the lists of numbers)
  -- stays, then the students' cutaway, then all but the x-axis goes.
  scene:wait(3)
  local everything = m.VGroup(unpack(scene.mobjects))
  local cutaway = students_cutaway()
  scene:play(m.FadeOut(everything), m.FadeIn(cutaway), { run_time = 1.5 })
  scene:wait(5)
  scene:play(m.FadeOut(cutaway))
  scene:clear()
  introduce_coordinate_plane(scene)
  scene:section('Coordinates of a vector', { source = 202 })
  show_vector_coordinates(scene)
  scene:section('One pair, one vector', { source = 236 })
  scene:coords_to_vector({ 3, -1 })
  scene:vector_to_coords({ -2, -1.5 }, { integer_labels = false })
end
