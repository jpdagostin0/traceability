-- GraphicalIntuitions: graphs, graphs, non-stop graphs; the derivative as
-- a slope and the integral as an area.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Graphs, graphs, graphs', { source = 40 })
  scene:clear()
  local axes = m.GraphAxes({ x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8, 9 } })
  local func = function(x) return 0.1 * (x - 2) * (x - 5) * (x - 7) + 4 end
  -- GraphScene's first graph colour (default_graph_colors) was BLUE.
  local graph = axes:get_graph(func, { clip = true, samples = 160, color = m.BLUE })
  local ss_group = axes:get_secant_slope_group(8, graph, { dx = 0.01, secant_line_length = 6,
    secant_line_color = m.RED })
  local rects = axes:get_riemann_rectangles(graph, { x_range = { 2, 8 }, dx = 0.05, stroke_width = 0 })

  local deriv_text = m.TexText('Derivative $\\rightarrow$', 'slope', { arg_separator = ' ' })
  deriv_text[2]:set_color(m.RED)
  deriv_text:to_edge(m.UP)
  local integral_text = m.TexText('Integral $\\rightarrow$', 'area', { arg_separator = ' ' })
  integral_text[2]:set_color(m.BLUE)
  integral_text:next_to(deriv_text, m.DOWN)

  -- get_graph_words_anim: the words come and go while the graph is drawn.
  local words = m.VGroup()
  for _, w in ipairs({ 'Graphs,', 'graphs,', 'non-stop graphs', 'all day', 'every day',
    'as if to visualize is to graph' }) do
    local word = m.TexText(w)
    word:add_background_rectangle()
    words:add(word)
  end
  words:arrange(m.DOWN)
  words:to_edge(m.UP)
  local word_anims = {}
  for i, word in ipairs(words.submobjects) do
    local start = (i - 1) * 0.6 / ((#words.submobjects - 1) * 0.6 + 1)
    local stop = start + 1 / ((#words.submobjects - 1) * 0.6 + 1)
    word_anims[#word_anims + 1] = m.FadeIn(word, { run_time = 5,
      rate_func = m.squish_rate_func(m.there_and_back, start, stop) })
  end
  scene:play(m.Succession(m.Write(axes), m.Create(graph, { run_time = 2 })), unpack(word_anims))
  scene:remove(words)
  scene:animate_secant_slope_group_change(ss_group, { target_x = 2, rate_func = m.smooth, run_time = 2.5,
    added_anims = { m.Write(deriv_text), m.FadeIn(ss_group, { run_time = 2 }) } })
  scene:play(m.FadeIn(integral_text))
  scene:play(m.LaggedStartMap(function(r) return m.GrowFromEdge(r, m.DOWN) end, rects, { run_time = 2 }))
  scene:wait()
end
