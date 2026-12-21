-- CarJourneyApproximation: the real, smooth motion above a motion that
-- jumps between constant speeds five times.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

--- v_rate_func held constant on each of `n` steps, integrated and
--- normalised (get_approximated_rate_func; exact, no quadrature needed).
local function approximated_rate_func(n)
  local steps, total = {}, 0
  for k = 0, n - 1 do
    steps[k] = V.v_rate_func(k / n) / n
    total = total + steps[k]
  end
  return function(t)
    local k = math.min(math.floor(t * n), n - 1)
    local sum = 0
    for j = 0, k - 1 do sum = sum + steps[j] end
    sum = sum + V.v_rate_func(k / n) * (t - k / n)
    return sum / total
  end
end

local function play(scene, n_jumps, bottom_words)
  local points = { m.LEFT * 5 + m.UP, m.LEFT * 5 + m.DOWN * 2 }
  local cars = { m.Car(), m.Car() }
  for i = 1, 2 do cars[i]:move_to(V.car_spot(cars[i], points[i])) end
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_WIDTH / 2)
  local words = { m.TexText('Real motion (smooth)'):shift(m.UP * 3), m.TexText(bottom_words):shift(m.DOWN * 0.5) }
  words[2]:set_color(m.GREEN)
  scene:add(h_line, cars[1], cars[2], words[1], words[2])
  scene:wait()
  scene:play(m.MoveCar(cars[1], V.car_spot(cars[1], points[1] + m.RIGHT * 10), { run_time = 5, rate_func = V.s_rate_func }),
    m.MoveCar(cars[2], V.car_spot(cars[2], points[2] + m.RIGHT * 10), { run_time = 5, rate_func = approximated_rate_func(n_jumps) }))
  scene:wait()
end

return function(scene)
  scene:section('Five jumps', { source = 328 })
  scene:clear()
  play(scene, 5, 'Approximated motion (5 jumps)')
end
