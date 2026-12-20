-- DefineDivergence (first half): the field of eight charges with its
-- fluid flow, the sources and sinks pointed out by rings of arrows, then a
-- probe reading the divergence at the sources. The sinks come after
-- DivergenceAtSlowFastPoint (12-define-divergence-sinks.lua).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local VECTOR_FIELD_CONFIG = { length_func = function() return 0.3 end, min_magnitude = 0, max_magnitude = 1 }

return function(scene, ctx)
  scene:section('Sources and sinks', { source = 133 })
  scene:clear()
  local normal = D.normal_source(7)

  -- draw_vector_field: ChangingElectricField's nine particles, shuffled,
  -- one dropped, spread on a grid four wide and weakened.
  local particles = m.VGroup()
  for n = 0, 8 do
    local p = n % 2 == 0 and D.get_proton(0.2) or D.get_electron(0.2)
    p.charge = n % 2 == 0 and 1 or -1
    particles:add(p)
  end
  D.shuffle(particles, 7)
  particles:remove(particles[1])
  particles:arrange_in_grid({ cols = 4, buff = 3 })
  for _, p in ipairs(particles.submobjects) do
    p:shift(m.vec(normal(0.75), normal(0.5), 0))
    p:shift_onto_screen(2 * m.LARGE_BUFF)
    p.charge = p.charge * 0.125
  end
  local pairs_ = {}
  for i, p in ipairs(particles.submobjects) do pairs_[i] = { p:get_center(), p.charge } end
  local func = D.get_force_field_func(pairs_)
  local field = m.VectorField(func, VECTOR_FIELD_CONFIG)
  scene:play(m.LaggedStartMap(m.GrowArrow, field), m.LaggedStartMap(m.GrowFromCenter, particles), { run_time = 4 })
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeOut, particles, { run_time = 2 }))

  -- show_flow
  scene:section('Imagine a fluid', { source = 141 })
  local _, flow = D.stream(func, { delta = 0.45, virtual_time = 5, min_magnitude = 0, max_magnitude = 1,
    stroke_width = 2 })
  scene:add(flow)
  scene:wait(10)

  -- point_out_sources_and_sinks
  local positive, negative = {}, {}
  for _, p in ipairs(particles.submobjects) do
    if p.charge > 0 then positive[#positive + 1] = p:get_center() else negative[#negative + 1] = p:get_center() end
  end
  local names = { 'Sources', 'Sinks' }
  for k, point_set in ipairs({ positive, negative }) do
    scene:section(names[k], { source = k == 1 and 151 or 157 })
    local groups = m.VGroup()
    for _, point in ipairs(point_set) do
      local ring = m.VGroup()
      for i = 0, 11 do
        local a = 2 * math.pi * i / 12
        local v = field:get_vector(point + m.vec(0.5 * math.cos(a), 0.5 * math.sin(a), 0))
        if v then
          v:set_color(m.WHITE)
          v:set_stroke(nil, 2)
          ring:add(v)
        end
      end
      groups:add(ring)
    end
    local grows = {}
    for _, ring in ipairs(groups.submobjects) do grows[#grows + 1] = m.LaggedStartMap(m.GrowArrow, ring, { run_time = 2 }) end
    scene:play(field:animate():set_opacity(0.5), unpack(grows))
    scene:wait(4)
    scene:play(m.FadeOut(groups))
  end
  scene:play(field:animate():set_opacity(1))
  scene:wait()

  -- show_divergence_values
  scene:section('Divergence at a point', { source = 165 })
  local div_func = D.divergence(func)
  local circle = m.Circle({ color = m.WHITE, radius = 0.2 })
  local center_dot = m.Dot(circle:get_center(), { radius = 0.02 })
  local probe = m.VGroup(circle, center_dot)
  probe:move_to(positive[1])
  local label = m.always_redraw(function()
    local t = m.Tex('\\text{div} \\, \\textbf{F}(x, y) = ')
    local d = m.DecimalNumber(div_func(probe:get_center()), { num_decimal_places = 1, include_sign = true })
    local g = m.VGroup(t, d)
    g:arrange(m.RIGHT, m.SMALL_BUFF)
    g:add_background_rectangle()
    g:next_to(probe, m.UP, m.SMALL_BUFF)
    return g
  end)
  scene:play(m.Create(probe))
  scene:add(label)
  scene:wait()
  for i = 2, #positive - 1 do
    scene:play(probe:animate():move_to(positive[i]))
    scene:wait(1.5)
  end
  ctx.divergence = { probe = probe, negative = negative, flow = flow,
    mobjects = { unpack(scene.mobjects) } }
end
