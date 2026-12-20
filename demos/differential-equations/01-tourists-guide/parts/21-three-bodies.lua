-- ThreeBodiesInSpace (staging.py), ThreeBodyTitle and ThreeBodySymbols
-- (wordy_scenes.py): three masses pulling on each other in space, and
-- their 18 coordinates: positions and momenta.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local B = require 'parts.bodies'

local function three_bodies(scene, duration)
  -- masses 1, 6, 3 (RED_E, GREEN_E, BLUE_E), G = 0.5; the original's
  -- random starts are fixed here.
  local bodies = {
    { pos = { 1.2, -0.8, 0.6 }, mass = 1, color = m.RED_E },
    { pos = { -1.1, 0.4, -0.3 }, mass = 6, color = m.GREEN_E },
    { pos = { 0.5, 1.5, -0.9 }, mass = 3, color = m.BLUE_E },
  }
  local function sub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
  local function cross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
  for i, b in ipairs(bodies) do
    local diffs = {}
    for j, o in ipairs(bodies) do if j ~= i then diffs[#diffs + 1] = sub(b.pos, o.pos) end end
    local c = cross(diffs[1], diffs[2])
    local n = math.sqrt(c[1] ^ 2 + c[2] ^ 2 + c[3] ^ 2)
    b.vel = { 0.2 * b.mass * c[1] / n, 0.2 * b.mass * c[2] / n, 0.2 * b.mass * c[3] / n }
  end
  local total, cm, mom = 0, { 0, 0, 0 }, { 0, 0, 0 }
  for _, b in ipairs(bodies) do total = total + b.mass end
  for _, b in ipairs(bodies) do
    for d = 1, 3 do
      cm[d] = cm[d] + b.mass * b.pos[d] / total
      mom[d] = mom[d] + b.mass * b.vel[d] / total
    end
  end
  for _, b in ipairs(bodies) do
    for d = 1, 3 do b.pos[d], b.vel[d] = b.pos[d] - cm[d], b.vel[d] - mom[d] end
  end
  local at = B.simulate(bodies, 0.5, duration)
  return B.view(scene, bodies, at, scene.time)
end

return function(scene)
  scene:section('The three body problem', { source = 1042 })
  C.reset(scene)
  local title = m.TexText('Three body problem'):scale(1.5):to_edge(m.UP)
  scene:add(three_bodies(scene, 60), title)
  scene:wait(12)

  -- ThreeBodySymbols
  scene:section('Eighteen numbers', { source = 1055 })
  scene:clear()
  local colors = { m.GREEN, m.RED, m.BLUE }
  local groups = m.VGroup()
  for _, kind in ipairs({ 'x', 'p' }) do
    local group = m.VGroup()
    for i = 1, 3 do
      local entries = {}
      for k, s in ipairs({ 'x', 'y', 'z' }) do
        local tex = kind == 'x' and (s .. '_' .. i) or ('p^' .. s .. '_' .. i)
        entries[k] = C.col(colors[k], tex)
      end
      group:add(C.get_vector_symbol(unpack(entries)))
    end
    group:arrange(m.RIGHT)
    groups:add(group)
  end
  groups:arrange(m.DOWN, m.LARGE_BUFF):to_edge(m.LEFT)
  local words = m.VGroup(m.TexText('Positions'):next_to(groups[1], m.UP), m.TexText('Momenta'):next_to(groups[2], m.UP))
  scene:play(m.LaggedStartMap(m.FadeInFromDown, groups[1], { run_time = 1 }),
    m.LaggedStartMap(m.FadeInFromDown, groups[2], { run_time = 1 }), m.FadeInFromDown(words[1]),
    m.FadeInFromDown(words[2]))
  for g = 1, 2 do
    local rects = m.VGroup()
    for i = 1, 3 do
      local row = m.VGroup()
      for _, mx in ipairs(groups[g].submobjects) do row:add(mx:get_entries()[i]) end
      rects:add(m.SurroundingRectangle(row, { color = m.WHITE, stroke_width = 2 }))
    end
    scene:play(m.ShowCreationThenDestruction(rects, { lag_ratio = 0.5 }))
  end
  scene:wait()
  local count = m.ValueTracker(0)
  local count_word = m.TexText('degrees \\\\ of freedom'):scale(1.5):next_to(groups, m.RIGHT, 1.5):align_to(groups, m.DOWN)
  local number = m.always_redraw(function()
    return m.Integer(math.floor(count:get_value() + 0.5)):scale(1.5):next_to(count_word, m.LEFT):align_to(count_word, m.DOWN)
  end)
  scene:add(count_word, number)
  scene:play(m.ChangeValue(count, 18, { run_time = 1.5, rate_func = m.linear }))
  scene:wait(4)

  -- The single point in an 18-dimensional space: the bodies again.
  scene:section('A point in 18 dimensions', { source = 1068 })
  scene:clear()
  scene:add(three_bodies(scene, 40))
  scene:wait(33)
end
