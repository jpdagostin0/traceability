-- RealExtension: a real function known on a limited domain can be extended
-- in endlessly many ways, even smooth ones: floppy spaghetti.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Extending a real function', { source = 1276 })
  scene:clear()
  local axes = m.Axes({ x_range = { -1, 10, 1 }, y_range = { -1, 5, 1 }, x_length = 13.2, y_length = 6,
    axis_config = { include_tip = false, stroke_width = 2 } })
  local function func(x)
    local decay = math.exp(-0.05 * (x + 1))
    local poly = -0.003 * x ^ 3 - 0.2 * (0.15 * x) ^ 2 + 0.2 * x
    return (decay + 0.5) * (math.cos(x) + 1.5) + poly
  end
  local x0, x1 = 2, 6
  local partial = axes:plot(func, { x_range = { x0, x1 }, color = m.BLUE, stroke_width = 5, samples = 80 })
  local f_label = m.Tex('f(x)'):next_to(axes:c2p(x1, func(x1)), m.UL)
  local dline = m.Line(axes:c2p(x0, 0), axes:c2p(x1, 0), { color = m.BLUE, stroke_width = 5 })
  local dwords = m.Text('Limited Domain', { font_size = 36 }):next_to(dline, m.UP, m.SMALL_BUFF)
  scene:add(axes)
  scene:play(m.Create(partial), m.Write(f_label))
  scene:play(m.Create(dline), m.FadeIn(dwords, { lag_ratio = 0.1 }))
  scene:wait()
  -- Extensions: the function itself outside, plus smooth nudges.
  local function extension(a, b)
    local left = axes:plot(function(x) return func(x) + a * (x - x0) ^ 2 * (1 + 0.3 * math.sin(3 * x)) end,
      { x_range = { -1, x0 }, color = m.RED, stroke_width = 5, samples = 60 })
    local right = axes:plot(function(x) return func(x) + b * (x - x1) ^ 2 * (1 + 0.3 * math.cos(2 * x)) end,
      { x_range = { x1, 10 }, color = m.RED, stroke_width = 5, samples = 80 })
    return m.VGroup(left, right)
  end
  local ext = extension(0, 0)
  scene:play(m.Create(ext), { run_time = 3 })
  for _, ab in ipairs({ { 0.4, -0.15 }, { -0.3, 0.2 }, { 0.15, -0.3 }, { -0.5, 0.1 }, { 0.3, 0.25 } }) do
    scene:play(m.Transform(ext, extension(ab[1], ab[2])))
  end
  scene:play(m.Transform(ext, extension(0, 0)))
  -- Smooth: a derivative everywhere.
  scene:section('Still infinitely many', { source = 1291 })
  local xt = m.ValueTracker(x0)
  local tan = m.always_redraw(function()
    local x = xt:get_value()
    local h = 1e-3
    local slope = (axes:c2p(x + h, func(x + h)) - axes:c2p(x - h, func(x - h)))
    local d = slope / math.sqrt(slope[1] ^ 2 + slope[2] ^ 2)
    local p = axes:c2p(x, func(x))
    return m.Line(p - d, p + d, { color = m.WHITE, stroke_width = 3 })
  end)
  scene:add(tan)
  scene:play(m.ChangeValue(xt, x1), { run_time = 4 })
  scene:remove(tan)
  local function tweaked(x)
    if x < x0 then return func(x) + 0.5 * (x - x0) ^ 2 end
    if x < x1 then return func(x) end
    return func(x) - 0.5 * (x - x1) ^ 2
  end
  local full = axes:plot(func, { x_range = { -1, 10 }, color = m.RED, stroke_width = 5, samples = 200 })
  local modified = axes:plot(function(x) return math.max(-1, math.min(5, tweaked(x))) end,
    { x_range = { -1, 10 }, color = m.RED, stroke_width = 5, samples = 200 })
  scene:play(m.FadeOut(ext), m.FadeIn(full))
  scene:section('Floppy spaghetti', { source = 1303 })
  scene:play(m.Transform(full, modified, { rate_func = function(t) return m.wiggle(t, 5) end }), { run_time = 3 })
end
