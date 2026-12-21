-- FromVectorsToFunctions: vector addition and scaling, the tools of linear algebra, and the derivative as a transformation of functions.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local function show_vector_addition_and_scaling(scene)
  local plane = scene:add_plane()
  plane:fade()
  local words1 = m.TexText('Vector addition')
  local words2 = m.TexText('Vector scaling')
  for _, words in ipairs({ words1, words2 }) do
    words:add_background_rectangle()
    words:next_to(m.ORIGIN, m.RIGHT):to_edge(m.UP)
  end
  scene:add(words1)

  local v = scene:add_vector({ 2, -1 }, { color = m.MAROON_B })
  local w = scene:add_vector({ 3, 2 }, { color = m.YELLOW })
  local w_saved = w:copy()
  scene:play(w:animate():shift(v:get_end()))
  local vw_sum = scene:add_vector(w:get_end(), { color = m.PINK })
  scene:wait()
  scene:play(m.Transform(words1, words2), m.FadeOut(vw_sum), m.Transform(w, w_saved))
  scene:add(v:copy():fade(), w:copy():fade())
  scene:play(v:animate():scale(2, { about_point = m.ORIGIN }))
  scene:play(w:animate():scale(-0.5, { about_point = m.ORIGIN }))
  scene:wait()
end

local function bring_in_functions(scene)
  local everything = m.VGroup(unpack(scene.mobjects))
  local axes = m.Axes({ x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 }, x_length = 14, y_length = 8,
    axis_config = { include_tip = false } })
  axes:shift(m.LEFT * m.FRAME_WIDTH)
  -- The video plots the labelled 1/9 x^3 - x (its derivative, 1/3 x^2 - 1,
  -- follows), not fg_scene_config's (x^3 - 9x)/20.
  local function cubic(x) return x ^ 3 / 9 - x end
  local graph = m.FunctionGraph(cubic, { x_range = { -5, 5 }, color = m.MAROON_B, samples = 160 })
  graph.func = cubic
  local func_tex = m.Tex('\\frac{1}{9}x^3 - x', { color = m.MAROON_B })
  func_tex:shift(m.RIGHT * 5.5 + m.UP * 2)

  local words = m.VGroup()
  for _, s in ipairs({ 'Linear transformations', 'Null space', 'Dot products', 'Eigen-everything' }) do
    words:add(m.TexText(s):add_background_rectangle())
  end
  words:set_color_by_gradient(m.BLUE_B, m.BLUE_D)
  words:arrange(m.DOWN, m.MED_SMALL_BUFF, { aligned_edge = m.LEFT })
  words:to_corner(m.UL)
  words:set_z_index(10)
  scene:play(m.FadeIn(words, { lag_ratio = 0.5, run_time = 3 }))
  scene:wait()
  scene:section('Functions too', { source = 226 })
  scene:play(axes:animate():shift(m.RIGHT * m.FRAME_WIDTH), everything:animate():shift(m.RIGHT * m.FRAME_WIDTH))
  scene:remove(everything)
  scene:play(m.Create(graph))
  scene:play(m.Write(func_tex, { run_time = 2 }))
  scene:wait(2)

  local top_word = words[1]
  local rest = m.VGroup(words[2], words[3], words[4])
  scene:play(m.FadeOut(rest), top_word:animate():shift(m.LEFT * top_word:get_center()[1]))
  scene:wait()
  return func_tex, graph
end

local function show_derivative(scene, func_tex, graph)
  local new_graph = m.FunctionGraph(function(x) return x * x / 3 - 1 end, { x_range = { -5, 5 }, color = m.YELLOW,
    samples = 160 })
  local target = func_tex:copy()
  local lp, rp = m.Tex('('), m.Tex(')')
  lp:set_height(func_tex:get_height())
  rp:set_height(func_tex:get_height())
  local L, equals = m.Tex('L'), m.Tex('=')
  local deriv = m.Tex('\\frac{d}{dx}')
  local new_func = m.Tex('\\frac{1}{3}x^2 - 1', { color = m.YELLOW })
  local group = m.VGroup(L, lp, target, rp, equals, new_func)
  group:arrange(m.RIGHT)
  group:shift(m.UP * 2):to_edge(m.LEFT, m.MED_LARGE_BUFF)
  local rect = m.BackgroundRectangle(group)
  scene:add(rect)
  deriv:move_to(L, m.RIGHT)

  scene:play(m.Transform(func_tex, target), m.Write(L), m.Write(lp), m.Write(rp), m.Write(equals), m.Write(new_func))
  scene:wait()
  local faded_graph = graph:copy():fade()
  scene:add(faded_graph)
  scene:remove(rect, L, lp, func_tex, rp, equals, new_func)
  scene:add(rect, L, lp, func_tex, rp, equals, new_func)
  scene:play(m.Transform(graph, new_graph, { run_time = 2 }))
  scene:wait()
  scene:section('The derivative', { source = 239 })
  scene:play(m.Transform(L, deriv))
  -- ShowSlopes: a yellow tangent line slides along the faded graph.
  local line = m.Line(m.LEFT, m.RIGHT, { color = m.YELLOW })
  local f = C.DEFAULT_FUNCTIONS[1]
  scene:play(m.UpdateFromAlphaFunc(line, function(l, alpha)
    local x = -5 + 10 * alpha
    local slope = (f(x + 0.01) - f(x - 0.01)) / 0.02
    local a = math.atan(slope)
    local p = m.vec(x, f(x), 0)
    l:put_start_and_end_on(p - m.vec(math.cos(a), math.sin(a), 0), p + m.vec(math.cos(a), math.sin(a), 0))
  end, { run_time = 5, rate_func = m.linear }))
  scene:remove(line)
  scene:wait()
end

return function(scene)
  scene:section('Adding and scaling', { source = 208 })
  scene:clear()
  scene:setup_vector_scene()
  show_vector_addition_and_scaling(scene)
  local func_tex, graph = bring_in_functions(scene)
  show_derivative(scene, func_tex, graph)
end
