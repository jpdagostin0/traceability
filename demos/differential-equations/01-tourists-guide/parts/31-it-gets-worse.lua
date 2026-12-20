-- HungerForExactness (pi_scenes.py), ItGetsWorse, ChaosTitle,
-- ManyStepsFromDifferentStartingPoints and ThreeBodyEquation: the exact
-- solution of the undamped pendulum with Jacobi's amplitude function, "it
-- gets worse", chaos theory, nearby starts, and the three body equations.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

return function(scene)
  -- HungerForExactness
  scene:section('Exact solutions, when possible', { source = 1530 })
  C.reset(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local solution_p1 = m.Tex('\\theta(t) = 2\\text{am}\\left(\\frac{\\sqrt{2g + Lc_1} (t + c_2)}{2\\sqrt{L}}, ' ..
    '\\frac{4g}{2g + Lc_1}\\right)', { display = true }):to_corner(m.UL)
  local solution_p2 = m.Tex('c_1, c_2 = \\text{Constants depending on initial conditions}'):set_color(m.GREY_B):scale(0.75)
  solution_p2:next_to(solution_p1, m.DOWN):align_to(solution_p1, m.LEFT)
  local solution_p3 = m.Tex('\\text{am}(u, k) = \\int_0^u \\text{dn}(v, k)\\,dv', { display = true })
  solution_p3:next_to(solution_p2, m.DOWN, m.MED_LARGE_BUFF):align_to(solution_p1, m.LEFT)
  local name = m.TexText('(Jacobi amplitude function)'):scale(0.75):set_color(m.GREY_B):next_to(solution_p3, m.RIGHT)
  scene:play(m.FadeIn(solution_p1, { shift = m.DOWN }))
  staging:play_student_changes({ 'pondering', 'confused', 'erm' })
  scene:play(m.FadeIn(solution_p2), m.FadeIn(solution_p3), m.FadeIn(name))
  scene:wait(14)

  -- ItGetsWorse
  scene:section('It gets worse', { source = 1552 })
  C.reset(scene)
  local staging2 = m.TeacherStudents(scene)
  scene:add(staging2.creatures)
  staging2:teacher_says(m.TexText('It gets \\\\ worse'))
  staging2:play_student_changes({ 'hesitant', 'pleading', 'erm' })

  -- ChaosTitle
  scene:section('Chaos theory', { source = 1554 })
  C.reset(scene)
  local title = m.TexText('Chaos theory'):scale(1.5):to_edge(m.UP)
  local line = m.Line(m.LEFT, m.RIGHT):set_width(m.FRAME_WIDTH - 1):next_to(title, m.DOWN)
  scene:play(m.Write(title), m.Create(line))
  scene:wait(13)

  -- ManyStepsFromDifferentStartingPoints
  scene:section('Small variations', { source = 1569 })
  C.reset(scene)
  local plane = P.plane()
  local func = P.field_func(plane, P.BIG)
  local field = m.VectorField(func, { max_magnitude = 3, opacity = 0.35 })
  scene:add(plane, field)
  local t_tr = m.ValueTracker(0)
  local thetas = {}
  for i = 1, 10 do thetas[i] = 0.1 + (math.pi - 0.2) * (i - 1) / 9 end
  local vectors = m.always_redraw(function()
    local total = t_tr:get_value()
    local g = m.VGroup()
    for _, th in ipairs(thetas) do
      local p = plane:c2p(th, 0)
      local t = 0
      while t < total - 1e-9 do
        local q = p + func(p) * 0.2
        local v = field:get_vector(p)
        g:add(m.Arrow(p, q, { buff = 0, color = v and v.stroke_color or m.WHITE, stroke_width = 3, tip_length = 0.1 }))
        p, t = q, t + 0.2
      end
    end
    return g
  end)
  scene:add(vectors)
  scene:play(m.ChangeValue(t_tr, 5, { run_time = 5, rate_func = m.linear }))
  scene:wait(9)

  -- ThreeBodyEquation
  scene:section('The three body problem, again', { source = 1583 })
  C.reset(scene)
  local x = { C.col(m.RED, '\\vec{\\textbf{x}}_1'), C.col(m.GREEN, '\\vec{\\textbf{x}}_2'),
    C.col(m.BLUE, '\\vec{\\textbf{x}}_3') }
  local function eq(i, j, k)
    return m.Tex('{d^2' .. x[i] .. ' \\over dt^2} = G\\left({m_' .. j .. '(' .. x[j] .. ' - ' .. x[i] .. ') \\over ||' ..
      x[j] .. ' - ' .. x[i] .. '||^3} + {m_' .. k .. '(' .. x[k] .. ' - ' .. x[i] .. ') \\over ||' .. x[k] .. ' - ' ..
      x[i] .. '||^3}\\right)', { display = true })
  end
  local equations = m.VGroup(eq(1, 2, 3), eq(2, 3, 1), eq(3, 1, 2)):arrange(m.DOWN, m.LARGE_BUFF)
  if equations:get_height() > 7.5 then equations:set_height(7.5) end
  scene:play(m.LaggedStartMap(m.FadeInFromDown, equations, { lag_ratio = 0.2 }))
  scene:wait(3)
end
