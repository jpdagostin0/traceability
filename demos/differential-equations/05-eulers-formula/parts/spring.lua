-- A mass on a spring driven over the timeline (SrpingMassSystem's updater in
-- shm.py): the offset x and velocity v are trackers, `run` integrates
-- m x'' + mu x' + k x = F for some seconds, and the drawn system, its
-- velocity and force vectors and number-line marker follow the trackers.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/shm.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

--- `opts`: SpringMassSystem options plus `x0`, `v0`, `k` (3), `mu` (0.1).
function S.new(opts)
  local st = { x = m.ValueTracker(opts.x0 or 0), v = m.ValueTracker(opts.v0 or 0),
    k = opts.k or 3, mu = opts.mu or 0.1, opts = opts, elapsed = 0 }
  st.direction = m.vec(1, 0, 0)
  if opts.direction then st.direction = opts.direction end
  return st
end

--- The spring and mass, redrawn at the tracked offset.
function S.mobject(st)
  return m.always_redraw(function()
    local o = {}
    for k, v in pairs(st.opts) do o[k] = v end
    o.x0 = st.x:get_value()
    return m.SpringMassSystem(o)
  end)
end

--- The mass's centre at offset `x`.
function S.mass_point(st, x)
  local eq = m.vec(0, 0, 0)
  if st.opts.equilibrium_position then eq = st.opts.equilibrium_position end
  return eq + st.direction * x
end

--- Lets the spring move for `seconds` under its ODE (with `st.force(t)`
--- if set, t counted from the first run), playing `anims` alongside.
function S.run(scene, st, seconds, anims)
  local t0 = st.elapsed
  local force = st.force and function(t) return st.force(t0 + t) end or nil
  local f = m.spring_motion({ x0 = st.x.value, v0 = st.v.value, k = st.k, mu = st.mu, force = force })
  local list = {
    m.UpdateFromAlphaFunc(st.x, function(tr, a) tr:set_value((f(a * seconds))) end,
      { run_time = seconds, rate_func = m.linear }),
    m.UpdateFromAlphaFunc(st.v, function(tr, a) tr:set_value(select(2, f(a * seconds))) end,
      { run_time = seconds, rate_func = m.linear }),
  }
  for _, a in ipairs(anims or {}) do list[#list + 1] = a end
  scene:play(unpack(list))
  st.elapsed = t0 + seconds
end

--- `run` for several springs at once.
function S.run_many(scene, list_of_st, seconds, anims)
  local list = {}
  for _, st in ipairs(list_of_st) do
    local f = m.spring_motion({ x0 = st.x.value, v0 = st.v.value, k = st.k, mu = st.mu })
    list[#list + 1] = m.UpdateFromAlphaFunc(st.x, function(tr, a) tr:set_value((f(a * seconds))) end,
      { run_time = seconds, rate_func = m.linear })
    list[#list + 1] = m.UpdateFromAlphaFunc(st.v, function(tr, a) tr:set_value(select(2, f(a * seconds))) end,
      { run_time = seconds, rate_func = m.linear })
  end
  for _, a in ipairs(anims or {}) do list[#list + 1] = a end
  scene:play(unpack(list))
end

--- Moves the paused mass to `x` (velocity 0), with `anims`.
function S.set_x(scene, st, x, anims, opts)
  local list = { m.ChangeValue(st.x, x, opts), m.ChangeValue(st.v, 0, opts) }
  for _, a in ipairs(anims or {}) do list[#list + 1] = a end
  scene:play(unpack(list))
end

--- A vector from the mass (`v_offset` below its centre) of `scale` times
--- the velocity (or, with `force`, the spring and damping force).
function S.vector(st, opts)
  opts = opts or {}
  return m.always_redraw(function()
    local x, v = st.x:get_value(), st.v:get_value()
    local value = opts.force and (-st.k * x - st.mu * v) or v
    local start = S.mass_point(st, x) + m.UP * (opts.v_offset or -0.25)
    if opts.after then start = start + st.direction * ((opts.after_scale or 0.25) * v) end
    local finish = start + st.direction * ((opts.scale or 0.5) * value)
    return m.Arrow(start, finish, { buff = 0, color = opts.color or m.GREEN, stroke_width = 5, tip_length = 0.2,
      max_tip_length_to_length_ratio = 0.4 })
  end)
end

return S
