-- FundamentalTheorem: the integral of f from a to b as sums of f(x) dx,
-- F with dF/dx = f, the integral equal to F(b) - F(a), and how strange it
-- is that every input counts but only the bounds are looked at.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

local CONFIG = { lower_bound = 1, upper_bound = 7, lower_bound_color = m.RED, upper_bound_color = m.GREEN,
  n_riemann_iterations = 6 }

return function(scene)
  scene:section('The integral of f from a to b', { source = 898 })
  scene:clear()
  local c = CONFIG
  -- add_graph_and_integral
  local axes = m.GraphAxes()
  scene:add(axes)
  local integral = m.Tex('\\int', '^b', '_a', 'f(x)', '\\,dx')
  integral:next_to(m.ORIGIN, m.LEFT)
  integral:to_edge(m.UP)
  integral:set_color_by_tex('a', c.lower_bound_color)
  integral:set_color_by_tex('b', c.upper_bound_color)
  -- GraphScene's first default graph colour: BLUE.
  local graph = axes:get_graph(function(x) return -0.01 * x * (x - 3) * (x - 6) * (x - 12) + 3 end, { color = m.BLUE })
  scene:add(integral, graph)
  local bound_labels, v_lines = m.VGroup(), m.VGroup()
  for _, pair in ipairs({ { c.lower_bound, 3 }, { c.upper_bound, 2 } }) do
    local label = integral[pair[2]]:copy()
    label:scale(1.5)
    label:next_to(axes:c2p(pair[1], 0), m.DOWN)
    local v_line = axes:get_vertical_line_to_graph(pair[1], graph, { color = label:get_color(), stroke_width = 2 })
    bound_labels:add(label)
    v_lines:add(v_line)
    scene:add(label, v_line)
  end

  -- show_f_dx_sum
  local kwargs = { x_min = c.lower_bound, x_max = c.upper_bound, fill_opacity = 0.75, stroke_width = 0.25 }
  local low_opacity = 0.25
  local start_rect_index = 4
  local rect_list = axes:get_riemann_rectangles_list(graph, c.n_riemann_iterations, kwargs)
  local rects = rect_list[1]
  rects:save_state()
  local flat_kwargs = { dx = 0.5 }
  for k, v in pairs(kwargs) do flat_kwargs[k] = v end
  local flat_rects = axes:get_riemann_rectangles(axes:get_graph(function() return 0 end), flat_kwargs)
  scene:play(m.ReplacementTransform(flat_rects, rects, { run_time = 2, lag_ratio = 0.5 }))
  local fades = {}
  for i, rect in ipairs(rects.submobjects) do
    fades[#fades + 1] = rect:animate():set_fill(nil, i == start_rect_index and 1 or low_opacity)
  end
  scene:play(unpack(fades))
  local function braces_for(rect)
    local f_brace, dx_brace = m.Brace(rect, m.LEFT), m.Brace(rect, m.DOWN)
    return m.VGroup(f_brace, f_brace:get_text('$f(x)$')), m.VGroup(dx_brace, dx_brace:get_text('$dx$'))
  end
  local f_group, dx_group = braces_for(rects[start_rect_index])
  scene:play(m.GrowFromCenter(f_group[1]), m.GrowFromCenter(dx_group[1]), m.Write(f_group[2]), m.Write(dx_group[2]))
  scene:wait()
  for i = start_rect_index + 1, start_rect_index + 5 do
    local nf, ndx = braces_for(rects[i])
    scene:play(rects[i - 1]:animate():set_fill(nil, low_opacity), rects[i]:animate():set_fill(nil, 1),
      m.Transform(f_group, nf), m.Transform(dx_group, ndx))
  end
  scene:wait()
  scene:play(m.FadeOut(f_group), m.FadeOut(dx_group), rects:animate():set_fill(nil, kwargs.fill_opacity))

  -- show_rects_approaching_area
  scene:section('Sums approaching the area', { source = 905 })
  for k = 2, #rect_list do rects = V.refine(scene, rects, rect_list[k], { foreground = { v_lines } }) end

  -- write_antiderivative
  scene:section('F with derivative f', { source = 913 })
  local deriv = m.Tex('{d', 'F', '\\over\\,', 'dx}', '(x)', '=', 'f(x)')
  deriv:next_to(integral, m.DOWN, m.MED_LARGE_BUFF)
  local rhs = m.Tex('=', 'F', '(', 'b', ')', '-', 'F', '(', 'a', ')')
  rhs:set_color_by_tex('a', c.lower_bound_color)
  rhs:set_color_by_tex('b', c.upper_bound_color)
  rhs:next_to(integral, m.RIGHT)
  scene:play(m.Write(deriv))
  scene:wait(2)
  local deriv_F = deriv[2]
  scene:play(m.ReplacementTransform(deriv_F:copy(), rhs[2]), m.ReplacementTransform(deriv_F:copy(), rhs[7]),
    m.Write(m.VGroup(rhs[1], rhs[3], rhs[5], rhs[6], rhs[8], rhs[10])))
  for _, pair in ipairs({ { 2, 4 }, { 3, 9 } }) do
    scene:play(m.ReplacementTransform(integral[pair[1]]:copy(), rhs[pair[2]]))
    scene:wait()
  end
  scene:wait(2)

  -- write_fundamental_theorem_of_calculus
  scene:section('The fundamental theorem of calculus', { source = 932 })
  local words = m.TexText('Fundamental \\\\ theorem of \\\\ calculus')
  words:to_edge(m.RIGHT)
  scene:play(m.Write(words))
  scene:wait()

  -- show_integral_considering_continuum
  scene:section('Every input on the continuum', { source = 938 })
  scene:play(deriv:animate():set_fill(nil, 0.2), rhs:animate():set_fill(nil, 0.2))
  local coarse = rect_list[1]:copy()
  scene:play(m.Transform(rects, coarse, { run_time = 3, rate_func = m.there_and_back }))
  scene:wait()
  for _ = 1, 2 do
    local anims = {}
    local n = rects:len()
    for i, rect in ipairs(rects.submobjects) do
      local alpha = 0.8 * (i - 1) / (n - 1)
      anims[#anims + 1] = rect:animate({ run_time = 3, rate_func = m.squish_rate_func(m.there_and_back, alpha, alpha + 0.2) })
        :shift(m.UP * m.MED_SMALL_BUFF):set_fill(nil, 1)
    end
    scene:play(unpack(anims))
  end
  scene:wait()

  -- show_antiderivative_considering_bounds
  scene:section('Only the two bounds', { source = 956 })
  scene:play(integral:animate():set_fill(nil, 0.5), deriv:animate():set_fill(nil, 1), rhs:animate():set_fill(nil, 1))
  for i = 2, 1, -1 do
    local label, line = bound_labels[i], v_lines[i]
    local new_line = line:copy():set_color(m.YELLOW)
    label:save_state()
    scene:play(label:animate():set_color(m.YELLOW))
    scene:play(m.Create(new_line))
    scene:remove(new_line)
    scene:play(m.Create(line))
    scene:play(m.Restore(label))
  end
  scene:wait()
  scene:play(integral:animate():set_fill(nil, 1))
  scene:wait(3)
end
