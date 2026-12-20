-- ImaginaryInputsToTheTaylorSeries: e^x is not repeated multiplication for
-- complex x; it means the Taylor series, and plugging in pi i adds vectors
-- turning a quarter turn each, spiralling in to -1; then e^{it} for t from
-- 0 to tau walks the unit circle.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/exponentials.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- The series e^{x} = 1 + x + x^2/2 + ... as 16 terms (manim's get_series).
local function get_series(in_tex, use_parens, color)
  local arg = C.c(color or m.BLUE, in_tex)
  local p = use_parens and ('(' .. arg .. ')') or arg
  local texs = { 'e^{' .. arg .. '}', '=', '1', '+', arg, '+', '\\frac{1}{2} ' .. p .. '^2', '+',
    '\\frac{1}{6} ' .. p .. '^3', '+', '\\frac{1}{24} ' .. p .. '^4', '+', '\\cdots', '+',
    '\\frac{1}{n!} ' .. p .. '^n', '+' }
  local terms = m.VGroup()
  for _, t in ipairs(texs) do terms:add(m.Tex(t, { display = true, font_size = 40 })) end
  terms:arrange(m.RIGHT, 0.2)
  terms[1]:scale(1.25, { about_edge = m.DR })
  return terms
end

--- The terms (t i)^n / n! as vectors placed tip to tail.
local function spiral_vectors(plane, t, n_terms)
  local colors = { m.GREEN_E, m.GREEN_C, m.GREEN_B, m.GREEN_A }
  local g = m.VGroup()
  local x, y = 0, 0
  local fact = 1
  for n = 0, (n_terms or 10) - 1 do
    if n > 0 then fact = fact * n end
    local r = t ^ n / fact
    local dx, dy = C.polar(r, n * C.PI / 2)
    g:add(m.Arrow(plane:n2p(x, y), plane:n2p(x + dx, y + dy), { buff = 0, color = colors[n % 4 + 1],
      stroke_width = 4, tip_length = 0.2, max_tip_length_to_length_ratio = 0.35 }))
    x, y = x + dx, y + dy
  end
  return g, x, y
end

return function(scene)
  scene:section('The Taylor series of e^x', { source = 348 })
  C.fresh(scene)
  local plane = m.ComplexPlane({ x_range = { -6, 6 }, y_range = { -4, 4 }, width = 7.5, height = 5,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  plane:to_edge(m.DOWN, 0)
  plane:add_coordinate_labels(nil, nil, { font_size = 16 })
  scene:add(plane)
  local dot = m.GlowDot(plane:n2p(0, C.PI), { color = m.YELLOW })
  local pi_i = m.Tex('\\pi i', { font_size = 30, color = m.YELLOW }):next_to(dot, m.RIGHT, -0.1)
  scene:add(dot, pi_i)

  -- Show false equation
  local x = C.c(m.BLUE, 'x')
  local false_eq = m.Tex('e^' .. x .. ' =', 'e \\cdot e \\cdots e \\cdot e', { font_size = 60 })
  false_eq:to_edge(m.UP):shift(m.LEFT * 2)
  local brace = m.Brace(false_eq[2], m.DOWN)
  local brace_tex = brace:get_tex(x .. ' \\text{ times}')
  local nonsense = m.TexText('Nonsense if $x$', '\\\\', 'is complex', { color = m.RED })
  nonsense:next_to(m.VGroup(false_eq, brace_tex), m.RIGHT, m.LARGE_BUFF)
  scene:add(false_eq)
  scene:play(m.GrowFromCenter(brace), m.FadeIn(brace_tex, { lag_ratio = 0.1 }))
  scene:play(m.FadeIn(nonsense, { lag_ratio = 0.1 }))
  scene:wait()

  -- Make it the real equation
  local gen_poly = get_series('x')
  gen_poly:to_edge(m.LEFT):to_edge(m.UP, m.MED_SMALL_BUFF)
  local epii = get_series('\\pi i', true, m.YELLOW)
  epii:next_to(gen_poly, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  scene:play(m.FadeTransform(false_eq[1], gen_poly[1]), m.FadeOut(false_eq[2], { shift = m.DOWN * 0.5 }),
    m.FadeOut(nonsense), m.FadeOut(brace, { shift = m.DOWN * 0.5 }), m.FadeOut(brace_tex, { shift = m.DOWN * 0.25 }),
    m.Write(m.VGroup(unpack(gen_poly.submobjects, 2))))
  scene:wait()

  -- Plug in pi i
  local vectors = spiral_vectors(plane, C.PI)
  local buff = 0.5 * m.SMALL_BUFF
  local labels = m.VGroup(
    m.Tex('\\pi i', { font_size = 30 }):next_to(vectors[2], m.RIGHT, buff),
    m.Tex('(\\pi^2 / 2) \\cdot i^2', { font_size = 30 }):next_to(vectors[3], m.UP, buff),
    m.Tex('(\\pi^3 / 6) \\cdot i^3', { font_size = 30 }):next_to(vectors[4], m.LEFT, buff),
    m.Tex('(\\pi^4 / 24) \\cdot i^4', { font_size = 30 }):next_to(vectors[5], m.DOWN, buff))
  labels:set_color(m.YELLOW)
  for _, l in ipairs(labels.submobjects) do C.backed(l, 0.04) end
  for n = 1, 15, 2 do
    local anims = { m.TransformFromCopy(gen_poly[n], epii[n]), m.TransformFromCopy(gen_poly[n + 1], epii[n + 1]) }
    local k = (n - 3) / 2 + 1 -- the vector of this term (1-based), for n >= 3
    if n >= 3 and vectors[k] then
      anims[#anims + 1] = m.GrowArrow(vectors[k])
      if k == 2 then anims[#anims + 1] = m.FadeTransform(pi_i, labels[1]) end
      if k >= 3 and k <= 5 then anims[#anims + 1] = m.FadeIn(labels[k - 1]) end
      if k >= 2 then anims[#anims + 1] = dot:animate():move_to(vectors[k]:get_end()) end
    end
    scene:play(unpack(anims))
  end
  for k = 8, 10 do
    scene:play(m.GrowArrow(vectors[k]), dot:animate():move_to(vectors[k]:get_end()))
  end
  scene:wait()

  -- Step through terms individually
  for n = 1, 5 do
    local rect1 = m.SurroundingRectangle(epii[2 * n + 1])
    local focus = n == 1 and vectors[1] or m.VGroup(vectors[n], labels[n - 1])
    local rect2 = m.SurroundingRectangle(focus)
    local fades = {}
    for i, term in ipairs(epii.submobjects) do
      fades[#fades + 1] = term:animate():set_opacity(i == 2 * n + 1 and 1 or 0.4)
    end
    for i, v in ipairs(vectors.submobjects) do fades[#fades + 1] = v:animate():set_opacity(i == n and 1 or 0.4) end
    scene:play(m.FadeIn(rect1), unpack(fades))
    scene:play(m.Transform(rect1, rect2))
    scene:play(m.FadeOut(rect1))
  end
  local restore = {}
  for _, g in ipairs({ epii, vectors }) do restore[#restore + 1] = g:animate():set_opacity(1) end
  scene:play(unpack(restore))
  scene:wait()

  -- Swap out i for t
  scene:section('e^{it} from the series', { source = 395 })
  local e_to_it = get_series('it', true, m.GREEN)
  for i, sm in ipairs(e_to_it.submobjects) do sm:move_to(epii[i]) end
  local t = m.ValueTracker(C.PI)
  local t_label = m.always_redraw(function()
    return m.Tex(C.c(m.GREEN, 't') .. string.format(' = %.2f', t:get_value()))
      :next_to(e_to_it, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  end)
  local live = m.always_redraw(function()
    local g, ex, ey = spiral_vectors(plane, t:get_value(), 20)
    g:add(m.GlowDot(plane:n2p(ex, ey), { color = m.YELLOW }))
    return g
  end)
  scene:play(m.ReplacementTransform(epii, e_to_it, { lag_ratio = 0.01, run_time = 2 }), m.FadeOut(labels),
    m.VFadeIn(t_label))
  scene:remove(vectors, dot)
  scene:add(live)
  scene:play(m.ChangeValue(t, 0, { run_time = 5 }))
  local circle = m.Arc({ start_angle = 0, angle = C.TAU, radius = plane.x_axis:get_unit_size(),
    arc_center = plane:n2p(0, 0), color = m.TEAL, stroke_width = 3 })
  scene:play(m.ChangeValue(t, C.TAU, { run_time = 12 }), m.Create(circle, { run_time = 12 }))
  scene:play(m.ChangeValue(t, C.PI, { run_time = 6 }))
  scene:wait()
end
