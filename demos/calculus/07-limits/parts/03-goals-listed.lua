-- GoalsListed: the formal definition of a derivative, the epsilon-delta
-- definition of limits and L'Hopital's rule, faded in one by one.
--
-- Before the list the video previews where the chapter is going, cut from
-- other scenes: the first of the Goals cards over the graph with the boxed
-- formal derivative (DiscussLowercaseDs's end), chapter 3's x^3 cube with
-- its slabs and df, and GraphLimitExpression's graph with the limit 12.
-- Those previews are rebuilt here as stills; the list's yellow highlights
-- come later (part 11), where the video shows them.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'

local PI = math.pi

--- The first Goals card over the graph, the tangent at 2 and the boxed
--- formal definition, with Mortimer.
local function goal_one()
  local title = m.TexText('Goal 1:', 'Formal definition of derivatives', { arg_separator = ' ' })
  title:scale(1.3)
  title:to_corner(m.UL)

  local axes = m.GraphAxes()
  local function func(x)
    local u = 0.3 * x - 1.5
    return -u ^ 3 + 5 * u + 7
  end
  local graph = axes:get_graph(func, { color = m.BLUE })
  local x0, e = 2, 1e-4
  local slope = (func(x0 + e) - func(x0 - e)) / (2 * e)
  local tangent = m.Line(axes:c2p(x0 - 3, func(x0) - 3 * slope), axes:c2p(x0 + 7, func(x0) + 7 * slope),
    { color = m.MAROON_B })
  local v_line = axes:get_vertical_line_to_graph(x0, graph, { line_class = m.DashedLine, color = m.RED, stroke_width = 2 })
  local two = m.Tex('2', { color = m.RED }):next_to(axes:c2p(x0, 0), m.DOWN)
  local picture = m.VGroup(axes, graph, tangent, v_line, two)
  picture:scale(0.55)
  picture:to_corner(m.DL, m.SMALL_BUFF)
  picture:shift(m.LEFT * 0.4)

  local lhs = m.Tex('{df', '\\over', 'dx}', '(', '2', ')', '=')
  lhs:set_color_by_tex('df', m.YELLOW)
  lhs:set_color_by_tex('dx', m.GREEN)
  lhs:set_color_by_tex('2', m.RED)
  local lim = m.VGroup(m.Tex('\\lim'):scale(1.3), m.Tex('h', '\\to 0'))
  lim[2]:set_color_by_tex('h', m.GREEN)
  lim[2]:scale(0.7)
  lim[2]:next_to(lim[1], m.DOWN, m.SMALL_BUFF)
  local quotient = m.Tex('{f', '(', '2', '+', 'h', ')', '-', 'f', '(', '2', ')', '\\over \\,', 'h}')
  quotient:set_color_by_tex('h', m.GREEN)
  quotient:set_color_by_tex('f', m.YELLOW)
  quotient:set_color_by_tex('2', m.RED)
  quotient:next_to(lim, m.RIGHT)
  local rhs = m.VGroup(lim, quotient)
  local box = m.SurroundingRectangle(rhs, { color = m.GREEN_B })
  local formula = m.VGroup(lhs, m.VGroup(rhs, box))
  formula[2]:next_to(lhs, m.RIGHT)
  formula:next_to(picture, m.RIGHT, -1.2)
  formula:shift(m.UP * 1.1)

  local morty = m.Mortimer()
  morty:scale(0.8)
  morty:to_corner(m.DR)
  morty:shift(m.LEFT * 1.2)
  morty:look_at(formula)
  return m.VGroup(title, picture, formula, morty)
end

-- Chapter 3's cube preview (NudgeSideLengthOfCube): x^3 as a cube, its
-- three thin slabs pulled away, and one slab beside df.
local function prism(w, h, d, color, opacity)
  local function rect(rw, rh)
    return m.Rectangle({ width = rw, height = rh, fill_color = color, fill_opacity = opacity,
      stroke_color = m.WHITE, stroke_width = 0.5 })
  end
  local front = rect(w, h)
  local box = m.VGroup(front)
  for _, vect in ipairs({ m.LEFT, m.RIGHT, m.UP, m.DOWN }) do
    local side = (vect == m.LEFT or vect == m.RIGHT) and rect(d, h) or rect(w, d)
    side:next_to(front, vect, 0)
    -- Turned back about the front's edge, as chapter 3's get_prism.
    local axis = m.vec(vect[2], -vect[1], 0)
    side:rotate(PI / 2, { axis = axis, about_point = front:get_critical_point(vect) })
    box:add(side)
  end
  return box
end

local function cube_preview()
  local x, dx = 3, 0.2
  local title = m.Tex('f(x) = x^3')
  title:shift(m.LEFT * m.FRAME_WIDTH / 4)
  title:to_edge(m.UP)
  local cube = prism(x, x, x, m.BLUE, 0.3)
  local slabs = m.VGroup()
  for _, v in ipairs({ m.vec(0, 0, 1), m.vec(0, 1, 0), m.vec(1, 0, 0) }) do
    local slab = prism(v[1] == 1 and dx or x, v[2] == 1 and dx or x, v[3] == 1 and dx or x, m.YELLOW, 0.6)
    slab:next_to(cube, v, 0)
    slab:shift(v * 0.5)
    slabs:add(slab)
  end
  local group = m.VGroup(cube, slabs)
  group:rotate(PI / 12, { axis = m.UP + m.RIGHT })
  group:to_edge(m.LEFT, 2 * m.LARGE_BUFF)
  group:shift(m.DOWN * 0.6)
  local brace = m.Brace(cube, m.LEFT)
  local x_label = m.Tex('x'):next_to(brace, m.LEFT, m.SMALL_BUFF)
  local dx_label = m.Tex('dx'):next_to(slabs[2], m.LEFT, m.MED_LARGE_BUFF)
  local df = m.Tex('df', '=')
  df[1]:set_color(m.YELLOW)
  df:next_to(title, m.RIGHT, m.LARGE_BUFF)
  df:shift(m.DOWN * 0.6)
  local face = prism(x * 0.8, x * 0.8, dx, m.YELLOW, 0.8)
  face:next_to(df, m.RIGHT)
  return m.VGroup(title, group, brace, x_label, dx_label, df, face)
end

-- GraphLimitExpression's graph of ((2 + h)^3 - 2^3) / h with its limit.
local function limit_preview()
  local s = G.new(G.GRAPH_LIMIT)
  local func = function(h) return 3 * 2 ^ 2 + 3 * 2 * h + h ^ 2 end
  local graph = G.get_graph(s, func, { color = m.BLUE, clip = { -2, 24 } })
  local limit = m.Tex('\\lim_{h \\to 0}', '{(', '2', '+', 'h', ')', '^3', '-', '(', '2', ')', '^3', '\\over \\,', 'h}',
    '= 12', { arg_separator = '' })
  limit:set_color_by_tex('h', m.GREEN)
  limit:set_color_by_tex('2', m.RED)
  limit:next_to(m.ORIGIN, m.RIGHT, m.LARGE_BUFF)
  limit:to_edge(m.UP)
  return m.VGroup(s.axes, graph, limit)
end

return function(scene)
  scene:section('Three goals', { source = 36 })
  scene:clear()
  local goals = m.VGroup()
  for d, s in ipairs({
    'Formal definition of a derivative',
    '$(\\epsilon, \\delta)$ definition of limits',
    "L'H$\\hat{\\text{o}}$pital's rule",
  }) do
    goals:add(m.TexText(string.format('Goal %d: %s', d, s)))
  end
  goals:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })

  -- The previews, timed to the video's cuts (v40, v51.5, v63.5, v69).
  scene:wait(3.5)
  local one = goal_one()
  scene:play(m.FadeIn(one))
  scene:wait(10)
  local cube = cube_preview()
  scene:play(m.FadeOut(one, { run_time = 0.5 }), m.FadeIn(cube, { run_time = 0.5 }))
  scene:wait(11)

  scene:section('Goal 2: epsilon-delta', { source = 64 })
  local limit = limit_preview()
  scene:play(m.FadeOut(cube, { run_time = 0.5 }), m.FadeIn(limit, { run_time = 0.5 }))
  scene:wait(4.5)
  scene:play(m.FadeOut(limit, { run_time = 0.5 }))
  for i = 1, 2 do
    scene:play(m.FadeIn(goals[i]))
    scene:wait(0.2)
  end

  scene:section("Goal 3: L'Hopital's rule", { source = 72 })
  scene:play(m.FadeIn(goals[3]))
  scene:wait()
end
