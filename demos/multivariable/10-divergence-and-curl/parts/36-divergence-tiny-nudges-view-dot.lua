-- DivergenceTinyNudgesView (second part): the dot product of the step with
-- the difference it causes, read as the step turns all the way around;
-- differences along the steps mean outward flow (positive divergence),
-- against them inward flow (negative divergence).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nudges'

return function(scene, ctx)
  scene:section('Step dot difference', { source = 722 })
  scene:clear()
  local s = ctx.nudges
  local sf, point = N.SF, N.POINT
  N.zoomed_camera(scene)
  scene:add(s.plane, s.step_vector, s.diff_vector, s.input_words, s.step_words, s.diff_words)
  scene:add_foreground_mobjects(s.input_dot, s.new_dot)

  -- show_dot_product: a step that turns and the difference it causes.
  local angle = m.ValueTracker(0)
  local moving = m.always_redraw(function()
    local a = angle:get_value()
    return m.VGroup(N.step_arrow(a), N.diff_arrow(a))
  end)
  local div_text = N.operator_text('div')
  local dot_product = m.TexText('(', 'Step', ') $\\cdot$ (', 'Difference', ')')
  dot_product[2]:set_color(m.TEAL)
  dot_product[4]:set_color(m.RED)
  dot_product:scale(sf)
  local group = m.VGroup(div_text, dot_product)
  group:arrange(m.RIGHT, sf * m.MED_SMALL_BUFF)
  -- Kept inside the zoomed frame (this TeX is wider than manim's).
  local max_width = 0.95 * m.FRAME_WIDTH * sf
  if group:get_width() > max_width then group:set_width(max_width) end
  group:next_to(point + m.UP * (m.FRAME_HEIGHT / 2 * sf), m.DOWN, sf * m.MED_SMALL_BUFF)
  dot_product:add_background_rectangle()
  local brace = m.Brace(dot_product, m.DOWN, { buff = m.SMALL_BUFF * sf })
  local value = m.always_redraw(function()
    local a = angle:get_value()
    local step = N.step(a)
    local diff = N.func(point + step) - N.func(point)
    local d = m.DecimalNumber(step[1] * diff[1] + step[2] * diff[2], { include_sign = true })
    d:scale(sf)
    d:next_to(brace, m.DOWN, sf * m.SMALL_BUFF)
    d:add_background_rectangle()
    return d
  end)
  scene:remove(s.step_vector, s.diff_vector)
  scene:add(moving)
  scene:play(m.Write(dot_product))
  scene:play(m.FadeIn(div_text))
  scene:play(m.ShowPassingFlash(m.SurroundingRectangle(div_text, { buff = sf * m.SMALL_BUFF, color = m.YELLOW }),
    { time_width = 0.5 }))
  scene:play(m.GrowFromCenter(brace), m.FadeIn(value))
  scene:wait()

  -- show_circle_of_values
  scene:section('All step directions', { source = 731 })
  local n_samples = 12
  local state = { all_step_vectors = m.VGroup(), all_diff_vectors = m.VGroup(), angles = {} }
  for k = 1, n_samples do
    local a = 2 * math.pi * k / n_samples
    scene:play(m.ChangeValue(angle, a, { run_time = 15 / n_samples, rate_func = m.linear }))
    local step_copy, diff_copy = N.step_arrow(a), N.diff_arrow(a)
    scene:add(step_copy, diff_copy)
    state.all_step_vectors:add(step_copy)
    state.all_diff_vectors:add(diff_copy)
    state.angles[k] = a
  end
  scene:remove(moving)
  scene:play(m.FadeOut(brace), m.FadeOut(value), m.FadeOut(s.step_words), m.FadeOut(s.diff_words))
  scene:wait()

  local names = { 'Outward flow', 'Inward flow' }
  for i, k in ipairs({ 0.6, -0.6 }) do
    scene:section(names[i], { source = i == 1 and 746 or 758 })
    N.move_diffs(scene, state, function(a) return N.step(a) * k end, 3,
      state.all_step_vectors:animate():set_opacity(0.5))
    scene:wait()
    N.show_stream_lines(scene, function(p) return (p - point) * k end)
    scene:wait()
  end
  state.div_text, state.dot_product = div_text, dot_product
  ctx.nudges_state = state
end
