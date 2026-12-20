-- BasicVectorFieldIdea: d/dt v = M v as a vector field (velocity attached
-- at every position v is M v), one initial condition flowing along it,
-- the solution e^{Mt} v(0), and every initial condition flowing at once.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local MATRIX = { { -1.5, -1 }, { 3, 0.5 } }

return function(scene)
  scene:section('Picturing the equation as a vector field', { source = 1331 })
  scene:clear()
  -- Equation
  local equation = m.Tex('{d \\over dt}', '\\vec{\\textbf{v}}(t)', '=', 'M', '\\vec{\\textbf{v}}(t)', { display = true })
  equation[2]:set_color(m.YELLOW)
  equation[4]:set_color(m.GREY_A)
  equation[5]:set_color(m.YELLOW)
  equation:set_height(1.5)
  equation:to_corner(m.UL, 0.25)
  local background_rect = m.SurroundingRectangle(equation, { buff = m.SMALL_BUFF, color = m.WHITE, stroke_width = 2,
    fill_color = m.BLACK, fill_opacity = 0.9 })

  -- Plane and field: v' = 0.15 M^T v.
  local function func(x, y)
    return 0.15 * (MATRIX[1][1] * x + MATRIX[2][1] * y), 0.15 * (MATRIX[1][2] * x + MATRIX[2][2] * y)
  end
  local plane = m.NumberPlane()
  local vector_field = m.VectorField(function(p)
    local dx, dy = func(p[1], p[2])
    return m.vec(dx, dy, 0)
  end, { max_magnitude = 2, vector_config = { stroke_width = 2 } })
  local dots = m.VGroup()
  for _, v in ipairs(vector_field.submobjects) do dots:add(m.Dot(v:get_start(), { radius = 0.02, color = m.YELLOW })) end

  -- Velocity and position
  local vel_rect = m.SurroundingRectangle(m.VGroup(equation[1], equation[2]), { color = m.RED })
  local pos_rect = m.SurroundingRectangle(equation[5], { color = m.YELLOW })
  local vel_words = m.Text('Velocity', { color = m.RED })
  vel_words:next_to(vel_rect, m.DOWN)
  vel_words:shift_onto_screen(0.2)
  local pos_words = m.Text('Position', { color = m.YELLOW })
  pos_words:next_to(pos_rect, m.DOWN)
  vel_words:add_background_rectangle()
  pos_words:add_background_rectangle()
  scene:add(plane, background_rect, equation)
  scene:play(m.ShowCreation(vel_rect), m.FadeIn(vel_words, { shift = m.DOWN * 0.5 }))
  scene:wait()
  scene:play(m.ShowCreation(pos_rect), m.FadeIn(pos_words, { shift = m.DOWN * 0.5 }))
  scene:wait()
  local term_labels = m.VGroup(vel_rect, vel_words, pos_rect, pos_words)
  local foreground = m.VGroup(background_rect, equation, term_labels)

  scene:section('A vector at every point', { source = 1340 })
  scene:remove(foreground)
  scene:add(dots, foreground)
  scene:play(m.LaggedStartMap(m.GrowFromCenter, dots, { run_time = 2 }))
  scene:remove(dots, foreground)
  scene:add(dots, vector_field, foreground)
  scene:play(m.LaggedStartMap(m.GrowArrow, vector_field, { lag_ratio = 0.01, run_time = 3 }))
  scene:wait()
  scene:play(m.FadeOut(dots), m.FadeOut(term_labels), vector_field:animate():set_opacity(0.25))

  -- Show Mv being attached to v
  scene:section('M v attached to v', { source = 1355 })
  local index = 326
  local function coords_of(k)
    local s = vector_field[k]:get_start()
    return s[1], s[2]
  end
  local x, y = coords_of(index)
  local dot = m.Dot(m.vec(x, y, 0), { color = m.YELLOW, radius = 0.05 })
  local dot_label = m.Tex('\\vec{\\textbf{v}}', { color = m.YELLOW })
  dot_label:next_to(dot, m.UR, m.SMALL_BUFF)
  local vector = m.Arrow(m.ORIGIN, dot:get_center(), { buff = 0, color = m.YELLOW })
  local fx, fy = func(x, y)
  local Mv = m.Arrow(m.ORIGIN, m.vec(3 * fx, 3 * fy, 0), { buff = 0, color = m.RED })
  local Mv_label = m.Tex('M', '\\vec{\\textbf{v}}')
  Mv_label[1]:set_color(m.GREY_B)
  Mv_label:next_to(Mv:get_end(), m.DOWN)
  scene:play(m.GrowFromPoint(dot, equation[5]:get_center()), m.FadeTransform(equation[5]:copy(), dot_label))
  scene:wait()
  scene:play(m.FadeIn(vector), m.ReplacementTransform(vector:copy():set_opacity(0), Mv, { path_arc = -45 * m.DEGREES }),
    m.FadeTransform(m.VGroup(equation[4], equation[5]):copy(), Mv_label))
  scene:wait()
  scene:play(m.TransformFromCopy(Mv, vector_field[index]:copy():set_opacity(1)))
  vector_field[index]:set_opacity(1)
  scene:wait()
  local sweep = m.VGroup(dot, dot_label, vector, Mv, Mv_label)
  for k = 1, 60 do
    index = index + 1
    local cx, cy = coords_of(index)
    local gx, gy = func(cx, cy)
    local new_dot = m.Dot(m.vec(cx, cy, 0), { color = m.YELLOW, radius = 0.05 })
    local new_mv = m.Arrow(m.ORIGIN, m.vec(3 * gx, 3 * gy, 0), { buff = 0, color = m.RED })
    scene:remove(sweep)
    sweep = m.VGroup(new_dot, dot_label:copy():next_to(new_dot, m.UR, m.SMALL_BUFF),
      m.Arrow(m.ORIGIN, new_dot:get_center(), { buff = 0, color = m.YELLOW }), new_mv,
      Mv_label:copy():next_to(new_mv:get_end(), m.DOWN))
    scene:add(sweep)
    vector_field[index]:set_opacity(1)
    scene:wait(k <= 20 and 0.25 or 0.1)
  end
  scene:play(m.LaggedStartMap(m.FadeOut, sweep), vector_field:animate():set_opacity(1))
  scene:wait()

  -- Show example initial condition evolving
  scene:section('Flowing along the field', { source = 1374 })
  local start = m.vec(-6, 3, 0)
  local path = m.flow_trajectory(function(p)
    local dx, dy = func(p[1], p[2])
    return m.vec(dx, dy, 0)
  end, start, 10, 200)
  local pts = {}
  for i = 1, #path, 3 do pts[#pts + 1] = { path[i], path[i + 1], 0 } end
  local flow_line = m.VMobject(pts, { color = m.GREY_A, stroke_width = 3 })
  local progress = m.ValueTracker(0)
  local mover = m.always_redraw(function()
    local p = flow_line:point_from_proportion(progress:get_value())
    local dx, dy = func(p[1], p[2])
    return m.VGroup(m.Arrow(p, p + m.vec(dx, dy, 0), { buff = 0, color = m.RED }), m.Dot(p))
  end)
  scene:add(mover)
  scene:play(m.ChangeValue(progress, 1, { run_time = 10, rate_func = m.linear }),
    m.ShowCreation(flow_line, { run_time = 10, rate_func = m.linear }))
  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(flow_line, mover)))

  -- Show exponential solution
  scene:section('Every initial condition flows', { source = 1385 })
  local solution = m.Tex('\\vec{\\textbf{v}}(t)', '=', 'e^{Mt}', '\\vec{\\textbf{v}}(0)')
  solution[1]:set_color(m.YELLOW)
  solution:match_width(equation)
  solution:next_to(equation, m.DOWN, m.MED_LARGE_BUFF)
  local new_br = m.SurroundingRectangle(m.VGroup(equation, solution), { buff = m.MED_SMALL_BUFF, color = m.WHITE,
    stroke_width = 2, fill_color = m.BLACK, fill_opacity = 0.9 })
  scene:play(m.Transform(background_rect, new_br), m.FadeIn(solution, { shift = m.DOWN * 0.5 }))
  scene:wait(3)
  scene:play(m.FadeOut(m.VGroup(background_rect, equation, solution)))

  -- Show flow of all initial conditions: points times e^{0.15 M^T t}.
  -- (A coarser grid than the original's half-unit one, for speed.)
  local initial = {}
  for gx = -16, 15, 1.5 do
    for gy = -6, 5.5, 1.5 do initial[#initial + 1] = { gx, gy } end
  end
  local time_tracker = m.ValueTracker(0)
  local function exp_at(t)
    return C.mat_exp({ { 0.15 * MATRIX[1][1] * t, 0.15 * MATRIX[2][1] * t }, { 0.15 * MATRIX[1][2] * t, 0.15 * MATRIX[2][2] * t } }, 25)
  end
  local cloud = m.always_redraw(function()
    local t = time_tracker:get_value()
    local g = m.VGroup()
    local Es = {}
    for s = 0, 6 do Es[s] = exp_at(t * s / 6) end
    for _, p in ipairs(initial) do
      local trail = {}
      for s = 0, 6 do
        local E = Es[s]
        trail[#trail + 1] = { E[1][1] * p[1] + E[1][2] * p[2], E[2][1] * p[1] + E[2][2] * p[2], 0 }
      end
      local qx, qy = trail[#trail][1], trail[#trail][2]
      if math.abs(qx) < 10 and math.abs(qy) < 8 then
        if t > 0 then g:add(m.VMobject(trail, { stroke_width = 1, stroke_opacity = 0.35 })) end
        g:add(m.Dot(m.vec(qx, qy, 0), { radius = 0.06, color = m.WHITE }))
      end
    end
    return g
  end)
  scene:add(cloud)
  scene:play(vector_field:animate():set_opacity(0.75))
  scene:section('The flow is e to the Mt', { source = 1398 })
  scene:play(m.ChangeValue(time_tracker, 3, { run_time = 6, rate_func = m.linear }))
  scene:wait(4)
  scene:play(m.ChangeValue(time_tracker, 0, { run_time = 2 }))
  scene:play(m.ChangeValue(time_tracker, 3, { run_time = 6, rate_func = m.linear }))
  scene:wait(2)
end
