-- IntuitionEvaporating (derivative_supplements.py): appeal to integration
-- by parts, and the students' intuition floats away.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Intuition evaporating', 1252)
  local staging = m.TeacherStudents(scene)
  local morty, stds = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())
  local screen = staging:get_screen()
  -- Twelve words at fixed pseudo-random spots (random.uniform(-4, 4)).
  local offsets = { -3.1, 1.7, -0.4, 3.6, -2.2, 0.9, 2.8, -3.8, 0.1, -1.5, 2.2, -0.9 }
  local words = m.VGroup()
  local top = stds[2]:get_top()[2] - 0.5
  for _, x in ipairs(offsets) do
    words:add(m.Text('Intuition', { font_size = 36 }):move_to({ stds[2]:get_x() + x, top, 0 }))
  end
  scene:play(morty:animate():change('raise_right_hand'),
    stds[1]:animate():change('pondering', screen), stds[2]:animate():change('pondering', screen),
    stds[3]:animate():change('pondering', screen))
  scene:wait()
  local rises = { lag_ratio = 0.1, run_time = 6 }
  for i = 1, words:len() do
    local word = words[i]
    rises[i] = m.UpdateFromAlphaFunc(word, function(mob, a)
      mob:set_y(top + 2 * a)
      mob:set_opacity(m.there_and_back(a))
    end)
  end
  scene:play(
    stds[1]:animate():change('tired', screen), stds[2]:animate():change('tired', screen),
    stds[3]:animate():change('tired', screen), morty:animate():change('guilty'),
    m.LaggedStart(unpack(rises)))
  scene:remove(words)
end
