-- GraphOnePlusOneOverX's setup and methods, shared with
-- RepeatedApplicationGraphically: GraphScene axes from -6 to 6 by -4 to 5,
-- the graphs of 1 + 1/x (green) and y = x (blue) and where they meet.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local G = {}
local PHI, PHI_BRO = (1 + math.sqrt(5)) / 2, (1 - math.sqrt(5)) / 2
G.func_graph_color, G.identity_graph_color = m.GREEN, m.BLUE

function G.setup(scene)
  local axes = m.GraphAxes({ x_min = -6, x_max = 6, x_axis_width = 12, y_min = -4, y_max = 5,
    y_axis_height = 8, y_axis_label = '', graph_origin = m.DOWN * 0.5 })
  axes.x_axis:add_numbers({ -6, -4, -2, 2, 4, 6 }, { font_size = 36 })
  axes.y_axis:add_numbers({ -2, 2 }, { font_size = 36, direction = m.RIGHT })
  scene:add(axes)
  return { scene = scene, axes = axes }
end

function G.add_title(s)
  local title = m.Tex('\\text{Solve: }', '1 + \\frac{1}{x}', '=', 'x', { display = true })
  title[4]:set_color(G.identity_graph_color)
  title[2]:set_color(G.func_graph_color)
  title:to_corner(m.UL)
  s.scene:add(title)
  s.title = title
end

function G.func(x) return 1 + 1 / x end

function G.draw_graphs(s, animate)
  local axes, scene = s.axes, s.scene
  local lower = axes:get_graph(G.func, { x_range = { -10, -0.1 }, color = G.func_graph_color, clip = true, samples = 300 })
  local upper = axes:get_graph(G.func, { x_range = { 0.1, 10 }, color = G.func_graph_color, clip = true, samples = 300 })
  local func_graph = m.VGroup(lower, upper)
  local func_label = axes:get_graph_label(upper, 'y = 1 + \\frac{1}{x}', { x_val = 6, direction = m.UP })
  local identity_graph = axes:get_graph(function(x) return x end, { color = G.identity_graph_color, clip = true })
  local identity_label = axes:get_graph_label(identity_graph, 'y = x', { x_val = 3, direction = m.UL, buff = m.SMALL_BUFF })
  if animate then
    scene:play(m.Create(func_graph), m.Write(func_label), { run_time = 2 })
    scene:play(m.Create(identity_graph), m.Write(identity_label), { run_time = 2 })
    scene:wait()
  else
    scene:add(func_graph, func_label, identity_graph, identity_label)
  end
  s.func_graph, s.identity_graph = func_graph, identity_graph
end

function G.show_solutions(s)
  local axes, scene = s.axes, s.scene
  local function line_at(num)
    local line = m.DashedLine(axes:c2p(num, 0), axes:c2p(num, num), { color = m.WHITE })
    line:fade(0.5)
    return line
  end
  local function flash(line)
    return m.ShowCreationThenDestruction(line:copy():set_stroke(m.YELLOW, nil, 1), { run_time = 2 })
  end
  local phi_line, phi_bro_line = line_at(PHI), line_at(PHI_BRO)
  local arrow_kwargs = { buff = m.SMALL_BUFF, color = m.WHITE, tip_length = 0.15, stroke_width = 3 }
  local phi_decimal = m.Tex('1.618\\dots', { color = m.YELLOW })
  phi_decimal:next_to(phi_line, m.DOWN, m.LARGE_BUFF)
  local phi_arrow = m.Arrow(phi_decimal:get_top(), phi_line:get_bottom(), arrow_kwargs)
  local phi_label = m.Tex('=', '\\varphi')
  phi_label[2]:set_color(m.YELLOW)
  phi_label:next_to(phi_decimal, m.RIGHT)
  local phi_bro_decimal = m.Tex('-0.618\\dots', { color = m.YELLOW })
  phi_bro_decimal:next_to(phi_bro_line, m.UP, m.LARGE_BUFF):shift(m.LEFT * 0.5)
  local phi_bro_arrow = m.Arrow(phi_bro_decimal:get_bottom(), phi_bro_line:get_top(), arrow_kwargs)
  local brother_words = m.TexText("$\\varphi$'s little brother")
  brother_words:next_to(phi_bro_decimal, m.UP, m.MED_SMALL_BUFF, m.RIGHT)

  -- The dashed lines light up yellow every two seconds (cycle_animation).
  scene:play(m.Create(phi_line), flash(phi_line))
  scene:play(m.Write(phi_decimal), m.GrowArrow(phi_arrow))
  scene:play(m.Write(phi_label), flash(phi_line))
  scene:play(flash(phi_line))
  scene:wait(1)
  scene:play(m.Create(phi_bro_line), flash(phi_line), flash(phi_bro_line))
  scene:section("Phi's little brother", { source = 406 })
  scene:play(m.Write(phi_bro_decimal), m.GrowArrow(phi_bro_arrow))
  for _ = 1, 2 do scene:play(flash(phi_line), flash(phi_bro_line)) end
  scene:play(m.Write(brother_words), flash(phi_line), flash(phi_bro_line))
  for _ = 1, 4 do scene:play(flash(phi_line), flash(phi_bro_line)) end
end

return G
