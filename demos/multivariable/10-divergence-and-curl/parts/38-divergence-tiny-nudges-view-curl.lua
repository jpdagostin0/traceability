-- DivergenceTinyNudgesView (third part): curl as an average of step cross
-- difference; differences perpendicular to the steps mean rotating flow.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nudges'

return function(scene, ctx)
  scene:section('Step cross difference', { source = 782 })
  scene:clear()
  local s, state = ctx.nudges, ctx.nudges_state
  local sf, point = N.SF, N.POINT
  N.zoomed_camera(scene)
  scene:add(s.plane, s.input_words, state.all_step_vectors, state.all_diff_vectors, state.div_text, state.dot_product)
  scene:add_foreground_mobjects(s.input_dot, s.new_dot)

  -- switch_to_curl_words
  local curl_text = N.operator_text('curl')
  local cross_product = m.TexText('(', 'Step', ') $\\times$ (', 'Difference', ')')
  cross_product[2]:set_color(m.TEAL)
  cross_product[4]:set_color(m.RED)
  cross_product:scale(sf)
  cross_product:add_background_rectangle({ opacity = 1 })
  local group = m.VGroup(curl_text, cross_product)
  group:arrange(m.RIGHT, sf * m.MED_SMALL_BUFF)
  -- Kept inside the zoomed frame (this TeX is wider than manim's).
  local max_width = 0.95 * m.FRAME_WIDTH * sf
  if group:get_width() > max_width then group:set_width(max_width) end
  group:next_to(point + m.UP * (m.FRAME_HEIGHT / 2 * sf), m.DOWN * sf)
  local down = m.DOWN * sf
  scene:play(m.FadeOut(state.dot_product, { shift = down }))
  scene:play(m.FadeIn(cross_product, { shift = down }))
  scene:play(m.FadeOut(state.div_text, { shift = down }))
  scene:play(m.FadeIn(curl_text, { shift = down }))
  scene:wait()

  -- rotate_difference_vectors
  local names = { 'Counterclockwise rotation', 'Clockwise rotation' }
  for i, k in ipairs({ 0.6, -0.6 }) do
    if i == 2 then scene:section(names[i], { source = 795 }) end
    N.move_diffs(scene, state, function(a)
      local st = N.step(a)
      return m.vec(-st[2], st[1], 0) * k
    end, 2)
    scene:wait()
    N.show_stream_lines(scene, function(p)
      local d = p - point
      return m.vec(-d[2], d[1], 0) * k
    end)
    scene:wait()
  end
end
