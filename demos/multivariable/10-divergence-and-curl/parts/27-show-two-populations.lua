-- ShowTwoPopulations: foxes (predators) and rabbits (prey); their numbers
-- rise and fall together.
--
-- Changes: the fox and rabbit drawings are simple shapes; the populations
-- evolve for a few seconds (30 in the original) before the phase space.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local P = require 'parts.populations'

return function(scene)
  scene:section('Predators and prey', { source = 464 })
  scene:clear()
  local foxes = P.scatter(P.fox, P.TOTAL, 5)
  local rabbits = P.scatter(P.rabbit, P.TOTAL, 9)

  -- introduce_animals
  local fox, rabbit = foxes[1], rabbits[1]
  local examples = m.VGroup(fox, rabbit)
  for _, mob in ipairs(examples.submobjects) do
    mob:save_state()
    mob:set_height(3)
  end
  examples:arrange(m.LEFT, 2)
  local words = m.VGroup(m.TexText('Predator'), m.TexText('Prey'))
  for i, mob in ipairs(examples.submobjects) do
    words[i]:scale(1.5)
    words[i]:next_to(mob, m.UP)
    scene:play(m.FadeInFromDown(mob), m.Write(words[i], { run_time = 1 }))
  end
  local others_f, others_r = m.VGroup(), m.VGroup()
  for i = 2, P.START_FOXES do others_f:add(foxes[i]) end
  for i = 2, P.START_RABBITS do others_r:add(rabbits[i]) end
  scene:play(m.Restore(fox), m.Restore(rabbit), m.FadeOut(words),
    m.FadeIn(others_f, { lag_ratio = 0.1, run_time = 2 }), m.FadeIn(others_r, { lag_ratio = 0.1, run_time = 2 }))
  scene:remove(fox, rabbit, others_f, others_r)

  -- evolve_system: the phase point follows the field; animal n shows with
  -- opacity clip(count - n, 0, 1).
  local duration = 6
  local path = m.flow_trajectory(P.field, m.vec(P.START_RABBITS, P.START_FOXES, 0), duration, 120)
  local time = m.ValueTracker(0)
  local function counts()
    local s = math.max(0, math.min(1, time:get_value() / duration)) * 120
    local k = math.min(math.floor(s), 119)
    local f = s - k
    local i = 3 * k
    return path[i + 1] + (path[i + 4] - path[i + 1]) * f, path[i + 2] + (path[i + 5] - path[i + 2]) * f
  end
  local herd = m.always_redraw(function()
    local n_rabbits, n_foxes = counts()
    local g = m.VGroup()
    for group, count in pairs({ [foxes] = n_foxes, [rabbits] = n_rabbits }) do
      for n, animal in ipairs(group.submobjects) do
        local o = math.max(0, math.min(1, count - (n - 1)))
        if o > 0 then g:add(animal:copy():set_opacity(o)) end
      end
    end
    return g
  end)
  local labels = m.VGroup(m.TexText('# Foxes: '), m.TexText('# Rabbits: '))
  labels:arrange(m.RIGHT, 2)
  labels:to_edge(m.UP)
  labels:add_background_rectangle()
  local numbers = m.always_redraw(function()
    local n_rabbits, n_foxes = counts()
    local g = m.VGroup()
    for i, count in ipairs({ n_foxes, n_rabbits }) do
      local d = m.Integer(math.floor(count + 0.5))
      d:set_color(m.interpolate_color(m.BLUE, m.RED, math.max(0, math.min(1, (count - 20) / 30))))
      d:next_to(labels[i], m.RIGHT)
      g:add(d)
    end
    return g
  end)
  scene:add(herd)
  scene:play(m.FadeIn(labels), m.FadeIn(numbers))
  scene:play(m.ChangeValue(time, duration, { run_time = duration, rate_func = m.linear }))
end
