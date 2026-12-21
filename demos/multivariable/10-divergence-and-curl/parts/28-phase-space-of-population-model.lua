-- PhaseSpaceOfPopulationModel with PhaseFlowWords and PhaseFlowQuestions:
-- the two population sizes as a point in a plane (phase space), the
-- differential equations with animals for variables, the vector field of
-- rates of change, a point following it, and the phase flow.
--
-- Changes: the equations' animal glyphs are the simple fox and rabbit
-- drawings of ShowTwoPopulations; the flow runs 4 s (10 in the original)
-- before the view widens, as the "Phase flow" card takes 3.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local P = require 'parts.populations'

local ORIGIN = m.vec(-5, -2.5, 0)

local function hex(c)
  local h = m.interpolate_color(c, c, 0)
  if type(h) == 'number' then return string.format('#%06x', h) end
  return h
end
local GREY_HEX, FOX_HEX = hex(m.GREY_B), hex(D.FOX_COLOR)

-- A fraction d[animal] / dt.
local function rate(animal)
  local num = m.VGroup(m.Tex('d'), animal)
  num:arrange(m.RIGHT, 0.05)
  local den = m.Tex('dt')
  local bar = m.Line(m.LEFT, m.RIGHT, { stroke_width = 2 })
  bar:set_width(num:get_width() + 0.1)
  local frac = m.VGroup(num, bar, den)
  frac:arrange(m.DOWN, 0.08)
  return frac
end

-- get_equations, built as rows of pieces so animals stand in for X and Y.
local function equations()
  local function icon(make) return make(0.45) end
  local row1 = m.VGroup(rate(icon(P.rabbit)), m.Tex('='), icon(P.rabbit), m.Tex('\\cdot (\\alpha - \\beta'),
    icon(P.fox), m.Tex(')'))
  local row2 = m.VGroup(rate(icon(P.fox)), m.Tex('='), icon(P.fox), m.Tex('\\cdot (\\delta'), icon(P.rabbit),
    m.Tex('- \\gamma)'))
  for _, row in ipairs({ row1, row2 }) do row:arrange(m.RIGHT, 0.12) end
  local eqs = m.VGroup(row1, row2)
  eqs:arrange(m.DOWN, m.MED_LARGE_BUFF)
  for _, row in ipairs(eqs.submobjects) do row:align_to(eqs, m.LEFT) end
  return eqs
end

return function(scene)
  scene:section('Phase space', { source = 475 })
  scene:clear()
  -- add_axes
  local axes = m.Axes({ x_range = { 0, 55, 10 }, y_range = { 0, 55, 10 }, x_length = 55 * 0.15, y_length = 55 * 0.09 })
  axes:shift(ORIGIN - axes:coords_to_point(0, 0))
  -- 2018 add_numbers: font 48 at number_scale_val 0.75, as the video's.
  axes.x_axis:add_numbers({ 10, 20, 30, 40, 50 }, { font_size = 36 })
  axes.y_axis:add_numbers({ 10, 20, 30, 40, 50 }, { direction = m.LEFT, font_size = 36 })
  local labels = m.VGroup()
  for i, make in ipairs({ P.rabbit, P.fox }) do
    local label = m.VGroup(make(0.75), m.TexText('Population'))
    label:arrange(m.RIGHT, m.MED_SMALL_BUFF)
    if i == 1 then
      label:next_to(axes.x_axis, m.RIGHT)
      label:shift_onto_screen()
    else
      label:next_to(axes.y_axis, m.UP)
      label:shift(m.RIGHT * (axes.y_axis:get_x() - label[1]:get_x()))
    end
    labels:add(label)
  end
  scene:add(axes, labels)

  -- add_example_point
  local x, y = P.START_RABBITS, P.START_FOXES
  local point = axes:coords_to_point(x, y)
  local v_line = m.DashedLine(axes:coords_to_point(x, 0), point, { color = D.FOX_COLOR })
  local h_line = m.DashedLine(axes:coords_to_point(0, y), point, { color = m.GREY_B })
  local dot = m.Dot(ORIGIN)
  local show_pair = m.ValueTracker(0)
  local coord_pair = m.always_redraw(function()
    local o = show_pair:get_value()
    if o <= 0 then return m.VGroup() end
    local cx, cy = axes:point_to_coords(dot:get_center())
    local g = m.VGroup(m.Tex(string.format('(\\textcolor{%s}{%d}, \\textcolor{%s}{%d})', GREY_HEX,
      math.floor(cx + 0.5), FOX_HEX, math.floor(cy + 0.5))))
    g:add_background_rectangle()
    g:next_to(dot, m.UR, m.SMALL_BUFF)
    g:set_opacity(o)
    return g
  end)
  local phase_space = m.TexText('“Phase space”')
  phase_space:set_color(m.YELLOW)
  phase_space:scale(1.5)
  phase_space:to_edge(m.UP)
  phase_space:shift(m.RIGHT * 2)
  scene:play(m.Create(v_line))
  scene:play(m.Create(h_line))
  scene:add(dot, coord_pair)
  scene:play(dot:animate():move_to(point), m.ChangeValue(show_pair, 1))
  scene:wait()
  scene:play(m.Write(phase_space))
  scene:wait(2)
  scene:play(m.FadeOut(m.VGroup(h_line, v_line, phase_space)))
  local center, start = axes:coords_to_point(30, 30), point
  scene:play(m.UpdateFromAlphaFunc(dot, function(d, a)
    local dx, dy = start[1] - center[1], start[2] - center[2]
    local c, s = math.cos(2 * math.pi * a), math.sin(2 * math.pi * a)
    d:move_to(center + m.vec(c * dx - s * dy, s * dx + c * dy, 0))
  end, { run_time = 5, rate_func = m.smooth }))

  -- write_differential_equations
  scene:section('Differential equations', { source = 499 })
  local eqs = equations()
  eqs:shift(m.DOWN * 2)
  local rect = m.SurroundingRectangle(eqs, { color = m.YELLOW })
  rect:set_fill(m.BLACK, 0.8)
  local title = m.TexText('Differential equations')
  title:next_to(rect, m.UP)
  title:set_color(m.YELLOW)
  local eq_group = m.VGroup(rect, eqs, title)
  eq_group:to_corner(m.UR)
  eq_group:set_z_index(50)
  local randy = m.Randolph({ height = 1.8 })
  randy:next_to(rect, m.DL)
  randy:change('confused', eqs)
  scene:play(m.Write(title, { run_time = 1 }), m.Create(rect))
  scene:play(m.LaggedStartMap(m.FadeIn, eqs, { run_time = 2 }), m.FadeIn(randy))
  scene:wait(3)

  -- add_vectors
  scene:section('A vector for each pair', { source = 514 })
  local function rescaled_field(p)
    local cx, cy = axes:point_to_coords(p)
    local v = P.field(m.vec(cx, cy, 0))
    return axes:coords_to_point(v[1], v[2]) - ORIGIN
  end
  local right, top = axes:get_right()[1], axes:get_top()[2]
  local field = m.VectorField(rescaled_field, { x_min = ORIGIN[1] + 0.5, x_max = right + 1,
    y_min = ORIGIN[2] + 0.5, y_max = top, max_magnitude = 50 })
  local function dot_vector()
    return field:get_vector(dot:get_center())
  end
  scene:play(m.LaggedStartMap(m.GrowArrow, field, { run_time = 2 }), randy:animate():change('thinking', dot))
  scene:wait(3)
  local vect = dot_vector()
  scene:play(field:animate():set_opacity(0.2), m.GrowArrow(vect), randy:animate():change('pondering'))
  scene:wait()
  local tip = vect:get_end()
  scene:play(dot:animate():move_to(m.vec(dot:get_x(), tip[2], 0)), { run_time = 3 })
  scene:wait(2)
  scene:play(dot:animate():move_to(tip), { run_time = 3 })
  scene:wait(2)
  for k = 0, 5 do
    local new_vect = dot_vector()
    local anims = { m.FadeOut(vect), m.FadeIn(new_vect) }
    if k == 4 then
      anims[#anims + 1] = field:animate():set_opacity(0.5)
      anims[#anims + 1] = m.FadeOut(randy)
      anims[#anims + 1] = m.FadeOut(eq_group)
    end
    scene:play(unpack(anims))
    vect = new_vect
    scene:play(dot:animate():move_to(vect:get_end()))
  end
  -- move_along_vector_field
  scene:play(m.FadeOut(vect))
  scene:play(m.PhaseFlow(function(p) return rescaled_field(p) * 0.3 end, dot,
    { virtual_time = 10, run_time = 10, apply_to_centers = true }))
  scene:play(field:animate():set_opacity(1), m.FadeOut(dot), m.ChangeValue(show_pair, 0))
  scene:remove(coord_pair)
  scene:wait()

  -- show_phase_flow
  scene:section('Phase flow', { source = 572 })
  local lines = m.StreamLines(rescaled_field, {
    start_points_generator_config = { x_min = ORIGIN[1] + 0.5, x_max = right + 1, y_min = ORIGIN[2] + 0.5, y_max = top,
      delta_x = 0.4, delta_y = 0.4 },
    min_magnitude = 0, max_magnitude = 50, virtual_time = 4,
  })
  scene:add(m.AnimatedStreamLines(lines))
  field:set_z_index(100)
  -- PhaseFlowWords, an overlay
  local words = m.TexText('“Phase flow”')
  words:scale(2)
  words:add_background_rectangle()
  words:fix_in_frame()
  words:set_z_index(300)
  scene:play(m.Write(words))
  scene:wait()
  scene:play(m.FadeOut(words))
  -- The source flows for flow_time (10 s) before the zoom: the zoom starts
  -- 3 s later than that would allow here and runs 7 s, so the next section
  -- stays where it was.
  scene:wait(7)
  -- camera_frame.scale(1.5, about_point=origin)
  scene:move_camera({ zoom = 1 / 1.5, focus = ORIGIN * (1 - 1.5), run_time = 7 })

  -- PhaseFlowQuestions, overlays
  scene:section('Questions about the flow', { source = 589 })
  local questions = m.VGroup(m.TexText('Which points does the flow \\\\ converge to?  Diverge away from?'),
    m.TexText('Where are there cycles?'))
  questions:arrange(m.DOWN, m.LARGE_BUFF)
  for _, q in ipairs(questions.submobjects) do q:add_background_rectangle() end
  questions:fix_in_frame()
  questions:to_corner(m.UR)
  questions:set_z_index(300)
  for _, q in ipairs(questions.submobjects) do
    scene:play(m.FadeInFromDown(q))
    scene:wait(2)
  end
  scene:wait(3)
  scene:set_camera_orientation({ zoom = 1, focus = m.ORIGIN })
end
