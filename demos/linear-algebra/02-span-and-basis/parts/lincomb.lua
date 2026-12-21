-- ShowVaryingLinearCombinations as a helper: its CONFIG and methods, for
-- the class and its subclasses (LinearCombinationsDrawLines,
-- LinearCombinationsWithSumCopies, LinearDependentVectors,
-- WhenVectorsLineUp, AnimationUnderSpanDefinition).
--
-- manim scales v and w with ApplyMethod and keeps w on v's tip, the labels
-- beside the vectors, the scalar readouts (RangingValues) and the sum with
-- UpdateFromFunc. Here one UpdateFromAlphaFunc over all of them computes
-- every frame from the two scalars, since an updater only sees the
-- pre-play state of other animated mobjects.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local L = {}

L.CONFIG = {
  vector1 = { 1, 2 },
  vector2 = { 3, -1 },
  vector1_color = m.MAROON_C,
  vector2_color = m.BLUE,
  vector1_label = 'v',
  vector2_label = 'w',
  sum_color = m.PINK,
  scalar_pairs = {
    { 1.5, 0.6 }, { 0.7, 1.3 }, { -1, -1.5 }, { 1, -1.13 }, { 1.25, 0.5 }, { -0.8, 1.3 },
  },
  leave_sum_vector_copies = false,
  start_with_non_sum_scaling = true,
  finish_with_standard_basis_comparison = true,
  finish_by_drawing_lines = false,
  -- LinearDependentVectors: the sum vector goes once the scaling starts.
  hide_sum = false,
  -- Port options: vectors and labels shown at once, and the seconds of
  -- each scaling and of the wait after it, where the video runs faster.
  instant_setup = false,
  pair_run_time = 2,
  pair_wait = 1,
}

local function config(overrides)
  local c = {}
  for k, v in pairs(L.CONFIG) do c[k] = v end
  for k, v in pairs(overrides or {}) do c[k] = v end
  local pairs_copy = {}
  for i, p in ipairs(c.scalar_pairs) do pairs_copy[i] = p end
  c.scalar_pairs = pairs_copy
  return c
end

--- The rate functions of v's and w's scaling: v moves first, w after.
local rate_a = m.squish_rate_func(m.smooth, 0, 0.7)
local rate_b = m.squish_rate_func(m.smooth, 0.3, 1)

--- The state's vectors, labels and readouts for scalars `a`, `b`, with w
--- starting `offset` (0 to 1) of the way from the origin to v's tip.
local function shapes(st, a, b, offset)
  local p1 = st.V1 * a
  local start2 = p1 * offset
  local p2 = start2 + st.V2 * b
  local out = {
    v1 = m.Vector(p1, { color = st.cfg.vector1_color }),
    v2 = m.Arrow(start2, p2, { buff = 0, color = st.cfg.vector2_color }),
    l1 = st.base_l1:copy():shift(p1 / 2 - st.V1 / 2),
    l2 = st.base_l2:copy():shift((start2 + p2) / 2 - st.V2 / 2),
    sum = m.Vector(p2, { color = st.cfg.sum_color }),
  }
  out.n1 = m.DecimalNumber(a):scale(0.75):next_to(out.l1, m.LEFT, 0.1)
  out.n2 = m.DecimalNumber(b):scale(0.75):next_to(out.l2, m.LEFT, 0.1)
  return out
end

--- One play moving the scalars to `a1`, `b1` (and w's offset to `off1`)
--- over `run_time`; `extra(group_copy, shapes, alpha)` updates more members.
local function move(st, a1, b1, opts)
  opts = opts or {}
  local a0, b0, off0 = st.a, st.b, st.offset
  local off1 = opts.offset or off0
  local members = { st.v1, st.v2, st.l1, st.l2 }
  if st.show_numbers then
    members[#members + 1] = st.n1
    members[#members + 1] = st.n2
  end
  if st.sum_shown then members[#members + 1] = st.sum end
  local n_base = #members
  for _, mob in ipairs(opts.more or {}) do members[#members + 1] = mob end
  local group = m.VGroup(unpack(members))
  local numbers, sum = st.show_numbers, st.sum_shown
  local anim = m.UpdateFromAlphaFunc(group, function(c, t)
    local ta, tb = opts.rate_a or rate_a, opts.rate_b or rate_b
    local s = shapes(st, a0 + (a1 - a0) * ta(t), b0 + (b1 - b0) * tb(t), off0 + (off1 - off0) * m.smooth(t))
    local subs = c.submobjects
    subs[1]:become(s.v1)
    subs[2]:become(s.v2)
    subs[3]:become(s.l1)
    subs[4]:become(s.l2)
    local k = 5
    if numbers then
      subs[5]:become(s.n1)
      subs[6]:become(s.n2)
      k = 7
    end
    if sum then subs[k]:become(s.sum) end
    if opts.extra then opts.extra(subs, s, t, n_base) end
  end, { run_time = opts.run_time or 1, rate_func = m.linear })
  st.a, st.b, st.offset = a1, b1, off1
  return anim
end

--- `scene:play` of `move` plus `opts.added` animations.
local function play_move(st, a1, b1, opts)
  opts = opts or {}
  local anims = { move(st, a1, b1, opts) }
  for _, a in ipairs(opts.added or {}) do anims[#anims + 1] = a end
  st.scene:play(unpack(anims))
end

--- The readouts join the scene when the first scaling shows them (manim's
--- RangingValues are animations that add their numbers).
local function show_numbers(st)
  if st.show_numbers then return end
  local s = shapes(st, st.a, st.b, st.offset)
  st.n1, st.n2 = s.n1, s.n2
  st.scene:add(st.n1, st.n2)
  st.show_numbers = true
end

function L.initial_scaling(st)
  local pair = table.remove(st.cfg.scalar_pairs, 1)
  local ghosts = {}
  for _, v in ipairs({ st.v1, st.v2 }) do
    local c = v:copy()
    ghosts[#ghosts + 1] = c:animate():fade(0.7)
  end
  show_numbers(st)
  play_move(st, pair[1], pair[2], { run_time = 2, added = ghosts })
  st.scene:wait()
end

function L.show_sum(st)
  show_numbers(st)
  play_move(st, st.a, st.b, { offset = 1, rate_a = m.linear, rate_b = m.linear })
  local s = shapes(st, st.a, st.b, 1)
  st.sum = st.scene:add_vector(s.sum:get_end(), { color = st.cfg.sum_color })
  st.sum_shown = true
  st.scene:wait()
end

function L.scale_with_sum(st)
  if st.cfg.hide_sum then
    st.scene:remove(st.sum)
    st.sum_shown = false
  end
  while #st.cfg.scalar_pairs > 0 do
    local pair = table.remove(st.cfg.scalar_pairs, 1)
    play_move(st, pair[1], pair[2], { run_time = st.cfg.pair_run_time or 2 })
    if st.cfg.leave_sum_vector_copies then st.scene:add(st.sum:copy()) end
    st.scene:wait(st.cfg.pair_wait or 1)
  end
end

--- A section at the video time `cfg.sources[key]`, when given.
local function beat(st, key, name)
  local sources = st.cfg.sources
  if sources and sources[key] then st.scene:section(name, { source = sources[key] }) end
end

function L.standard_basis_comparison(st)
  local scene = st.scene
  -- Everything but the sum. The updaters' groups hold it too (a play adds
  -- an updater's group to the scene), so those go in by member.
  local everything = {}
  local function collect(mob)
    if mob == st.sum then return end
    for _, member in ipairs(mob:get_family()) do
      if member == st.sum then
        for _, sub in ipairs(mob.submobjects) do collect(sub) end
        return
      end
    end
    everything[#everything + 1] = mob
  end
  for _, mob in ipairs(scene.mobjects) do collect(mob) end
  -- The entries are the scalar readouts (DecimalNumbers, two decimals).
  local array = m.Matrix({ { string.format('%.2f', st.a) }, { string.format('%.2f', st.b) } })
  local entries = array:get_mob_matrix()
  entries[1][1]:set_color(st.cfg.vector1_color)
  entries[2][1]:set_color(st.cfg.vector2_color)
  array:scale(0.8)
  array:to_edge(m.UP)
  array:shift(m.RIGHT)
  local brackets = array:get_brackets()
  scene:play(m.Transform(st.n1, entries[1][1]), m.Transform(st.n2, entries[2][1]), m.Write(brackets))
  scene:wait()
  scene:remove(brackets, st.n1, st.n2)
  scene:add(array)
  scene:play(m.FadeOut(m.VGroup(unpack(everything))))

  scene:add_axes({ animate = true })
  local ij_array, x_line, y_line = scene:vector_to_coords(st.sum, { integer_labels = false })
  scene:add(ij_array, x_line, y_line)
  local ij = ij_array:get_mob_matrix()
  scene:play(m.ApplyMethod(ij[1][1], function(c) c:set_color(m.X_COLOR) end),
    m.ApplyMethod(ij[2][1], function(c) c:set_color(m.Y_COLOR) end))
  local neq = m.Tex('\\neq')
  neq:next_to(array)
  scene:play(ij_array:animate():next_to(neq), m.Write(neq))
  scene:wait()
end

function L.draw_lines(st)
  local scale_factor = 2
  for _, which in ipairs({ 'a', 'b' }) do
    for _, num in ipairs({ scale_factor, -1, -1 / scale_factor }) do
      local s = shapes(st, st.a, st.b, st.offset)
      local tip = s.sum:get_end()
      local line = m.Line(tip, tip)
      local a1, b1 = st.a, st.b
      if which == 'a' then a1 = a1 * num else b1 = b1 * num end
      play_move(st, a1, b1, {
        rate_a = m.smooth, rate_b = m.smooth, more = { line },
        extra = function(subs, shape, _, n_base)
          subs[n_base + 1]:become(m.Line(tip, shape.sum:get_end()))
        end,
      })
      st.scene:add(line, st.v2)
    end
    st.scene:wait()
  end
end

--- ShowVaryingLinearCombinations.construct with `overrides` of its CONFIG.
--- Returns the state (vectors `v1`, `v2`, `sum`, scalars `a`, `b`).
function L.construct(scene, overrides)
  local cfg = config(overrides)
  scene:lock_in_faded_grid()
  local st = { scene = scene, cfg = cfg, a = 1, b = 1, offset = 0 }
  st.V1, st.V2 = m.vec(cfg.vector1[1], cfg.vector1[2], 0), m.vec(cfg.vector2[1], cfg.vector2[2], 0)
  -- `instant_setup` (port option): the vectors and labels are there at
  -- once, where the video cuts in after they appeared.
  local animate = not cfg.instant_setup
  st.v1 = scene:add_vector(st.V1, { color = cfg.vector1_color, animate = animate })
  st.v2 = scene:add_vector(st.V2, { color = cfg.vector2_color, animate = animate })
  st.l1 = scene:label_vector(st.v1, cfg.vector1_label, { color = cfg.vector1_color, animate = animate })
  st.l2 = scene:label_vector(st.v2, cfg.vector2_label, { color = cfg.vector2_color, animate = animate })
  st.base_l1, st.base_l2 = st.l1:copy(), st.l2:copy()

  if cfg.start_with_non_sum_scaling then L.initial_scaling(st) end
  beat(st, 'sum', 'Scale, then add')
  L.show_sum(st)
  beat(st, 'scale', 'Every choice of scalars')
  L.scale_with_sum(st)
  if cfg.finish_with_standard_basis_comparison then
    beat(st, 'compare', 'Compared with i-hat and j-hat')
    L.standard_basis_comparison(st)
  end
  if cfg.finish_by_drawing_lines then
    beat(st, 'lines', 'Fix one scalar: a line')
    L.draw_lines(st)
  end
  return st
end

return L
