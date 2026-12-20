-- TweakMuInFormula and TweakMuInVectorField (phase_space.py): the
-- air resistance mu raised from 0.1 to 0.9 on a slider, and the field
-- changing with it: trajectories spiral in faster.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

return function(scene)
  scene:section('Turning up the air resistance', { source = 991 })
  C.reset(scene)
  local plane = P.plane()
  local mu = m.ValueTracker(0.1)
  local function func_for(muv)
    return function(p)
      local x, y = plane:p2c(p)
      local v = m.pendulum_vector_field_func(m.vec(x, y, 0), muv, P.BIG.gravity, P.BIG.length)
      return plane:c2p(x + v[1], y + v[2]) - plane:c2p(x, y)
    end
  end
  -- Fields at a few values of mu, drawn as the slider passes them.
  local fields = {}
  local function field_at(v)
    local key = math.floor(v * 10 + 0.5)
    if not fields[key] then fields[key] = m.VectorField(func_for(key / 10), { max_magnitude = 3 }) end
    return fields[key]
  end
  local field = m.always_redraw(function() return field_at(mu:get_value()) end)
  scene:add(plane, field)

  -- TweakMuInFormula's overlay.
  local fade = m.Rectangle({ width = 60, height = 40, fill_color = m.BLACK, fill_opacity = 0.75, stroke_width = 0 })
  local ode = C.get_ode():to_edge(m.DOWN, m.LARGE_BUFF)
  ode:add_background_rectangle()
  local lo, hi = ode:get_bounds()
  local mu_x = lo[1] + 0.4 * (hi[1] - lo[1])
  local lil_rect = m.Rectangle({ width = 0.35, height = 0.5, color = m.PINK, stroke_width = 2 })
    :move_to(m.vec(mu_x, (lo[2] + hi[2]) / 2 + 0.05, 0))
  local interval = m.UnitInterval({ unit_size = 6 }):next_to(ode, m.UP, m.LARGE_BUFF)
  local numbers = m.VGroup()
  for i = 0, 5 do
    numbers:add(m.Tex(string.format('%.1f', i * 0.2)):scale(0.6):next_to(interval:n2p(i * 0.2), m.DOWN, m.SMALL_BUFF))
  end
  local big_rect = m.SurroundingRectangle(m.VGroup(interval, numbers), { buff = m.MED_SMALL_BUFF, color = m.PINK,
    stroke_width = 2 })
  big_rect:stretch(1.5, 2):stretch(1.2, 1)
  local arrow = m.Arrow(lil_rect:get_top(), big_rect:point_from_proportion(0.65), { buff = m.SMALL_BUFF, color = m.PINK })
  local slider = m.always_redraw(function()
    local v = mu:get_value()
    local tri = m.Triangle({ fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 }):rotate(math.pi)
      :set_height(0.2):next_to(interval:n2p(v), m.UP, 0)
    local eq = m.Tex('\\mu = ' .. string.format('%.2f', v)):next_to(tri, m.UP, m.SMALL_BUFF):shift(0.4 * m.RIGHT)
    return m.VGroup(tri, eq)
  end)
  local overlay = m.VGroup(fade, ode, lil_rect, interval, numbers, big_rect, arrow)
  scene:add(fade, ode)
  scene:play(m.Create(lil_rect))
  scene:play(m.GrowFromPoint(m.VGroup(interval, numbers), lil_rect:get_center()), m.FadeIn(slider),
    m.TransformFromCopy(lil_rect, big_rect), m.Create(arrow))
  scene:wait()
  scene:play(m.ChangeValue(mu, 0.9, { run_time = 5 }))
  scene:wait()
  scene:play(m.FadeOut(overlay), m.FadeOut(slider), m.ChangeValue(mu, 0.1, { run_time = 1 }))

  -- TweakMuInVectorField
  scene:section('The field with more friction', { source = 1003 })
  scene:play(m.ChangeValue(mu, 0.9, { run_time = 5 }))
  local lines = m.StreamLines(P.fast_field_func(P.BIG, 0.9), { delta_x = 0.7, delta_y = 0.7, x_min = -7.5, x_max = 7.5,
    max_magnitude = 3, stroke_width = 2 })
  scene:add(m.AnimatedStreamLines(lines, {
    line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth', line_anim_config = { run_time = 3, n_segments = 3 } }))
  scene:wait(14)
end
