-- BreakDownAFunction (_2019/diffyq/part3/temperature_graphs.py): an
-- arbitrary temperature graph splits into cosine waves; each wave's decaying
-- solution surface is easy, and they add up to the solution for the
-- arbitrary function.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

local TAU, PI = 2 * math.pi, math.pi
local cos, exp = math.cos, math.exp

local K = 0.2

-- initial_func: two smooth steps between -2, 2 and 1.
local function bezier4(a, b, c, d, t)
  local s = 1 - t
  return s * s * s * a + 3 * s * s * t * b + 3 * s * t * t * c + t * t * t * d
end

local function initial_func(x)
  local x1, x2 = TAU / 4 - 1, TAU / 4 + 1
  local x3, x4 = 3 * TAU / 4 - 1.6, 3 * TAU / 4 + 0.3
  local T0, T1, T2 = -2, 2, 1
  if x < x1 then return T0 end
  if x < x2 then return bezier4(T0, T0, T1, T1, (x - x1) / (x2 - x1)) end
  if x < x3 then return T1 end
  if x < x4 then return bezier4(T1, T1, T2, T2, (x - x3) / (x4 - x3)) end
  return T2
end

-- get_fourier_cosine_terms: (1/pi) int_0^tau f(x) cos(n x / 2) dx.
local function fourier_cosine_terms(func, n_terms)
  local samples = 1200
  local f = {}
  for i = 0, samples do f[i] = func(TAU * i / samples) end
  local result = {}
  for n = 0, n_terms - 1 do
    local s = 0
    for i = 0, samples do
      local w = (i == 0 or i == samples) and 0.5 or 1
      s = s + w * f[i] * cos(n * (TAU * i / samples) / 2)
    end
    result[n] = s * (TAU / samples) / PI
  end
  result[0] = result[0] / 2
  return result
end

return function(scene)
  H.begin(scene, 'Breaking down a function', 146)
  local terms = fourier_cosine_terms(initial_func, 40)

  -- set_axes
  local top_cfg = TG.config({ z_unit = 0.75, z_min = -2, y_max = 20 })
  local top_axes = TG.get_three_d_axes(top_cfg)
  local top_y = top_axes.y_axis
  top_axes:remove(top_y)
  local top = m.VGroup(top_axes, top_y)
  TG.orient_three_d_mobject(top)
  top:scale(0.75)
  top:center()
  top:to_edge(m.UP)

  local low_cfg = TG.config({ z_min = -3, z_unit = 1 })
  local lows = m.VGroup()
  for _ = 1, 4 do
    local axes = TG.get_three_d_axes(low_cfg, { include_labels = false })
    local y = axes.y_axis
    axes:remove(y)
    lows:add(m.VGroup(axes, y))
  end
  for _, g in ipairs(lows.submobjects) do TG.orient_three_d_mobject(g) end
  lows:arrange(m.RIGHT, lows[1]:get_width() / 3)
  lows:set_width(m.FRAME_WIDTH - 2.5)
  lows:next_to(top, m.DOWN, m.LARGE_BUFF)
  lows:to_edge(m.LEFT)

  -- setup_graphs
  local top_graph = TG.get_initial_state_graph(top_axes, initial_func, { color = m.YELLOW, stroke_width = 4 })
  local low_graphs, low_surfaces = m.VGroup(), m.VGroup()
  for i, g in ipairs(lows.submobjects) do
    local n, A = i - 1, terms[i - 1]
    local axes = g[1]
    low_graphs:add(TG.get_initial_state_graph(axes, function(x) return A * cos(n * x / 2) end))
    low_surfaces:add(TG.get_surface(axes, function(x, t) return A * cos(n * x / 2) * exp(-K * (n / 2) ^ 2 * t) end,
      { fine = 2 }))
  end
  local top_surface = TG.get_surface(top_axes, function(x, t)
    local s = 0
    for n = 0, 39 do
      local d = exp(-K * (n / 2) ^ 2 * t)
      if d < 1e-4 then break end
      s = s + terms[n] * cos(n * x / 2) * d
    end
    return s
  end, { fine = 2 })

  -- show_break_down
  local plusses = m.VGroup()
  for _, g in ipairs(lows.submobjects) do
    plusses:add(m.Tex('+'):next_to(g[1].x_axis:get_end(), m.RIGHT, m.MED_SMALL_BUFF))
  end
  local dots = m.Tex('\\cdots')
  dots:next_to(plusses, m.RIGHT, m.MED_SMALL_BUFF)
  local arrow = m.CurvedArrow(dots:get_right(), top_graph:get_end() + m.DOWN * 1.4 + m.RIGHT * 1.7,
    { angle = 90 * H.DEG })
  local top_words = m.TexText('Arbitrary\\\\function', { color = m.YELLOW })
  top_words:next_to(top, m.LEFT, m.MED_LARGE_BUFF)
  top_words:shift_onto_screen()
  local top_arrow = m.Arrow(top_words:get_right(), top_graph[1]:point_from_proportion(0.3))
  local low_words = m.TexText('Sine curves', { color = m.BLUE })
  low_words:next_to(lows, m.DOWN, m.MED_LARGE_BUFF)

  scene:add(top_axes)
  scene:play(m.Create(top_graph))
  scene:play(m.FadeIn(top_words, { shift = m.RIGHT }), m.Create(top_arrow))
  scene:wait()
  local anims = { m.LaggedStartMap(m.FadeIn, m.VGroup(lows[1][1], lows[2][1], lows[3][1], lows[4][1])),
    m.FadeIn(low_words, { shift = m.UP }),
    m.LaggedStartMap(m.FadeInFromDown, m.VGroup(plusses, dots)) }
  for _, lg in ipairs(low_graphs.submobjects) do anims[#anims + 1] = m.TransformFromCopy(top_graph, lg) end
  scene:play(unpack(anims))
  scene:play(m.Create(arrow))
  scene:wait()

  -- show_solutions_for_waves
  local anims1, anims2 = {}, { m.Create(top_y) }
  for i, g in ipairs(lows.submobjects) do
    anims1[#anims1 + 1] = m.Create(g[2])
    anims1[#anims1 + 1] = m.Write(low_surfaces[i], { run_time = 2 })
    anims2[#anims2 + 1] = m.TransformFromCopy(low_surfaces[i], top_surface)
  end
  scene:play(unpack(anims1))
  scene:wait()
  anims2[#anims2 + 1] = { run_time = 2 }
  scene:play(m.LaggedStart(unpack(anims2)))
  scene:wait()

  local low_checks = m.VGroup()
  for _, s in ipairs(low_surfaces.submobjects) do
    low_checks:add(m.Tex('\\checkmark', { color = m.GREEN }):next_to(s:get_top(), m.UP, m.SMALL_BUFF))
  end
  local top_check = m.Tex('\\checkmark', { color = m.GREEN }):scale(1.5)
  top_check:move_to(top:get_corner(m.UR))
  scene:play(m.LaggedStartMap(m.FadeInFromDown, low_checks))
  scene:wait()
  local copies = {}
  for i, c in ipairs(low_checks.submobjects) do copies[i] = m.TransformFromCopy(c, top_check:copy()) end
  scene:play(unpack(copies))
  scene:wait()
end
