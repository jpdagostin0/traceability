-- Composing nudges (7:16-7:44): partial f over partial x cancels with dx,
-- partial f over partial y with dy, and the two terms are the two paths by
-- which dt reaches f; each is only part of the change in f, together they
-- are all of it.
--
-- Adapted from 3Blue1Brown's ComputationalNetwork (_2018/mvcr.py of
-- github.com/3b1b/videos: draw_network, talk_through_mvcr_parts), with the
-- network t -> x, y -> f of this video in place of x -> f, g -> h; the video
-- itself shows this on the blackboard. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

--- A node of the network: the variable with a white box around it.
local function node(tex, color, point)
  local label = m.Tex(tex, { font_size = 59, color = color }):move_to(point)
  local box = m.Rectangle({ width = 0.8, height = 0.8, color = m.WHITE, stroke_width = 2 }):move_to(point)
  return m.VGroup(label, box)
end

return function(scene, b)
  scene:section('Composing nudges', { source = 436 })
  local keep = {}
  for _, mob in ipairs(b.rule:get_family()) do keep[mob] = true end
  keep[b.rule_box] = true
  local others = m.VGroup()
  for _, mob in ipairs(scene.mobjects) do
    if not keep[mob] then others:add(mob) end
  end
  local rule = m.VGroup(b.rule, b.rule_box)
  scene:play(m.FadeOut(others), rule:animate():scale(1.15):move_to({ 0, -3.0, 0 }), { run_time = 1 })

  -- draw_network
  local t = node('t', B.T_COLOR, { -3.6, 1.4, 0 })
  local x = node('x', B.X_COLOR, { 0, 3.2, 0 })
  local y = node('y', B.Y_COLOR, { 0, -0.4, 0 })
  local f = node('f', B.F_COLOR, { 3.6, 1.4, 0 })
  local function edge(a, c) return m.Line(a[2]:get_right(), c[2]:get_left(), { color = m.GREY_A, stroke_width = 3 }) end
  local tx, ty, xf, yf = edge(t, x), edge(t, y), edge(x, f), edge(y, f)
  scene:play(m.Write(t[1]), m.FadeIn(t[2]), { run_time = 0.8 })
  scene:play(m.Create(tx), m.Create(ty), m.ReplacementTransform(t[2]:copy(), x[2]),
    m.ReplacementTransform(t[2]:copy(), y[2]), { run_time = 0.8 })
  scene:play(m.Write(x[1]), m.Write(y[1]), { run_time = 0.6 })
  scene:play(m.Create(xf), m.Create(yf), m.ReplacementTransform(x[2]:copy(), f[2]),
    m.ReplacementTransform(y[2]:copy(), f[2]), m.Write(f[1]), { run_time = 0.8 })

  -- show_four_derivatives: each edge's factor.
  local function on_edge(tex, color, line, dir)
    return m.Tex(tex, { display = true, font_size = 40, color = color }):next_to(line:get_center(), dir, 0.12)
  end
  local derivs = m.VGroup(
    on_edge(B.DXDT_TEX, B.X_COLOR, tx, m.UL), on_edge(B.DYDT_TEX, B.Y_COLOR, ty, m.DL),
    on_edge(B.FX_TEX, m.WHITE, xf, m.UR), on_edge(B.FY_TEX, m.WHITE, yf, m.DR)
  )
  scene:play(m.LaggedStartMap(m.FadeInFromDown, derivs, { lag_ratio = 0.3, run_time = 1 }))

  -- talk_through_mvcr_parts: what cancels, and the two paths.
  scene:section('Partial f cancels with dx', { source = 441 })
  local r = b.rule
  local rect = m.SurroundingRectangle(m.VGroup(r[3], r[4]), { color = m.TEAL, buff = 0.1 })
  local x_slashes = m.VGroup(B.slash(r[3], 'lower'), B.slash(r[4], 'upper'))
  scene:play(m.Create(rect))
  scene:play(m.Create(x_slashes, { lag_ratio = 0.5 }))
  scene:wait(1.5)
  scene:section('and partial y with dy', { source = 446 })
  local y_slashes = m.VGroup(B.slash(r[6], 'lower'), B.slash(r[7], 'upper'))
  scene:play(rect:animate():become(m.SurroundingRectangle(m.VGroup(r[6], r[7]), { color = m.TEAL, buff = 0.1 })),
    m.FadeOut(x_slashes))
  scene:play(m.Create(y_slashes, { lag_ratio = 0.5 }))
  scene:wait(0.5)

  scene:section('Two paths from t to f', { source = 449 })
  local top_lines = m.VGroup(tx, xf)
  local bottom_lines = m.VGroup(ty, yf)
  scene:play(m.FadeOut(y_slashes),
    rect:animate():become(m.SurroundingRectangle(m.VGroup(r[3], r[4]), { color = m.TEAL, buff = 0.1 })))
  scene:play(m.ShowCreationThenDestruction(top_lines:copy():set_stroke(m.YELLOW, 6),
    { lag_ratio = 1, run_time = 1.5 }))
  scene:section('Each only part of the change', { source = 453 })
  scene:play(rect:animate():become(m.SurroundingRectangle(m.VGroup(r[6], r[7]), { color = m.TEAL, buff = 0.1 })))
  scene:play(m.ShowCreationThenDestruction(bottom_lines:copy():set_stroke(m.YELLOW, 6),
    { lag_ratio = 1, run_time = 1.5 }))
  -- One long caption here needs a second more than the video gives it.
  scene:wait(2.5)

  scene:section('Together, all of the change in f', { source = 457 })
  scene:play(rect:animate():become(m.SurroundingRectangle(m.VGroup(r[3], r[4], r[5], r[6], r[7]),
    { color = m.TEAL, buff = 0.1 })))
  for _ = 1, 2 do
    local a = top_lines:copy():set_stroke(m.YELLOW, 6)
    local c = bottom_lines:copy():set_stroke(m.YELLOW, 6)
    scene:play(m.ShowCreationThenDestruction(a, { lag_ratio = 1, run_time = 1.5 }),
      m.ShowCreationThenDestruction(c, { lag_ratio = 1, run_time = 1.5 }))
  end
  scene:play(m.FadeOut(rect))
  scene:wait(1)
end
