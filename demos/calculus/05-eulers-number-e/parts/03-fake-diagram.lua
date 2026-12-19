-- FakeDiagram: a made-up picture of d(2^t)/dt (the area of the graph, a
-- dt sliver), circled as if it explained everything; it doesn't, and the
-- rest is more numerical than visual. A TeacherStudentsScene with stand-in
-- pi creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('No clear picture', { source = 219 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())

  local gs = m.GraphAxes()
  local function filled(dx)
    local graph = gs:get_graph(function(t) return math.log(2) * 2 ^ t end, { x_range = { -8, 2 + dx } })
    local f = graph.underlying_function
    local x0, x1 = -8, 2 + dx
    local pts = {}
    local n = 60
    for i = 0, n do
      local x = x0 + (x1 - x0) * i / n
      local q = gs:c2p(x, f(x))
      pts[#pts + 1] = { q[1], q[2], 0 }
    end
    local a, b = gs:c2p(x1, 0), gs:c2p(x0, 0)
    pts[#pts + 1] = { a[1], a[2], 0 }
    pts[#pts + 1] = { b[1], b[2], 0 }
    return m.VMobject(pts, { closed = true, stroke_color = m.BLUE_D, stroke_width = 1,
      fill_color = m.BLUE_D, fill_opacity = 1 })
  end
  local background_graph, foreground_graph = filled(0.25), filled(0)
  background_graph:set_color(m.YELLOW)
  background_graph:set_stroke(m.YELLOW, 0.5)
  local graphs = m.VGroup(background_graph, foreground_graph)
  graphs:next_to(teacher, m.UL, m.LARGE_BUFF)

  local two_to_t = m.Tex('2^t')
  two_to_t:next_to(foreground_graph:get_corner(m.DR), m.UL)
  local corner_line = m.Line(foreground_graph:get_corner(m.DR), background_graph:get_corner(m.DR))
  local dt_brace = m.Brace(corner_line, m.DOWN, { buff = m.SMALL_BUFF })
  local dt = dt_brace:get_tex('dt')
  local side_brace = m.Brace(graphs, m.RIGHT)
  local deriv = side_brace:get_tex('\\frac{d(2^t)}{dt}')
  local circle = m.Circle({ color = m.RED })
  circle:replace(deriv, { stretch = true })
  circle:scale(1.5)
  local words = m.TexText('Not a real explanation')
  words:to_edge(m.UP)
  local arrow = m.Arrow(words:get_bottom(), two_to_t:get_corner(m.UL), { color = m.WHITE })
  local diagram = m.VGroup(graphs, two_to_t, dt_brace, dt, side_brace, deriv, circle, words, arrow)

  scene:play(teacher:animate():change_mode('raise_right_hand'))
  scene:play(m.DrawBorderThenFill(foreground_graph), m.Write(two_to_t))
  scene:wait()
  scene:play(m.ReplacementTransform(foreground_graph:copy(), background_graph), m.GrowFromCenter(dt_brace),
    m.Write(dt))
  scene:add(foreground_graph, two_to_t)
  scene:play(m.GrowFromCenter(side_brace))
  scene:play(m.Write(deriv, { run_time = 2 }))
  scene:wait()
  scene:play(m.Create(circle), teacher:animate():change_mode('hooray'))
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:play(m.Write(words), m.Create(arrow), teacher:animate():change_mode('shruggie'))
  scene:wait(3)
  scene:play(m.FadeOut(diagram))
  staging:teacher_says('More numerical \\\\ than visual...')
  scene:wait(2)
end
