-- DivergenceTinyNudgesView (first part): zooming in on one point of a
-- field, its output vector, a tiny step to a new point, the new output,
-- and the difference between the two outputs.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nudges'

return function(scene, ctx)
  scene:section('A tiny step', { source = 687 })
  scene:clear()
  local sf, point = N.SF, N.POINT
  -- add_vector_field
  local plane = m.NumberPlane()
  local field = m.VectorField(N.func, { length_func = function(n) return 0.5 * m.sigmoid(n) end })
  scene:add(plane, field)

  -- zoom_in
  local vector = N.true_vector(point)
  local input_dot = m.Dot(point):scale(sf)
  local input_words = m.TexText('$(x_0, y_0)$'):scale(sf)
  input_words:next_to(input_dot, m.DL, m.SMALL_BUFF * sf)
  local output_words = m.TexText('Output'):scale(sf)
  output_words:add_background_rectangle()
  output_words:next_to(vector:get_end(), m.UP, sf * m.SMALL_BUFF)
  output_words:set_color(vector:get_color())
  scene:move_camera({ zoom = 1 / sf, focus = point, run_time = 2,
    added_anims = { m.FadeOut(field), m.FadeIn(vector) } })
  scene:add_foreground_mobjects(input_dot)
  scene:remove(input_dot)
  scene:play(m.FadeIn(input_dot, { shift = m.UR * (m.SMALL_BUFF * sf) }), m.Write(input_words))
  scene:play(m.Indicate(vector), m.Write(output_words))
  scene:wait()

  -- take_tiny_step
  local nudge = m.RIGHT * 0.5
  local nudged_point = point + nudge
  local new_vector = N.true_vector(nudged_point, m.YELLOW)
  local new_dot = m.Dot(nudged_point):scale(sf)
  local step_vector = m.Arrow(point, nudged_point, { buff = 0, color = m.TEAL, stroke_width = 3, tip_length = 0.1 })
  local new_output_words = m.TexText('New output'):scale(sf)
  new_output_words:add_background_rectangle()
  new_output_words:next_to(new_vector:get_end(), m.UP, sf * m.SMALL_BUFF)
  new_output_words:set_color(m.YELLOW)
  local step_words = m.TexText('Step'):scale(sf)
  step_words:next_to(step_vector, m.UP, 0)
  step_words:set_color(m.TEAL)
  step_words:add_background_rectangle()
  local small_step_words = m.TexText('(think tiny step)'):scale(sf)
  small_step_words:next_to(step_words, m.RIGHT, sf * m.MED_SMALL_BUFF)
  small_step_words:set_color(m.TEAL)
  small_step_words:add_background_rectangle()

  local shifted_vector = vector:copy():shift(nudge)
  local diff_vector = m.Arrow(shifted_vector:get_end(), new_vector:get_end(), { buff = 0, color = m.RED,
    stroke_width = 3, tip_length = 0.1, max_tip_length_to_length_ratio = 0.35 })
  local diff_words = m.TexText('Difference'):scale(sf)
  diff_words:add_background_rectangle()
  diff_words:next_to(diff_vector:get_start(), m.UR, 2 * sf * m.SMALL_BUFF)
  diff_words:set_color(m.RED)
  diff_words:rotate(diff_vector:get_angle(), { about_point = diff_vector:get_start() })

  scene:play(m.GrowArrow(step_vector), m.Write(step_words), m.ReplacementTransform(input_dot:copy(), new_dot))
  scene:add_foreground_mobjects(new_dot)
  scene:play(m.FadeIn(small_step_words))
  scene:play(m.FadeOut(small_step_words))
  scene:play(m.ReplacementTransform(vector:copy(), new_vector),
    m.ReplacementTransform(output_words:copy(), new_output_words))
  scene:wait()
  scene:play(m.ReplacementTransform(vector:copy(), shifted_vector, { path_arc = -math.pi / 2 }))
  scene:wait()
  scene:play(m.FadeOut(output_words), m.FadeOut(new_output_words), m.GrowArrow(diff_vector), m.Write(diff_words))
  scene:wait()
  local back = -(vector:get_end() - vector:get_start())
  local moved_diff = diff_vector:copy():shift(back)
  local vs, ss = vector:get_start(), shifted_vector:get_start()
  scene:play(vector:animate():scale(0.001, { about_point = vs }), shifted_vector:animate():scale(0.001, { about_point = ss }),
    m.ReplacementTransform(new_vector, moved_diff), diff_vector:animate():shift(back),
    diff_words:animate():shift(back), { run_time = 2 })
  scene:remove(vector, shifted_vector, moved_diff)
  scene:wait()

  ctx.nudges = {
    plane = plane, input_dot = input_dot, input_words = input_words, new_dot = new_dot,
    step_vector = step_vector, step_words = step_words, diff_vector = diff_vector, diff_words = diff_words,
  }
end
