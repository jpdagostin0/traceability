-- DoublingPopulation's machinery (chapter5.py) as functions on a state
-- table: an 8 x 8 grid of pi creatures (stand-ins), a day counter, and a
-- day passing (every creature on screen has a child that grows up), so the
-- population scenes can share it.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local P = {}

P.time_color = m.YELLOW

--- The state: `creatures` (64, hidden), `homes` (their resting states),
--- `n_on` (how many are on screen) and, with `t_expression` set,
--- `time_mob`, the day number shown after `t =`.
function P.new(opts)
  opts = opts or {}
  local width, height = 8, 8
  local columns = m.VGroup()
  for _ = 1, width do
    local column = m.VGroup()
    for _ = 1, height do column:add(m.PiCreature({ height = 1 })) end
    column:arrange(m.UP, m.MED_LARGE_BUFF)
    columns:add(column)
  end
  columns:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  local creatures = m.VGroup()
  for _, column in ipairs(columns.submobjects) do
    for _, c in ipairs(column.submobjects) do creatures:add(c) end
  end
  creatures:set_height(opts.grid_height or 6)
  creatures:to_corner(m.DR)
  -- color_gradient shuffled, as the original does (a fixed shuffle).
  local colors = m.color_gradient({ m.BLUE, m.GREEN, m.GREY_BROWN }, creatures:len())
  local seed = 7
  for i = #colors, 2, -1 do
    seed = (seed * 1103515245 + 12345) % 2147483648
    local j = seed % i + 1
    colors[i], colors[j] = colors[j], colors[i]
  end
  local homes = {}
  for i, c in ipairs(creatures.submobjects) do
    c.body:set_color(colors[i])
    homes[i] = c:copy()
  end
  return { creatures = creatures, homes = homes, n_on = 0, num_days = 6 }
end

function P.on_screen(p)
  local g = m.VGroup()
  for i = 1, p.n_on do g:add(p.creatures[i]) end
  return g
end

function P.curr_day(p)
  return math.floor(math.log(p.n_on) / math.log(2) + 0.5)
end

local function home(p, i)
  p.creatures[i]:become(p.homes[i])
  return p.creatures[i]
end

--- reset: the creatures and the day fade out; one creature and day 0 fade in.
function P.reset(scene, p)
  local faders = { m.FadeOut(p.time_mob) }
  for i = 1, p.n_on do faders[#faders + 1] = m.FadeOut(p.creatures[i]) end
  scene:play(unpack(faders))
  local new_time = m.Tex('0')
  new_time:next_to(p.t_expression[2], m.RIGHT)
  local first = home(p, 1)
  scene:play(m.FadeIn(first), m.FadeIn(new_time))
  p.time_mob = new_time
  p.n_on = 1
end

--- let_one_day_pass: each creature on screen has a child, which grows up.
function P.let_one_day_pass(scene, p, run_time)
  run_time = run_time or 2
  local low = p.n_on
  local high = math.min(2 * low, p.creatures:len())
  local n_new = high - low
  local to_children, growing = {}, {}
  for k = 1, n_new do
    local old_pi = p.creatures[k]
    local pi = home(p, low + k)
    pi:save_state()
    local child = pi:copy()
    child:scale(0.25, { about_point = child:get_bottom() })
    local eyes = m.VGroup(child[2], child[3])
    eyes:scale(1.5, { about_point = child[2]:get_bottom() })
    pi:move_to(old_pi)
    pi:set_opacity(0)
    local prop = (k - 1) / n_new
    local alpha = math.max(0, math.min(n_new / 8, 0.5))
    local rate_func = m.squish_rate_func(m.smooth, alpha * prop, alpha * prop + (1 - alpha))
    to_children[#to_children + 1] = m.Transform(pi, child, { rate_func = rate_func })
    growing[#growing + 1] = m.Restore(pi, { rate_func = rate_func })
  end
  local day = math.floor(math.log(high) / math.log(2) + 0.5)
  local new_time = m.Tex(tostring(day))
  new_time:move_to(p.time_mob, m.LEFT)
  growing[#growing + 1] = m.Transform(p.time_mob, new_time)
  to_children[#to_children + 1] = { run_time = run_time / 2 }
  growing[#growing + 1] = { run_time = run_time / 2 }
  scene:play(unpack(to_children))
  scene:play(unpack(growing))
  p.n_on = high
end

--- A brace left of the creatures on screen labelled 2^d = n.
function P.population_size_descriptor(p)
  local group = P.on_screen(p)
  local brace = m.Brace(group, m.LEFT)
  local n = p.n_on
  local label = brace:get_tex(string.format('2^{%d}', P.curr_day(p)), string.format('=%d', n))
  return m.VGroup(brace, label)
end

return P
