-- RecapSPlane (exponentials.py, an SPlane scene): a point s on the s-plane,
-- e^{st} spiralling in the output plane as t runs, and Re[e^{st}] graphed
-- over time; s moves between decay, pure oscillation and growth.
--
-- Adapted from 3Blue1Brown's Laplace series (_2025/laplace/exponentials.py,
-- SPlane / RecapSPlane, of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local G = require 'parts.complex_graph'

local function fmt(v) return string.format('%+.1f', v) end

local function s_text(sr, si)
  -- hide_zero_components_on_complex, include_sign, 1 decimal place.
  local parts = {}
  if math.abs(sr) >= 0.05 or math.abs(si) < 0.05 then parts[#parts + 1] = fmt(sr) end
  if math.abs(si) >= 0.05 then parts[#parts + 1] = fmt(si) .. 'i' end
  return 's = ' .. table.concat(parts, ' ')
end

return function(scene)
  C.start(scene, 'Recap: the s-plane', 70)
  local sr, si, tt = m.ValueTracker(-0.3), m.ValueTracker(0), m.ValueTracker(0)
  local function get_s() return { sr:get_value(), si:get_value() } end

  -- get_s_plane: (-2, 2) at width 7 on the left edge.
  local s_plane = G.s_plane({ x_range = { -2, 2 }, y_range = { -2, 2 }, unit = 7 / 4, font_size = 16 })
  s_plane:to_edge(m.LEFT, 0.1)
  local s_dot = m.always_redraw(function() return G.glow_dot(s_plane.n2p(get_s())) end)
  local s_label = m.always_redraw(function()
    local p = s_plane.n2p(get_s())
    local label = m.Tex(s_text(sr:get_value(), si:get_value()), { font_size = 36, color = C.S_COLOR })
    return label:next_to(p, m.UR, 0.1)
  end)
  scene:add(s_plane, s_dot, s_label)

  -- get_exp_plane: (-2, 2) at width 4 in the lower right.
  local exp_plane = G.s_plane({ x_range = { -2, 2 }, y_range = { -2, 2 }, unit = 1, font_size = 12 })
  exp_plane:to_corner(m.DR):shift(m.LEFT * 0.5)
  local exp_label = C.tex('e^{@s@t}', { font_size = 60 })
  exp_label:next_to(exp_plane:get_corner(m.UL), m.DL, 0.2)
  local clip_x = s_plane:get_right()[1]
  local function out_point(t)
    return exp_plane.n2p(G.exp({ get_s()[1] * t, get_s()[2] * t }))
  end
  local output_path = m.always_redraw(function()
    local t1 = tt:get_value()
    local pts = {}
    local n = math.max(2, math.floor(t1 * 30))
    for i = 0, n do
      local p = out_point(t1 * i / n)
      if p[1] > clip_x and math.abs(p[2]) < 4.5 then pts[#pts + 1] = p end
    end
    if #pts < 2 then return m.VGroup() end
    return m.VMobject(pts, { color = m.TEAL, stroke_width = 2 })
  end)
  local output_dot = m.always_redraw(function()
    local p = out_point(tt:get_value())
    local dot = G.glow_dot(p, m.GREEN)
    local label = C.tex(string.format('e^{@s \\cdot \\textcolor{%s}{%.1f}}', C.hex(C.T_COLOR), tt:get_value()),
      { font_size = 30 })
    label:next_to(p, m.UR, 0.1)
    return m.VGroup(dot, label)
  end)
  scene:add(exp_plane, exp_label, output_path, output_dot)

  -- get_graph_axes, with the x axis squeezed to half.
  local axes = m.Axes({ x_range = { 0, 24, 2 }, y_range = { -2, 2, 1 }, x_length = 6.6, y_length = 2,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:next_to(m.ORIGIN, m.RIGHT, 0.4):to_edge(m.UP, 0.6)
  local axes_bg = m.Rectangle({ width = 8, height = 3, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
  axes_bg:move_to(axes):align_to(s_plane:get_right(), m.LEFT):shift(m.RIGHT * 0.01)
  local t_axis_label = C.tex('@t', { font_size = 36 }):next_to(axes:c2p(24, 0), m.UP, 0.15)
  t_axis_label:shift_onto_screen(m.MED_LARGE_BUFF)
  local y_axis_label = C.tex('\\text{Re}\\left[e^{@s@t}\\right]', { font_size = 36 })
    :next_to(axes:c2p(0, 2), m.UP, 0.1)
  local function re_exp(t)
    local v = G.exp({ sr:get_value() * t, si:get_value() * t })[1]
    return math.max(-2.3, math.min(2.3, v))
  end
  local graph = m.always_redraw(function()
    return axes:plot(re_exp, { x_range = { 0, 24 }, samples = 240, color = m.TEAL, stroke_width = 3 })
  end)
  local v_line = m.always_redraw(function()
    local t = tt:get_value()
    return m.Line(axes:c2p(t, 0), axes:c2p(t, re_exp(t)), { color = m.WHITE, stroke_width = 2 })
  end)
  scene:add(axes_bg, axes, t_axis_label, y_axis_label, graph, v_line)

  local lin = { rate_func = m.linear }
  -- Pre-preamble
  scene:play(m.ChangeValue(si, 1.5), { run_time = 4 })
  scene:play(m.ChangeValue(tt, 2 * math.pi / 1.5, lin), { run_time = 5 })
  scene:play(m.ChangeValue(sr, 0), { run_time = 3 })
  tt:set_value(0)

  -- Play around: s from 0 up to 1.5i, then time runs on.
  scene:section('Oscillation, decay and growth', { source = 84 })
  si:set_value(0)
  scene:play(m.ChangeValue(si, 1.5), { run_time = 4 })
  local t = 0
  local function run(dur, extra)
    t = t + dur
    local anims = { m.ChangeValue(tt, t, lin) }
    if extra then anims[2] = extra end
    anims[#anims + 1] = { run_time = dur }
    scene:play(unpack(anims))
  end
  run(4.5)
  run(1, m.ChangeValue(sr, -0.2, { run_time = 1 }))
  run(2)
  local re = -0.2
  for _, step in ipairs({ -0.8, 1.2, -0.4 }) do
    re = re + step
    run(3, m.ChangeValue(sr, re, { run_time = 3 }))
  end
  run(1)
end
