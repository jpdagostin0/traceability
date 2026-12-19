-- RefreshOnDerivativeDefinition: a graph, the nudge dx at x = 2 and the
-- change df it causes, their ratio's secant line as dx approaches 0, then
-- df written out as f(2 + dx) - f(2) and the limit notation. Leaves its
-- state in `ctx.refresh` for DiscussLowercaseDs, which continues it.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local start_x, start_dx = 2, 0.7
local df_color, dx_color, secant_line_color = m.YELLOW, m.GREEN, m.MAROON_B

return function(scene, ctx)
  scene:section('Refresher: the derivative', { source = 77 })
  scene:clear()
  -- GraphScene's default axes.
  local axes = m.GraphAxes()
  local function func(x)
    local u = 0.3 * x - 1.5
    return -u ^ 3 + 5 * u + 7
  end
  local graph = axes:get_graph(func, { color = m.BLUE })
  local graph_label = axes:get_graph_label(graph)
  local start_x_v_line = axes:get_vertical_line_to_graph(start_x, graph, { line_class = m.DashedLine, color = m.RED, stroke_width = 2 })
  local nudged_x_v_line = axes:get_vertical_line_to_graph(start_x + start_dx, graph,
    { line_class = m.DashedLine, color = m.RED, stroke_width = 2 })
  nudged_x_v_line:save_state()
  local ss_group = axes:get_secant_slope_group(start_x, graph, {
    dx = start_dx, dx_label = 'dx', df_label = 'df',
    df_line_color = df_color, dx_line_color = dx_color, secant_line_color = secant_line_color,
  })
  local derivative = m.Tex('{df', '\\over \\,', 'dx}', '(', tostring(start_x), ')')
  derivative:set_color_by_tex('df', df_color)
  derivative:set_color_by_tex('dx', dx_color)
  derivative:set_color_by_tex(tostring(start_x), m.RED)
  local df = derivative:get_part_by_tex('df')
  local dx = derivative:get_part_by_tex('dx')
  local input_x = derivative:get_part_by_tex(tostring(start_x))
  derivative:move_to(axes:c2p(7, 4))
  derivative:save_state()
  local deriv_brace = m.Brace(derivative)
  local dx_to_0 = m.Tex('dx', '\\to 0')
  dx_to_0:set_color_by_tex('dx', dx_color)
  dx_to_0:next_to(deriv_brace, m.DOWN)

  -- Introduce graph
  scene:add(axes)
  scene:play(m.Create(graph))
  scene:play(m.Write(graph_label, { run_time = 1 }))
  scene:play(m.Write(derivative))
  scene:wait()
  local input_copy = input_x:copy()
  scene:play(input_copy:animate():next_to(axes:c2p(start_x, 0), m.DOWN))
  scene:play(m.Create(start_x_v_line))
  scene:wait()

  -- ss_group_development
  scene:play(m.Create(ss_group.dx_line), m.Create(ss_group.dx_label))
  scene:wait()
  scene:play(m.Create(ss_group.df_line))
  scene:play(m.Write(ss_group.df_label))
  scene:wait(2)
  scene:play(m.ReplacementTransform(ss_group.dx_label:copy(), dx),
    m.ReplacementTransform(ss_group.df_label:copy(), df), { run_time = 2 })
  scene:play(m.Create(ss_group.secant_line))
  scene:wait()

  -- Let dx approach 0
  scene:section('dx approaches 0', { source = 104 })
  scene:play(m.GrowFromCenter(deriv_brace), m.Write(dx_to_0))
  scene:animate_secant_slope_group_change(ss_group, { target_dx = 0.01, run_time = 5 })
  scene:wait()

  -- Write out fuller limit
  scene:section('df written out', { source = 115 })
  local new_deriv = m.Tex('{f', '(', tostring(start_x), '+', 'dx', ')', '-', 'f', '(', tostring(start_x), ')',
    '\\over \\,', 'dx}')
  new_deriv:set_color_by_tex('dx', dx_color)
  new_deriv:set_color_by_tex('f', df_color)
  new_deriv:set_color_by_tex(tostring(start_x), m.RED)
  local covered, pairs_ = {}, {}
  for _, s in ipairs({ 'f', 'over', 'dx', '(', tostring(start_x), ')' }) do
    local targets = new_deriv:get_parts_by_tex(s)
    pairs_[#pairs_ + 1] = { m.VGroup(derivative:get_part_by_tex(s)), targets }
    for _, part in ipairs(targets.submobjects) do covered[part] = true end
  end
  local uncovered = m.VGroup()
  for _, part in ipairs(new_deriv.submobjects) do
    if not covered[part] then uncovered:add(part) end
  end
  new_deriv:move_to(derivative)
  local new_brace = m.Brace(new_deriv, m.DOWN)

  scene:animate_secant_slope_group_change(ss_group, { target_dx = start_dx, run_time = 2 })
  scene:play(m.Create(nudged_x_v_line))
  scene:wait()
  local anims = {}
  for _, pair in ipairs(pairs_) do
    anims[#anims + 1] = m.ReplacementTransform(pair[1], pair[2], { run_time = 2 })
  end
  anims[#anims + 1] = m.Transform(deriv_brace, new_brace)
  anims[#anims + 1] = dx_to_0:animate():next_to(new_brace, m.DOWN)
  scene:play(unpack(anims))
  scene:play(m.Write(uncovered, { run_time = 2 }))
  scene:wait()

  -- Introduce limit notation
  scene:section('Limit notation', { source = 128 })
  local lim = m.Tex('\\lim'):scale(1.3)
  dx_to_0:generate_target()
  dx_to_0.target:scale(0.7)
  dx_to_0.target:next_to(lim, m.DOWN, m.SMALL_BUFF)
  local lim_group = m.VGroup(lim, dx_to_0.target)
  lim_group:move_to(new_deriv, m.LEFT)

  scene:play(m.ReplacementTransform(deriv_brace, lim), m.MoveToTarget(dx_to_0),
    new_deriv:animate():next_to(lim_group, m.RIGHT), { run_time = 2 })
  for _, sc in ipairs({ { 1.2, m.YELLOW }, { 1 / 1.2, m.WHITE } }) do
    scene:play(lim:animate():scale(sc[1]):set_color(sc[2]), { lag_ratio = 0.5 })
  end
  scene:wait(2)
  scene:animate_secant_slope_group_change(ss_group, { target_dx = 0.01, run_time = 5,
    added_anims = { m.Transform(nudged_x_v_line, start_x_v_line, { run_time = 5 }) } })
  scene:wait(2)

  ctx.refresh = {
    axes = axes, graph = graph, graph_label = graph_label, ss_group = ss_group,
    derivative = derivative, new_deriv = new_deriv, lim = lim, dx_to_0 = dx_to_0,
    start_x_v_line = start_x_v_line, nudged_x_v_line = nudged_x_v_line, input_copy = input_copy,
    start_dx = start_dx, dx_color = dx_color,
  }
end
