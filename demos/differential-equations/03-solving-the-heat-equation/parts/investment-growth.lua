-- InvestmentGrowth (_2019/diffyq/part3/staging.py) and its CarbonDecayCurve
-- variant: dM/dt = k M solved by M(t) = M_0 e^{kt}, the graph drawn as time
-- passes. Each part also shows its companion scene beside the graph, as the
-- video does: GrowingPileOfMoney (a pile of dollar signs growing
-- exponentially) and CarbonDecayingInMammoth (carbon-14 atoms in a mammoth,
-- a titled card here, vanishing at random).
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

local exp, log, floor, max, min = math.exp, math.log, math.floor, math.max, math.min

local IG = {}

IG.CONFIG = {
  output_tex = 'M', output_color = m.GREEN, initial_value = 1, initial_value_tex = 'M_0',
  k = 0.05, k_tex = '0.05', total_time = 43, time_rate = 3,
}

-- A fixed pseudo-random sequence (manim draws with np.random).
function IG.random(seed)
  local s = seed or 12345
  return function()
    s = (1103515245 * s + 12345) % 2147483648
    return s / 2147483648
  end
end

--- Plays the class on `scene` with `config` over IG.CONFIG; `companion`
--- (built with the part's start time) is added beside the graph.
function IG.run(scene, config, companion, final_wait)
  local c = {}
  for k, v in pairs(IG.CONFIG) do c[k] = v end
  for k, v in pairs(config or {}) do c[k] = v end
  local T0 = scene:duration()
  local hex = H.hex(c.output_color)
  local out = '{\\textcolor{' .. hex .. '}{' .. c.output_tex .. '}}'
  local init = '{\\textcolor{' .. H.hex(m.BLUE) .. '}{' .. c.initial_value_tex .. '}}'

  local axes = m.Axes({ x_range = { 0, c.total_time, 5 }, y_range = { 0, 6, 1 }, x_length = 0.3 * c.total_time,
    y_length = 6 })
  axes:to_corner(m.DL, m.LARGE_BUFF)
  local time_label = m.TexText('Time')
  time_label:next_to(axes.x_axis:get_right(), m.UP, m.MED_LARGE_BUFF)
  time_label:shift_onto_screen()
  local money_label = m.Tex(out)
  money_label:next_to(axes.y_axis:get_top(), m.UP)
  axes:add(time_label, money_label)

  local function now() return m.frame_time(T0) end
  local graph = m.always_redraw(function()
    local tmax = min(c.total_time, (now() - T0) * c.time_rate)
    if tmax <= 0.01 then return m.VGroup() end
    local pts = {}
    for i = 0, 80 do
      local x = tmax * i / 80
      pts[#pts + 1] = axes:c2p(x, c.initial_value * exp(c.k * x))
    end
    return m.VMobject(pts, { color = c.output_color, stroke_width = 4 })
  end)

  local ode = m.Tex('{d \\over dt}', out .. '(t)', '=', c.k_tex, '\\cdot ' .. out .. '(t)', { display = true })
  ode:to_edge(m.UP)
  local exp_tex = m.Tex(out .. '(t) =', init, 'e^{' .. c.k_tex .. 't}')
  exp_tex:next_to(ode, m.DOWN, m.LARGE_BUFF)
  local exp_short = m.Tex(out .. '(t) =', 'e^{' .. c.k_tex .. 't}')
  exp_short:move_to(exp_tex, m.LEFT)
  local M0_label = m.Tex(init)
  M0_label:next_to(axes:c2p(0, c.initial_value), m.LEFT)

  scene:add(axes, graph)
  if companion then scene:add(companion(T0, now)) end
  scene:play(m.FadeInFromDown(ode))
  scene:wait(6)
  scene:play(m.FadeIn(exp_short, { shift = m.UP }))
  scene:wait(2)
  scene:play(m.ReplacementTransform(exp_short, exp_tex))
  scene:play(m.TransformFromCopy(exp_tex[2], M0_label))
  scene:wait(final_wait or 5)
end

return IG
