-- AskAboutActuallySolving (pi_scenes.py), SetupToTakingManyTinySteps,
-- ShowClutterPrevention and TakeManyTinySteps (phase_space.py): "how do you
-- actually solve it?", then Euler steps: from the state, a step of delta t
-- times the field's vector, the drawn arrows' true lengths, and many steps
-- with delta t shrinking from 0.5 to 0.01.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

local PI = math.pi

return function(scene)
  -- AskAboutActuallySolving
  scene:section('How do you actually solve it?', { source = 1377 })
  C.reset(scene)
  local ode = C.get_ode():to_corner(m.UL)
  scene:add(ode)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local morty = staging:get_teacher()
  staging:student_says(m.TexText('Yeah yeah, but how do \\\\ you actually \\emph{solve} it?'),
    { index = 2, target_mode = 'sassy', added_anims = { morty:animate():change_mode('thinking') } })
  staging:play_student_changes({ 'confused', 'sassy', 'confused' }, { look_at = ode })
  scene:wait()
  local erm = {}
  for i, student in ipairs(staging:get_students()) do erm[i] = student:animate():change_mode('erm') end
  staging:teacher_says(m.TexText('What do you mean \\\\ by “solve”?'), { target_mode = 'speaking', added_anims = erm })
  scene:play(staging:get_students()[2]:animate():change_mode('angry'))
  scene:wait(1)

  -- SetupToTakingManyTinySteps
  scene:section('Take a step along the vector', { source = 1394 })
  C.reset(scene)
  local plane = P.plane()
  local func = P.field_func(plane, P.BIG)
  local field = m.VectorField(func, { max_magnitude = 3, opacity = 0.35 })
  scene:add(plane, field)
  local th0, om0 = PI / 3, 0
  local dt_tr = m.ValueTracker(0.5)
  local t_tr = m.ValueTracker(10)
  local function points(dt, total)
    local p = plane:c2p(th0, om0)
    local pts = { p }
    local t = 0
    while t < total - 1e-9 do
      p = p + func(p) * dt
      pts[#pts + 1] = p
      t = t + dt
    end
    return pts
  end
  local function labels()
    local t_label = m.always_redraw(function()
      local dt = dt_tr:get_value()
      local t = math.ceil(t_tr:get_value() / dt - 1e-9) * dt
      local g = m.VGroup(m.Tex('t = '), m.DecimalNumber(t)):arrange(m.RIGHT, nil, { aligned_edge = m.DOWN })
      g:scale(1.25):add_background_rectangle()
      return g:move_to(m.vec(m.FRAME_WIDTH / 4, 3.3, 0))
    end)
    local dt_label = m.always_redraw(function()
      local g = m.VGroup(m.Tex('{\\Delta t} = '), m.DecimalNumber(dt_tr:get_value())):arrange(m.RIGHT, nil,
        { aligned_edge = m.DOWN })
      g:scale(1.25):add_background_rectangle()
      return g:move_to(m.vec(m.FRAME_WIDTH / 4, 2.5, 0))
    end)
    return t_label, dt_label
  end
  local init_labels = m.VGroup(m.Tex(C.col(m.BLUE, '\\theta_0') .. ' = \\pi / 3'),
    m.Tex(C.col(m.YELLOW, '\\dot\\theta_0') .. ' = 0'))
  for _, l in ipairs(init_labels.submobjects) do l:scale(1.25):add_background_rectangle() end
  init_labels:arrange(m.DOWN):shift(m.FRAME_WIDTH * m.RIGHT / 4 + 2 * m.DOWN)
  local t_label, dt_label = labels()
  local rect = m.SurroundingRectangle(init_labels, { color = m.PINK })
  local point = plane:c2p(th0, om0)
  local dot = m.Dot(point, { color = m.PINK })
  local value = func(point)
  local vector = m.Arrow(point, point + value, { buff = 0, color = m.YELLOW })
  local scaled = m.Arrow(point, point + value * 0.5, { buff = 0, color = m.YELLOW })
  local v_label = m.Tex('\\vec{\\textbf{v}}'):next_to(vector, m.LEFT, m.SMALL_BUFF)
  scene:add(init_labels)
  scene:play(m.Create(rect))
  scene:play(m.ReplacementTransform(rect, dot))
  scene:wait()
  scene:play(m.GrowArrow(vector), m.FadeIn(v_label, { shift = m.RIGHT }))
  scene:play(m.FadeInFromDown(dt_label))
  scene:wait()
  local step_label = m.Tex('{\\Delta t}\\,\\vec{\\textbf{v}}'):next_to(scaled, m.LEFT, m.SMALL_BUFF)
  step_label:add_background_rectangle()
  scene:play(m.ReplacementTransform(vector, scaled), m.ReplacementTransform(v_label, step_label))
  scene:wait()

  -- ShowClutterPrevention: the arrows at their true lengths and back.
  scene:section('The arrows are scaled down', { source = 1407 })
  local real = m.VGroup()
  for _, a in ipairs(field.submobjects) do
    local p = a.field_point
    local v = func(p)
    real:add(m.Arrow(p, p + v, { buff = 0, color = a.stroke_color, stroke_width = 3, tip_length = 0.15 }):set_opacity(0.35))
  end
  scene:play(m.Transform(field, real, { rate_func = m.there_and_back_with_pause, run_time = 3 }))
  scene:wait()

  -- TakeManyTinySteps
  scene:section('Many little steps', { source = 1414 })
  scene:remove(dot, scaled, step_label)
  local function color_at(p)
    local v = func(p)
    return m.color_by_magnitude(math.sqrt(v[1] * v[1] + v[2] * v[2]), 0, 3)
  end
  local function path_vectors()
    local pts = points(dt_tr:get_value(), t_tr:get_value())
    local g = m.VGroup()
    for i = 1, #pts - 1 do
      g:add(m.Arrow(pts[i], pts[i + 1], { buff = 0, color = color_at(pts[i]), stroke_width = 3, tip_length = 0.1,
        max_tip_length_to_length_ratio = 0.35 }))
    end
    return g
  end
  local vectors = m.always_redraw(function()
    if dt_tr:get_value() < 0.05 then
      return m.VMobject(points(dt_tr:get_value(), t_tr:get_value()), { color = m.WHITE, stroke_width = 2 })
    end
    return path_vectors()
  end)
  local ish = m.always_redraw(function()
    local pts = points(dt_tr:get_value(), t_tr:get_value())
    local last = pts[#pts]
    return m.Tex('\\theta(t)...\\text{ish}'):scale(0.75):next_to(last, m.DOWN, m.SMALL_BUFF)
  end)
  t_tr:set_value(0)
  scene:add(vectors, t_label)
  scene:play(m.FadeIn(ish), m.ChangeValue(t_tr, 10, { run_time = 5, rate_func = m.linear }))
  scene:wait()
  scene:remove(ish)
  scene:section('A smaller time step', { source = 1432 })
  scene:play(m.ChangeValue(dt_tr, 0.01, { run_time = 7 }))
  scene:wait()

  -- Show steps
  scene:section('A thousand steps', { source = 1445 })
  local count = m.ValueTracker(0)
  local final_pts = points(0.01, 10)
  local counter = m.always_redraw(function()
    local n = math.floor(count:get_value())
    local num = m.Integer(n):scale(1.5):to_edge(m.LEFT):shift(m.UP + m.MED_SMALL_BUFF * m.UR)
    local word = m.TexText('steps'):scale(1.5):next_to(num, m.RIGHT):align_to(num, m.DOWN)
    local k = math.min(n + 1, #final_pts - 1)
    local a, b = final_pts[k], final_pts[k + 1]
    local d = b - a
    local len = math.sqrt(d[1] * d[1] + d[2] * d[2])
    local arrow = m.Arrow(a, a + d / math.max(len, 1e-6), { buff = 0, color = m.YELLOW })
    return m.VGroup(num, word, arrow)
  end)
  scene:add(counter)
  scene:play(m.ChangeValue(count, 1000, { rate_func = m.linear, run_time = 5 }))
  scene:play(m.FadeOut(counter))
  scene:wait(4)
end
