-- TranslateToNewLanguage: a function made of five exponential pieces (picked
-- out of the grid of e^{st} over the s-plane); its transform F(s), plotted as
-- |F(s)| over the s-plane, has a spike, a pole, above each of those s.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Preview: spikes over the s-plane', { source = 398 })
  local keep = scene.mobjects
  scene:clear()
  L.flat(scene)
  local samples = { { -2, 2 }, { -2, -2 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }
  local weights = { { -1, 0 }, { -1, 0 }, { 0, 1 }, { 2, 0 }, { 0, -1 } }
  local function func(t)
    local total = 0
    for i, s in ipairs(samples) do
      local er, ei = L.cexp(0.1 * s[1] * t, s[2] * t)
      total = total + (weights[i][1] * er - weights[i][2] * ei)
    end
    return total
  end
  -- Graph of f on the left, fixed in frame.
  local axes = m.Axes({ x_range = { 0, 8, 1 }, y_range = { -1, 6, 0.5 }, x_length = 3.27, y_length = 7,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:to_edge(m.LEFT):shift(0.5 * m.DOWN)
  local graph = axes:plot(func, { color = m.BLUE, stroke_width = 4, samples = 200 })
  local graph_label = L.tex('f({t})', { font_size = 72 }):move_to(axes):to_edge(m.UP, m.LARGE_BUFF)
  local left = m.VGroup(axes, graph, graph_label)
  left:fix_in_frame()
  -- The s-plane and its grid of exponentials.
  local s_plane = L.plane({ -3, 3 }, { -3, 3 }, { width = 7.5, labels = false })
  s_plane:move_to(3.75 * m.RIGHT)
  local pieces, key = m.VGroup(), m.VGroup()
  local is_key = {}
  for _, s in ipairs(samples) do is_key[s[1] .. ',' .. s[2]] = true end
  for a = -2, 2 do
    for b = -2, 2 do
      local icon = L.exp_icon(a, b):move_to(s_plane:n2p(a, b))
      pieces:add(icon)
      if is_key[a .. ',' .. b] then key:add(icon) end
    end
  end
  local name = m.Text('S-plane', { font_size = 72 }):next_to(pieces, m.UP, m.MED_SMALL_BUFF)
  scene:play(m.FadeIn(axes), m.Create(graph), m.FadeIn(graph_label), m.FadeIn(name),
    m.LaggedStartMap(m.FadeIn, pieces, { lag_ratio = 0.05 }), { run_time = 2 })
  scene:wait()
  local wl = m.VGroup()
  local wtex = { '\\times -1', '\\times -1', '\\times -i', '\\times 2', '\\times i' }
  local key_order = { { -2, 2 }, { -2, -2 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }
  for i, s in ipairs(key_order) do
    wl:add(m.Tex(wtex[i], { font_size = 22 }):move_to(s_plane:n2p(s[1], s[2]) + m.vec(0, 0.32, 0)))
  end
  local fades = {}
  for _, icon in ipairs(pieces.submobjects) do
    local k = false
    for _, kk in ipairs(key.submobjects) do if kk == icon then k = true end end
    if not k then fades[#fades + 1] = icon:animate():set_opacity(0.3) end
  end
  fades[#fades + 1] = m.LaggedStartMap(m.FadeIn, wl)
  scene:play(unpack(fades))
  local copies = {}
  for _, icon in ipairs(key.submobjects) do
    copies[#copies + 1] = m.Transform(graph:copy():fix_in_frame(), icon.graph:copy(), { remover = true })
  end
  copies[#copies + 1] = { lag_ratio = 0.1, run_time = 2 }
  scene:play(m.LaggedStart(unpack(copies)))
  scene:wait()
  -- F(s) over the plane.
  scene:section('Poles', { source = 410 })
  local arrow = m.Arrow(m.ORIGIN, 2 * m.RIGHT, { buff = 0, stroke_width = 5 }):next_to(graph_label, m.RIGHT, m.MED_LARGE_BUFF)
  local fancy_L = m.Tex('\\mathcal{L}', { font_size = 60 }):next_to(arrow, m.UP, 0)
  local Fs = L.tex('F({s})', { font_size = 72 }):next_to(arrow, m.RIGHT, m.MED_LARGE_BUFF)
  local top = m.VGroup(arrow, fancy_L, Fs):add_background_rectangle({ buff = 0.15, fill_opacity = 0.8 }):fix_in_frame()
  local lt_graph = m.get_complex_graph(s_plane, function(x, y)
    local fr, fi = 0, 0
    for i, s in ipairs(samples) do
      local a, b = L.cdiv(weights[i][1], weights[i][2], x - s[1], y - s[2])
      fr, fi = fr + a, fi + b
    end
    return fr, fi
  end, { resolution = { 81, 81 }, z_scale = 0.25, max_height = 5, mesh_resolution = { 31, 31 } })
  local small = {}
  for _, icon in ipairs(pieces.submobjects) do small[#small + 1] = icon:animate():scale(0.35) end
  small[#small + 1] = m.FadeOut(wl)
  small[#small + 1] = m.FadeOut(name)
  small[#small + 1] = m.FadeIn(s_plane)
  small[#small + 1] = m.GrowArrow(arrow)
  small[#small + 1] = m.Write(fancy_L)
  small[#small + 1] = m.FadeIn(Fs)
  small[#small + 1] = m.FadeIn(lt_graph)
  L.reorient(scene, 70, 86, { -4.94, -2.45, 3.51 }, 19.43, 3, small)
  scene:section('Each spike is an exponential piece', { source = 425 })
  L.reorient(scene, -10, 85, { -2.18 + 3.75, 0.45, 3.12 }, 11.52, 6)
  L.reorient(scene, 33, 85, { -1.81 + 3.75, 0.13, 2.44 }, 12.25, 6)
  L.reorient(scene, 0, 0, { 2.5, 0, 0 }, 10, 4, { lt_graph:animate():set_opacity(0.3),
    pieces:animate():set_opacity(0.4) })
  for _, icon in ipairs(key.submobjects) do icon:set_opacity(1) end
  scene:play(m.FadeIn(key), m.FadeIn(wl))
  scene:wait(2)
  local _ = keep
end
