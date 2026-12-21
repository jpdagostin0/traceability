-- BreakDownStepFunction (_2019/diffyq/part4/temperature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The step evolving on its rod beside its first four cosine components,
-- each decaying at its own rate: higher frequencies die faster.
local m = require 'manim'
local R = require 'parts.rods'

-- alpha 0.1 acts on screen units (x unit_size 8): 0.1 / 64 per unit of x.
-- The mini graphs step with scale_factor * alpha on their own (narrower)
-- axes, so they decay 1 / scale_factor times faster.
local ALPHA = 0.1 / 64
local MINI_SCALE = 1

return function(scene)
  scene:section('Each wave decays on its own', { source = 568 })
  scene:clear()
  -- setup_axes: the main axes on the left, four small copies on the right.
  local axes = R.axes({ y_min = -1.25, y_max = 1.25, y_step = 0.25, x_length = 6.5, y_length = 5.5 })
  axes:to_edge(m.LEFT)
  local mini = {}
  local mini_group = m.VGroup()
  for j = 1, 4 do
    local n = 2 * j - 1
    -- manim: copies of the main axes (6.5 x 5.5) scaled to fit four in a
    -- column, so ~1.5 wide; 3.2 ran under the clock's Time label.
    local a = R.axes({ y_min = -1.25, y_max = 1.25, y_step = 0.25, x_length = 1.5, y_length = 1.3 })
    a:set_stroke(nil, 1)
    local t1 = m.Tex(n == 1 and '1' or ('1/' .. n), { font_size = 22 }):next_to(a:c2p(0, 1), m.LEFT, 0.12)
    local t2 = m.Tex(n == 1 and '-1' or ('-1/' .. n), { font_size = 22 }):next_to(a:c2p(0, -1), m.LEFT, 0.12)
    mini[j] = a
    mini_group:add(m.VGroup(a, t1, t2))
  end
  mini_group:arrange(m.DOWN, 0.45)
  mini_group:set_height(m.FRAME_HEIGHT - 1.5)
  mini_group:to_corner(m.UR)
  MINI_SCALE = mini[1].x_axis:get_width() / axes.x_axis:get_width()
  local dots = m.Tex('\\vdots'):next_to(mini_group, m.DOWN)
  dots:shift_onto_screen()
  scene:add(axes, mini_group, dots)

  local time = m.ValueTracker(0)
  local function temp(x) return R.temperature(x, time:get_value(), ALPHA) end
  scene:add(m.always_redraw(function() return R.temp_graph(axes, temp, { discontinuous = true }) end))
  for j = 1, 4 do
    local n = 2 * j - 1
    scene:add(m.always_redraw(function()
      local decay = math.exp(-ALPHA / MINI_SCALE * (math.pi * n) ^ 2 * time:get_value())
      -- Each mini graph shows its wave scaled up by n (the axes' labels).
      return mini[j]:plot(function(x) return R.nth(n, x) * n * decay end, { samples = 80 }):set_stroke(m.WHITE, 2)
    end))
  end
  -- setup_clock, add_rod
  local clock, time_label = R.clock(time)
  clock:move_to(m.RIGHT * 3):to_edge(m.UP)
  scene:add(clock, time_label)
  scene:add(m.always_redraw(function() return R.rod(axes, 0, 1, temp, 20) end))
  -- wait_time 30 in the video (cut where the formula takes over): run the
  -- clock up to the next section.
  scene:play(m.ClockPassesTime(clock, { run_time = 9.5, hours_passed = 9.5 }),
    m.ChangeValue(time, 9.5, { rate_func = m.linear }), { run_time = 9.5 })
end
