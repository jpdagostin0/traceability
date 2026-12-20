-- ClarifyInputAndOutput (_2019/diffyq/part4/complex_functions.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Input t from 0 to 1 in an input space; output a point of the complex
-- plane, tracing a drawing (a pi); a real-valued function is a drawing
-- squashed onto the real line.
local m = require 'manim'
local IO = require 'parts.io'
local S = require 'parts.shapes'

return function(scene)
  scene:section('Input space and output space', { source = 629 })
  scene:clear()
  local plane = IO.complex_plane()
  plane.sublabel = m.TexText('(Output space)'):add_background_rectangle()
  plane.sublabel:next_to(plane.label, m.DOWN)
  scene:add(plane, plane.label)
  local rect, line, words = IO.input_space()
  scene:add(rect, line)
  local input = m.ValueTracker(0)
  local in_dot = m.always_redraw(function() return m.Dot(line:n2p(input:get_value()), { color = m.PINK }) end)
  local in_dec = m.always_redraw(function()
    return m.DecimalNumber(input:get_value()):scale(0.7):next_to(line:n2p(input:get_value()), m.UP, 0.25)
  end)
  local flat = IO.pi_path()
  local squash = m.ValueTracker(0)
  local f0 = IO.path_function(flat)
  local function f(t)
    local p = f0(t)
    return m.vec(p[1], p[2] + (plane:n2p(0)[2] - p[2]) * squash:get_value(), 0)
  end
  local out_dot = m.always_redraw(function() return m.Dot(f(input:get_value()), { color = m.PINK }) end)
  local out_dec = m.always_redraw(function()
    local p = f(input:get_value())
    local x, y = p[1] / 2, p[2] / 2
    local s = string.format('%.2f %s %.2fi', x, y < 0 and '-' or '+', math.abs(y))
    return m.Tex(s, { font_size = 26 }):add_background_rectangle():next_to(p, m.UR, m.SMALL_BUFF)
  end)

  -- describe_input
  scene:play(m.FadeIn(words, { shift = m.UP }))
  scene:play(m.FadeIn(in_dot, { scale = 3 }), m.FadeIn(in_dec))
  scene:play(m.ChangeValue(input, 1), { run_time = 2 })
  scene:play(m.ChangeValue(input, 0), { run_time = 2 })
  scene:wait()

  -- describe_output
  scene:section('The output wanders the plane', { source = 637 })
  local real_line = m.Line(plane:n2p(-4), plane:n2p(4), { color = m.RED, stroke_width = 4 })
  local real_words = m.TexText('Real number line'):next_to(m.ORIGIN, m.UP):to_edge(m.RIGHT)
  scene:play(m.Create(real_line), m.FadeIn(real_words, { shift = m.DOWN }))
  scene:play(m.FadeOut(real_line), m.FadeOut(real_words))
  scene:play(m.FadeIn(plane.sublabel, { shift = m.UP }))
  scene:play(m.FadeIn(out_dec), m.FadeIn(out_dot))
  local slow = function(t) return m.smooth(t) * 0.5 + t * 0.5 end
  local trace = m.always_redraw(function()
    return IO.partial_curve(f, input:get_value(), { color = m.YELLOW, stroke_width = 2 })
  end)
  scene:add(trace)
  scene:play(m.ChangeValue(input, 1, { rate_func = slow }), { run_time = 10 })
  scene:wait()

  -- Flatten to 1d
  scene:section('A real-valued function', { source = 660 })
  local rf_word = m.TexText('Real-valued function')
  rf_word:next_to(m.ORIGIN, m.DOWN, m.MED_LARGE_BUFF)
  scene:remove(trace)
  local full = m.always_redraw(function() return IO.partial_curve(f, 1, { color = m.YELLOW, stroke_width = 2 }) end)
  scene:add(full)
  scene:play(m.FadeIn(rf_word), m.ChangeValue(squash, 1))
  input:set_value(0)
  scene:play(m.ChangeValue(input, 1, { rate_func = slow }), { run_time = 8 })
end
