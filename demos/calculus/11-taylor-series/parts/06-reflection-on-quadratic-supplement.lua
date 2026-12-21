-- ReflectOnQuadraticApproximation's polynomial steps (add_polynomial,
-- show_c0, show_c1, show_c2: commented out in the source's construct, but
-- the video shows them) with ReflectionOnQuadraticSupplement as the small
-- graph in the corner: each constant of the quadratic moves its graph in
-- its own way, c0 lifts it, c1 tilts it, c2 bends it. The framed miniature
-- of the previous scene at the start is the video's edit.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Q = require 'parts.quadratic'
local G = require 'parts.graph'

-- The supplement's frame, shrunk into the upper left as in the video.
local INSET_SCALE, INSET_SHIFT = 0.6, m.RIGHT * -3.2 + m.UP * 1.5
local function inset(mob)
  return mob:scale(INSET_SCALE, { about_point = m.ORIGIN }):shift(INSET_SHIFT)
end

return function(scene)
  scene:section('Three degrees of freedom', { source = 340 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher = staging:get_teacher()

  -- The supplement's graph (axes, cos(x), the quadratic), kept small.
  local p = Q.new()
  G.setup_axes({ add = function() end }, p, true)
  local cosine_graph = G.graph(p, math.cos, p.colors[1])
  local quadratic_graph = Q.get_quadratic_graph(p)
  local thumb = m.VGroup(p.axes:copy(), p.x_axis_labels:copy(), cosine_graph:copy(), quadratic_graph:copy())
  -- The video's crop of the supplement shows neither the x label nor 2 pi.
  if p.axes.x_axis_label_mob then p.axes:remove(p.axes.x_axis_label_mob) end
  local inset_group = m.VGroup(p.axes, p.x_axis_labels[1], p.x_axis_labels[2], cosine_graph, quadratic_graph)
  inset(inset_group)
  local function change(c0, c1, c2, run_time)
    local cur = quadratic_graph.consts
    local new_graph = Q.get_quadratic_graph(p, c0 or cur[1], c1 or cur[2], c2 or cur[3])
    quadratic_graph.consts = new_graph.consts
    inset(new_graph)
    return m.Transform(quadratic_graph, new_graph, { run_time = run_time })
  end

  -- The previous scene's last frame as a framed miniature.
  thumb:set_width(4.6)
  thumb:add(m.SurroundingRectangle(thumb, { color = m.WHITE, buff = 0.15 }))
  thumb:to_corner(m.UL, 0.2)
  scene:add(thumb)

  local function get_polynomial(c0, c1, c2)
    local polynomial = m.Tex('P(x) = ', c0 or 'c_0', '+', c1 or 'c_1', 'x', '+', c2 or 'c_2', 'x^2')
    polynomial[2]:set_color(p.colors[1])
    polynomial[4]:set_color(p.colors[2])
    polynomial[7]:set_color(p.colors[3])
    polynomial:next_to(teacher, m.UP, m.LARGE_BUFF)
    polynomial:to_edge(m.RIGHT)
    return polynomial
  end
  local function equation(tex)
    return m.Tex(tex):to_corner(m.UR)
  end

  -- add_polynomial
  local polynomial = get_polynomial()
  scene:wait(1.5)
  scene:play(m.Write(polynomial), teacher:animate():change('pondering'))
  scene:wait(2)
  scene:play(m.FadeOut(thumb))
  local lifts = {}
  for i, k in ipairs({ 2, 4, 7 }) do
    local a = 0.15 * (i - 1)
    lifts[i] = polynomial[k]:animate({ run_time = 2, rate_func = m.squish_rate_func(m.there_and_back, a, a + 0.7) })
      :shift(m.MED_LARGE_BUFF * m.UP)
  end
  scene:play(unpack(lifts))
  scene:wait()

  -- show_c0, with the supplement's c0 = 0, 2, 1.
  local eq0 = equation('P(0) = \\cos(0)')
  scene:play(polynomial[2]:animate():shift(m.UP), m.FadeIn(inset_group))
  scene:play(m.Write(eq0), change(0, nil, nil, 2))
  scene:play(change(2, nil, nil, 2))
  scene:play(change(1, nil, nil, 2))
  scene:play(m.Transform(polynomial, get_polynomial('1')))

  -- show_c1, with c1 = 1, -1, 0.
  scene:section('c1 controls the slope', { source = 357 })
  local eq1 = equation('\\frac{dP}{dx}(0) = \\frac{d(\\cos)}{dx}(0)')
  scene:play(polynomial[4]:animate():shift(m.UP), m.FadeOut(eq0))
  scene:play(m.Write(eq1), change(nil, 1, nil, 1.5))
  scene:play(change(nil, -1, nil, 1.5))
  scene:play(change(nil, 0, nil, 1.5))
  scene:play(m.Transform(polynomial, get_polynomial('1', '0')))
  scene:wait(1.5)

  -- show_c2, with c2 = -0.1, -1, -0.5.
  scene:section('c2 controls the second derivative', { source = 364 })
  local eq2 = equation('\\frac{d^2 P}{dx^2}(0) = \\frac{d^2(\\cos)}{dx^2}(0)')
  scene:play(polynomial[7]:animate():shift(m.UP), m.FadeOut(eq1))
  scene:play(m.FadeIn(eq2), change(nil, nil, -0.1, 2))
  scene:play(change(nil, nil, -1, 2))
  local final = get_polynomial('1', '0', '{\\scriptstyle \\left(-\\frac{1}{2}\\right)}')
  final[7]:shift(m.SMALL_BUFF * m.UP)
  scene:play(m.Transform(polynomial, final), change(nil, nil, -0.5, 1))
  scene:wait(2)
end
