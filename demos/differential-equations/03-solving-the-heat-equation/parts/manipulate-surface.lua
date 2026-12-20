-- ManipulateSinExpSurface's set-up (_2019/diffyq/part3/temperature_graphs.py),
-- shared with ShowFreq1CosExpDecay and ShowHarmonicSurfaces: axes over a
-- rod of length L = 10 (time to 15), and the wave cos(omega (x + phi))
-- e^{-alpha omega^2 t} driven by phase, frequency and time trackers.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

local cos, exp = math.cos, math.exp

local MS = {}

MS.ALPHA = 0.2
MS.OMEGA_HEX = '#C55F73'

--- `s` coloured as tex_mobject_config: {x} green, {t} yellow, \omega maroon.
function MS.c(s)
  s = H.c(s)
  s = s:gsub('\\omega', '{\\textcolor{' .. MS.OMEGA_HEX .. '}{\\omega}}')
  return s
end

function MS.tex(s, opts) return m.Tex(MS.c(s), opts) end

--- setup_axes: axes with z numbers, "L" at the end of x and "T" up top,
--- shifted 5 left and 0.5 in. The time axis comes separately (`axes.y_axis`
--- is removed from the group; add it back to show it).
function MS.setup_axes()
  local cfg = TG.config({
    z_min = -1.25, z_max = 1.25, z_unit = 2.5, z_tick = 0.5,
    x_max = 10, x_unit = 1, x_tick = 1, y_max = 15,
  })
  local axes = TG.get_three_d_axes(cfg, { include_labels = false })
  local y_axis = axes.y_axis
  axes:remove(y_axis)
  local L = m.Tex('L'):move_to(axes:c2p(10, 0, 0) + m.vec(0, 0, -0.45))
  local T = m.Tex('T'):move_to(axes:c2p(0, 0, 1.25) + m.vec(0, 0, 0.45))
  local nums = m.VGroup()
  for _, z in ipairs({ -1, -0.5, 0.5, 1 }) do
    nums:add(m.Tex(string.format('%.1f', z), { font_size = 26 }):move_to(axes:c2p(0, 0, z) + m.vec(-0.5, 0, 0)))
  end
  axes:add(L, T, nums)
  axes.x_axis.label = L
  local whole = m.VGroup(axes, y_axis)
  whole:shift(m.LEFT * 5 + m.IN * 0.5)
  axes.y_axis = y_axis
  return axes, y_axis
end

--- initialize_parameter_trackers.
function MS.trackers(phi, omega)
  return { phi = m.ValueTracker(phi or -90 * m.DEGREES), omega = m.ValueTracker(omega or 1), t = m.ValueTracker(0) }
end

--- func: cos(omega (x + phi)) e^{-alpha omega^2 t} with the trackers' values.
function MS.func(tr)
  return function(x, t)
    local phi, omega = tr.phi:get_value(), tr.omega:get_value()
    return cos(omega * (x + phi)) * exp(-MS.ALPHA * omega * omega * t)
  end
end

--- get_graph: the time slice at the tracker's time.
function MS.graph(axes, tr, opts)
  opts = opts or {}
  return m.always_redraw(function()
    return TG.get_time_slice_graph(axes, MS.func(tr), tr.t:get_value(),
      { stroke_width = opts.stroke_width or 3, span = 1.5, samples = 120 })
  end)
end

--- get_cos_exp_surface: up to `max_t` (a tracker, y_max by default).
function MS.surface(axes, tr, max_t)
  return m.always_redraw(function()
    return TG.get_surface(axes, MS.func(tr), { v_max = max_t and max_t:get_value() or nil, fine = 2 })
  end)
end

--- get_ddx_computation_group: f -> df -> ddf with d/dx over the arrows,
--- placed right of `f`.
function MS.ddx_group(f, df, ddf)
  local function arrow()
    local a = m.Vector(m.RIGHT * 0.5, { color = m.WHITE })
    local label = MS.tex('{\\partial \\over \\partial {x}}', { display = true }):scale(0.5)
    label:next_to(a, m.UP, m.SMALL_BUFF)
    return m.VGroup(a, label)
  end
  local group = m.VGroup(arrow(), df, arrow(), ddf)
  group:arrange(m.RIGHT)
  group:next_to(f, m.RIGHT)
  return group
end

return MS
