-- Scene parameters: a sine wave whose amplitude and frequency follow the
-- page's sliders, with a checkbox for its envelope. `scene:param` declares
-- a parameter and returns a tracker that `always_redraw` builders read.
local m = require 'manim'

local scene = m.Scene({
  title = 'Parameters',
  description = 'A sine wave whose amplitude and frequency follow the sliders, with an optional envelope.',
})

local amplitude = scene:param('amplitude', { label = 'Amplitude', min = 0.2, max = 3, step = 0.1, default = 1.5 })
local frequency = scene:param('frequency', { label = 'Frequency', min = 0.5, max = 4, step = 0.25, default = 1 })
local envelope = scene:param('envelope', { label = 'Envelope', default = true })

local axes = m.Axes({ x_range = { 0, 2 * math.pi, 1 }, y_range = { -3, 3, 1 }, x_length = 11, y_length = 6 })
local wave = m.always_redraw(function()
  local a, k = amplitude:get_value(), frequency:get_value()
  return axes:plot(function(x) return a * math.sin(k * x) end, { color = m.YELLOW })
end)
local bounds = m.always_redraw(function()
  if not envelope:get_value() then return m.VGroup() end
  local a = amplitude:get_value()
  return m.VGroup(
    m.DashedLine(axes:c2p(0, a), axes:c2p(2 * math.pi, a), { color = m.GREY }),
    m.DashedLine(axes:c2p(0, -a), axes:c2p(2 * math.pi, -a), { color = m.GREY })
  )
end)

scene:play(m.Create(axes))
scene:add(bounds, wave)
scene:wait(5)
scene:install()
