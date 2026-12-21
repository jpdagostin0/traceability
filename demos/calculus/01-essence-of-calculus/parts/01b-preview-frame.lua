-- PreviewFrame and ProductRuleDiagram: a framed preview of later chapters.
-- The video fills PreviewFrame's frame with footage of chapter 3's growing
-- cube (rebuilt here as a still-life x^3 cube gaining three slabs), then
-- titles it chapter 4 and plays ProductRuleDiagram inside it.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

-- A box seen from the front, its depth going up and to the right.
local DEPTH = m.RIGHT * 0.45 + m.UP * 0.3
local function box(corner, w, h, d, color, opacity)
  local o = DEPTH * d
  local p = function(x, y) return corner + m.RIGHT * x + m.UP * y end
  local style = { fill_color = color, fill_opacity = opacity, stroke_color = color, stroke_width = 1 }
  return m.VGroup(
    m.Polygon(p(0, h), p(w, h), p(w, h) + o, p(0, h) + o, style),
    m.Polygon(p(w, 0), p(w, h), p(w, h) + o, p(w, 0) + o, style),
    m.Polygon(p(0, 0), p(w, 0), p(w, h), p(0, h), style)
  )
end

local function cube_preview(center)
  local x, dx = 2, 0.3
  local corner = center + m.LEFT * 3.4 + m.DOWN * 1.6
  local cube = box(corner, x, x, x, m.BLUE, 0.5)
  local slabs = m.VGroup(
    box(corner + m.RIGHT * x, dx, x, x, m.YELLOW, 0.75),
    box(corner + m.UP * x, x, dx, x, m.YELLOW, 0.75),
    box(corner - DEPTH * dx, x, x, dx, m.YELLOW, 0.75)
  )
  local front = m.Line(corner, corner + m.UP * x)
  local x_brace = m.Brace(front, m.LEFT)
  local x_label = x_brace:get_tex('x')
  local dx_line = m.Line(corner + m.UP * x, corner + m.UP * (x + dx))
  local dx_brace = m.Brace(dx_line, m.LEFT)
  local dx_label = dx_brace:get_tex('dx')
  local formula = m.Tex('f(x) = x^3'):move_to(center + m.UP * 2.2 + m.LEFT * 1.5)
  return { cube = cube, slabs = slabs, braces = m.VGroup(x_brace, x_label), dx = m.VGroup(dx_brace, dx_label),
    formula = formula }
end

-- ProductRuleDiagram, built at manim's coordinates and fitted into the frame.
local function product_rule(scene, frame)
  local df, dg = 0.4, 0.2
  local style = { stroke_width = 0, fill_color = m.BLUE, fill_opacity = 0.6 }
  local function rectangle(w, h)
    local o = { width = w, height = h }
    for k, v in pairs(style) do o[k] = v end
    return m.Rectangle(o)
  end
  local rect = rectangle(4, 3):shift(m.DOWN)
  local df_rect, dg_rect, corner_rect = rectangle(df, 3), rectangle(4, dg), rectangle(df, dg)
  local d_rects = m.VGroup(df_rect, dg_rect, corner_rect)
  for i, dir in ipairs({ m.RIGHT, m.DOWN, m.DR }) do
    d_rects[i]:next_to(rect, dir, 0)
    d_rects[i]:set_fill(m.YELLOW, 0.75)
  end
  local f_brace, g_brace = m.Brace(rect, m.UP), m.Brace(rect, m.LEFT)
  local df_brace, dg_brace = m.Brace(df_rect, m.UP), m.Brace(dg_rect, m.LEFT)
  local f_label, g_label = f_brace:get_tex('f'), g_brace:get_tex('g')
  local df_label, dg_label = df_brace:get_tex('df'), dg_brace:get_tex('dg')
  m.VGroup(f_label, df_label):set_color(m.GREEN)
  m.VGroup(g_label, dg_label):set_color(m.RED)
  local deriv = m.Tex('d(', 'f', 'g', ')', '=', 'f', '\\cdot', 'dg', '+', 'g', '\\cdot', 'df')
  deriv:to_edge(m.UP)
  local all = m.VGroup(rect, d_rects, f_brace, g_brace, df_brace, dg_brace, f_label, g_label, df_label, dg_label, deriv)
  all:scale(0.72, { about_point = m.ORIGIN })
  all:move_to(frame:get_center())

  local fg = m.VGroup(f_label:copy(), g_label:copy()):arrange(m.RIGHT, m.SMALL_BUFF):move_to(rect)
  -- The slivers grow out of the rectangle's edges.
  local lines = {
    df_rect:copy():stretch_to_fit_width(0.01):move_to(rect:get_right()),
    dg_rect:copy():stretch_to_fit_height(0.01):move_to(rect:get_bottom()),
    corner_rect:copy():scale(0.01):move_to(rect:get_corner(m.DR)),
  }
  scene:add(rect)
  scene:play(m.GrowFromCenter(f_brace), m.GrowFromCenter(g_brace), m.Write(f_label), m.Write(g_label))
  scene:play(f_label:animate():move_to(fg[1]), g_label:animate():move_to(fg[2]))
  local corner = rect:get_corner(m.DR)
  scene:play(m.GrowFromPoint(df_brace, corner), m.GrowFromPoint(df_label, corner),
    m.GrowFromPoint(dg_brace, corner), m.GrowFromPoint(dg_label, corner),
    m.ReplacementTransform(lines[1], df_rect), m.ReplacementTransform(lines[2], dg_rect),
    m.ReplacementTransform(lines[3], corner_rect))
  scene:wait()
  local spaced = d_rects:copy():space_out_submobjects(1.2)
  local df_shift = spaced[1]:get_center() - df_rect:get_center()
  local dg_shift = spaced[2]:get_center() - dg_rect:get_center()
  scene:play(d_rects:animate():space_out_submobjects(1.2),
    m.VGroup(df_brace, df_label):animate():shift(df_shift), m.VGroup(dg_brace, dg_label):animate():shift(dg_shift))
  -- The labels fly up into d(fg) = f dg + g df.
  local moves = {}
  local pairs_ = { { f_label, 2 }, { g_label, 3 }, { f_label, 6 }, { dg_label, 8 }, { g_label, 10 }, { df_label, 12 } }
  for k, pair in ipairs(pairs_) do
    local alpha = 0.5 * (k - 1) / (#pairs_ - 1)
    local target = deriv[pair[2]]
    local copy = pair[1]:copy()
    local final = target:copy():set_color(pair[1]:get_color())
    moves[#moves + 1] = m.ReplacementTransform(copy, final,
      { rate_func = m.squish_rate_func(m.smooth, alpha, alpha + 0.5) })
  end
  moves[#moves + 1] = m.Write(m.VGroup(deriv[1], deriv[4], deriv[5], deriv[7], deriv[9], deriv[11]))
  moves[#moves + 1] = { run_time = 3 }
  scene:play(unpack(moves))
end

return function(scene)
  -- PreviewFrame starts about 7 s into the Invent calculus section.
  scene:wait(math.max(0, 59 - scene.time))
  scene:clear()
  local frame = m.Rectangle({ height = 9, width = 16, color = m.WHITE })
  frame:set_height(1.5 * m.FRAME_HEIGHT / 2)
  local colors = m.color_gradient({ m.BLUE, m.YELLOW }, 3)
  local titles = {}
  for k, entry in ipairs({ { 3, 'Derivative formulas through geometry' }, { 4, 'Chain rule, product rule, etc.' } }) do
    titles[k] = m.TexText('Chapter ' .. entry[1] .. ':', entry[2], { arg_separator = ' ' })
      :to_edge(m.UP):set_color(colors[k])
  end
  local title = titles[1]
  frame:next_to(title, m.DOWN)
  scene:add(frame, title)

  local c = cube_preview(frame:get_center())
  scene:play(m.FadeIn(c.formula), m.FadeIn(c.cube), m.GrowFromCenter(c.braces[1]), m.Write(c.braces[2]))
  scene:wait(2)
  scene:play(m.FadeIn(c.slabs, { lag_ratio = 0.5 }), m.FadeIn(c.dx), { run_time = 2 })
  scene:wait(math.max(0, 76 - scene.time))

  scene:play(m.Transform(title, titles[2]), m.FadeOut(m.VGroup(c.formula, c.cube, c.slabs, c.braces, c.dx)))
  product_rule(scene, frame)
end
