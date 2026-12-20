-- HangOnThere (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- "Hang on...": the step does not equal any finite sum of cosines; ever
-- longer partial sums flash by.
local m = require 'manim'
local R = require 'parts.rods'

return function(scene)
  scene:section('None of these sums is the step', { source = 386 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local student = s.students[3]
  local function small_axes()
    return m.Axes({ x_range = { 0, 1, 0.25 }, y_range = { -1.5, 1.5, 0.5 }, x_length = 3, y_length = 3,
      axis_config = { include_tip = false, stroke_width = 2 } })
  end
  local axes1, axes2 = small_axes(), small_axes()
  local neq = m.Tex('\\neq'):scale(2)
  local group = m.VGroup(axes1, neq, axes2)
  group:arrange(m.RIGHT)
  group:set_height(3.2)
  group:next_to(student:get_corner(m.UL), m.UP, m.LARGE_BUFF)
  group:shift_onto_screen()
  local step = m.VGroup(m.Line(axes1:c2p(0, 1), axes1:c2p(0.5, 1)), m.Line(axes1:c2p(0.5, -1), axes1:c2p(1, -1)))
  step:set_stroke(m.YELLOW, 3)
  group:add(step)
  local wave_graphs = {}
  for j = 1, 50 do
    local g = axes2:plot(function(x) return R.partial(j, x) end, { samples = 120 })
    local u = (j - 1) / 49
    g:set_stroke(m.interpolate_color(m.WHITE, m.PINK, u), 3)
    wave_graphs[j] = g
  end
  local last = wave_graphs[50]
  last:set_stroke(m.PINK, 2)

  s.teacher:change_mode('guilty')
  s:student_says('Hang on\\\\hang on\\\\hang on...', { target_mode = 'surprised', index = 3, run_time = 1 })
  scene:wait()
  student:change_mode('raise_left_hand')
  s:remove_bubbles(0.01)
  scene:play(m.FadeInFromDown(group))
  local prev
  for j = 1, 4 do
    local anims = { m.FadeIn(wave_graphs[j]) }
    if prev then anims[#anims + 1] = prev:animate():set_stroke(nil, 0.1) end
    scene:play(unpack(anims))
    prev = wave_graphs[j]
  end
  local flashes = {}
  for j = 5, 49 do
    local g = wave_graphs[j]
    flashes[#flashes + 1] = m.UpdateFromAlphaFunc(g, function(mob, a)
      mob:set_stroke(nil, 3 * m.there_and_back(a) + 0.1 * a)
    end)
  end
  flashes[#flashes + 1] = { run_time = 5, lag_ratio = 0.2 }
  for j = 5, 49 do wave_graphs[j]:set_stroke(nil, 0) end
  for j = 5, 49 do scene:add(wave_graphs[j]) end
  s.teacher:change_mode('thinking')
  scene:play(m.LaggedStart(unpack(flashes)), prev:animate():set_stroke(nil, 0.1),
    m.FadeIn(last, { rate_func = m.squish_rate_func(m.smooth, 0.9, 1), run_time = 5 }))
  s:play_student_changes({ 'confused', 'confused', 'angry' })
  scene:wait(3)
end
