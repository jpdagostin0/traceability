-- ShowHarmonics (_2019/diffyq/part3/temperature_graphs.py): on a rod of
-- length L the lowest frequency with flat ends is omega = pi / L (the input
-- of the cosine reaches pi as x reaches L); its whole multiples n pi / L,
-- the harmonics, are flat at both ends too, and n = 0 gives a constant.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'
local R = require 'parts.19-simulate-real-sine-curve'
local MS = require 'parts.manipulate-surface'

local TAU, PI = 2 * math.pi, math.pi
local cos = math.cos

return function(scene)
  H.begin(scene, 'Harmonics', 706)
  local L = TAU
  local sim = E.new(scene, E.merge(R.CONFIG, { rod_opacity = 0.75 }))
  sim:add_axes()
  local L_label = m.Tex('L'):next_to(sim.axes:c2p(L, 0), m.DOWN)
  sim.axes:add(L_label)
  local omega = m.ValueTracker(1.27)
  local function f(x) return cos(omega:get_value() * x) end
  local graph = m.always_redraw(function() return sim:graph_at(0, { func = f }) end)
  local rod = m.always_redraw(function() return sim:rod_at(0, nil, nil, 32, { func = f, stroke_width = 0 }) end)

  -- The formula next to "Temperature", with omega = (pi / L) under a brace.
  local label = sim.axes.y_axis.label
  local formula = m.Tex(H.c('= \\cos\\left( \\phantom{2(\\pi / L)} \\cdot {x} \\right)'))
  formula:next_to(label, m.RIGHT, m.SMALL_BUFF)
  -- The phantom's centre: after "= cos(" and half of "2(pi / L)" (a part's
  -- box is the whole formula's, so measure the pieces on their own).
  local prefix = m.Tex(H.c('= \\cos\\left( \\right.')):get_width()
  local slot = m.vec(formula:get_left()[1] + prefix + m.Tex('2(\\pi / L)'):get_width() / 2, formula:get_center()[2], 0)
  local pi_over_L = m.Tex('(\\pi / L)', { color = m.MAROON_B }):move_to(slot)
  local brace = m.Brace(pi_over_L, m.DOWN)
  local omega_sym = m.Tex('\\omega', { color = m.MAROON_B }):next_to(brace, m.DOWN, m.SMALL_BUFF)
  scene:add(formula, brace, omega_sym)
  scene:play(m.FadeIn(rod, { shift = m.RIGHT }))
  scene:play(m.ShowCreationThenFadeAround(L_label))
  scene:wait()
  scene:play(m.FadeIn(graph))
  scene:play(m.FadeInFromDown(pi_over_L))
  scene:play(m.ChangeValue(omega, PI / L, { run_time = 2 }))
  scene:wait()

  -- Show x
  scene:section('As x runs up to L', { source = 717 })
  local x_tracker = m.ValueTracker(0)
  local tip = m.always_redraw(function()
    local p = sim.axes:c2p(x_tracker:get_value(), 0)
    local t = m.Triangle({ color = m.WHITE, fill_opacity = 1, stroke_width = 0 })
    t:rotate(math.pi)
    t:set_height(0.2)
    t:move_to(p, m.DOWN)
    local x = m.Tex('x', { color = m.GREEN }):next_to(t, m.UP, m.SMALL_BUFF)
    x:add_background_rectangle({ buff = m.SMALL_BUFF })
    return m.VGroup(t, x)
  end)
  scene:play(m.FadeIn(tip))
  scene:play(m.ChangeValue(x_tracker, L, { run_time = 3 }))
  scene:wait()
  scene:play(m.FadeOut(tip))

  -- Harmonics
  scene:section('Whole multiples of pi over L', { source = 726 })
  -- n and (pi / L) arranged with SMALL_BUFF, centred where (pi / L) was.
  local n_sym = m.Integer(2, { color = m.MAROON_B })
  local group = m.VGroup(n_sym, pi_over_L:copy()):arrange(m.RIGHT, m.SMALL_BUFF):move_to(slot)
  local n_spot = n_sym:get_center()
  local function place(n) n:move_to(n_spot) end
  scene:play(pi_over_L:animate():move_to(group[2]), m.FadeInFromDown(n_sym),
    m.ChangeValue(omega, 2 * PI / L, { run_time = 2 }))
  scene:wait()
  for _, n in ipairs({ 3, 4, 5, 6, 7, 8, 0 }) do
    if n == 0 then scene:section('Even zero works', { source = 738 }) end
    local new = m.Integer(n, { color = m.MAROON_B })
    place(new)
    scene:play(m.FadeOut(n_sym, { shift = m.UP }), m.FadeIn(new, { shift = m.DOWN }), m.ChangeValue(omega, n * PI / L))
    scene:wait(n == 0 and 2 or 0.5)
    n_sym = new
  end
end
