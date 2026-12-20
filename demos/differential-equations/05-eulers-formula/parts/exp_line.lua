-- The 2019 "e^t as dynamics" setup (IntroductionOfExp and
-- IntroducePhysicalModel of _2019/diffyq/part5/staging.py): a point on a
-- number line (or the complex plane) at e^{ct}, its position vector from 0
-- and its velocity vector c times as long, with live labels. The 2025 video
-- shows this dynamic reading at the same points of its script.
--
-- Adapted from 3Blue1Brown's videos (github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local L = {}
local floor, ceil, log10, max, min, abs = math.floor, math.ceil, math.log10, math.max, math.min, math.abs

--- State for one scene: `cfg.const` ({ a, b } for a + bi), `const_str`,
--- `unit_size` (1.5), `zero` (the point of 0), `x_min` (0).
function L.new(cfg)
  local s = {
    a = cfg.const[1], b = cfg.const[2], const_str = cfg.const_str or '',
    unit = cfg.unit_size or 1.5, x_min = cfg.x_min or 0,
    t = m.ValueTracker(0), zoom = m.ValueTracker(1),
    plane_shown = m.ValueTracker(0),
  }
  s.ticks_shown = m.ValueTracker(1)
  local zero = cfg.zero or m.vec(-m.FRAME_X_RADIUS + 0.5, -2, 0)
  -- The point of 0, as trackers so it can move over the timeline.
  s.zx, s.zy = m.ValueTracker(zero[1]), m.ValueTracker(zero[2])
  function s.origin() return m.vec(s.zx:get_value(), s.zy:get_value(), 0) end
  function s.cn2p(x, y)
    local u = s.unit * s.zoom:get_value()
    return s.origin() + m.vec(u * x, u * (y or 0), 0)
  end
  function s.output() return C.cexp(s.a, s.b, s.t:get_value()) end
  function s.velocity()
    local x, y = s.output()
    return C.cmul(s.a, s.b, x, y)
  end
  return s
end

local function fmt(x)
  if abs(x - floor(x + 0.5)) < 1e-6 then return string.format('%d', floor(x + 0.5)) end
  return string.format('%.1f', x)
end

--- The number line, redrawn for the current zoom: ticks every power of ten
--- that keeps them about a centimetre apart, labelled.
function L.number_line(s)
  return m.always_redraw(function()
    local u = s.unit * s.zoom:get_value()
    local k = s.ticks_shown:get_value()
    local left = m.FRAME_X_RADIUS + 1
    local o = s.origin()
    local x0 = max(s.x_min, (-left - o[1]) / u)
    local x1 = (left - o[1]) / u
    local g = m.VGroup(m.Line(s.cn2p(x0), s.cn2p(x1), { color = m.GREY_B, stroke_width = 2 }))
    local step = 10 ^ ceil(log10(0.6 / u))
    local labelled = step < 1 and 1 or step
    for i = ceil(x0 / step), floor(x1 / step) do
      local x = i * step
      local big = abs(x / labelled - floor(x / labelled + 0.5)) < 1e-6
      local h = big and 0.1 or 0.05
      local p = s.cn2p(x)
      g:add(m.Line(p + m.DOWN * h, p + m.UP * h, { color = m.GREY_B, stroke_width = 2, stroke_opacity = k }))
      if big then
        local label = m.Tex(fmt(x), { font_size = 24 }):next_to(p, m.DOWN, m.MED_SMALL_BUFF)
        label:set_opacity(k)
        g:add(label)
      end
    end
    return g
  end)
end

--- Position (blue) and velocity (green) vectors and the moving tip.
function L.vectors(s)
  s.position_vect = m.always_redraw(function()
    local x, y = s.output()
    return m.Arrow(s.cn2p(0), s.cn2p(x, y), { buff = 0, color = C.POSITION_COLOR, stroke_width = 5,
      tip_length = 0.25, max_tip_length_to_length_ratio = 0.35 })
  end)
  s.velocity_vect = m.always_redraw(function()
    local x, y = s.output()
    local vx, vy = s.velocity()
    local lift = s.b == 0 and m.UP * 0.12 or m.ORIGIN
    return m.Arrow(s.cn2p(x, y) + lift, s.cn2p(x + vx, y + vy) + lift, { buff = 0, color = C.VELOCITY_COLOR,
      stroke_width = 5, tip_length = 0.25, max_tip_length_to_length_ratio = 0.35 })
  end)
  s.tip = m.always_redraw(function()
    local p = s.cn2p(s.output())
    return m.Polygon(p, p + m.vec(-0.05, 0.6, 0), p + m.vec(0.05, 0.6, 0),
      { stroke_width = 0, fill_color = m.GREY, fill_opacity = 1 })
  end)
  return s
end

--- `e^{c · t}` over the tip, and `= value` beside it when `with_output`.
function L.tip_label(s, with_output)
  return m.always_redraw(function()
    local x, y = s.output()
    local p = s.cn2p(x, y)
    local prefix = s.const_str ~= '' and (C.c(C.CONST_COLOR, s.const_str) .. ' \\cdot ') or ''
    local head = m.Tex('e^{' .. prefix .. '\\phantom{0.00}}', { font_size = 36 })
    local spot = s.b == 0 and p + m.UP * 0.75 or p + m.vec(0.25, 0.3, 0)
    head:move_to(spot + m.UP * 0.2)
    local tv = m.DecimalNumber(s.t:get_value(), { font_size = 24, color = C.T_COLOR })
    tv:next_to(head, m.RIGHT, -0.62):shift(m.UP * 0.12)
    local g = m.VGroup(head, tv)
    if with_output then
      local value = s.b == 0 and string.format('= %.2f', x) or
        string.format('= %.2f %s %.2fi', x, y < 0 and '-' or '+', abs(y))
      local out = m.Tex(value, { font_size = 36, color = C.POSITION_COLOR })
      out:next_to(g, m.RIGHT, m.SMALL_BUFF)
      g:add(out)
    end
    return g
  end)
end

--- "Position" and "Velocity" words following the vectors.
function L.vector_labels(s)
  local function label(word, color, get)
    return m.always_redraw(function()
      local a, b = get()
      local length = m.vec(b[1] - a[1], b[2] - a[2], 0)
      local n = math.sqrt(length[1] ^ 2 + length[2] ^ 2)
      local text = m.Text(word, { font_size = 30, color = color })
      text:set_width(max(0.05, min(1.5, 0.8 * n)))
      local mid = (a + b) / 2
      local side = n > 1e-6 and m.vec(length[2] / n, -length[1] / n, 0) or m.DOWN
      if s.b == 0 then side = word == 'Velocity' and m.UP or m.DOWN end
      text:next_to(mid, side, m.MED_SMALL_BUFF)
      return text
    end)
  end
  s.position_label = label('Position', C.POSITION_COLOR, function()
    local x, y = s.output()
    return s.cn2p(0), s.cn2p(x, y)
  end)
  s.velocity_label = label('Velocity', C.VELOCITY_COLOR, function()
    local x, y = s.output()
    local vx, vy = s.velocity()
    local lift = s.b == 0 and m.UP * 0.12 or m.ORIGIN
    return s.cn2p(x, y) + lift, s.cn2p(x + vx, y + vy) + lift
  end)
  return s
end

--- `d/dt e^{ct} = c · e^{ct}` and `e^0 = 1` (manim's get_deriv_and_ic) in
--- parts: { d/dt, e^{ct}, =, c, cdot, e^{ct} } and the initial condition.
function L.deriv_and_ic(const_str)
  local c = const_str and const_str ~= '' and C.c(C.CONST_COLOR, const_str) or ''
  local t = C.c(m.GREY_B, 't')
  local deriv
  if c ~= '' then
    deriv = C.row({ '\\frac{d}{d' .. t .. '}', 'e^{' .. c .. t .. '}', '=', c, '\\cdot', 'e^{' .. c .. t .. '}' },
      { font_size = 72, display = true, center = true })
  else
    -- No constant: an empty Tex ('{}') measures 4.5 units wide and pushed
    -- d/dt off the left edge, so the empty slots are points after the `=`.
    local row = C.row({ '\\frac{d}{d' .. t .. '}', 'e^{' .. t .. '}', '=', 'e^{' .. t .. '}' },
      { font_size = 72, display = true, center = true })
    local at = row[3]:get_right()
    deriv = m.VGroup(row[1], row[2], row[3], m.VectorizedPoint(at), m.VectorizedPoint(at), row[4])
  end
  -- Gaps around `=` and `\\cdot` clear the term boxes (SurroundingRectangle's
  -- buff); the row's even 0.08 put `=` against them. None after d/dt.
  local gaps = { 0.04, 0.32, 0.32, 0.28, 0.28 }
  for i = 2, 6 do
    local prev, part = deriv[i - 1], deriv[i]
    local y = part:get_center()[2]
    local gap = gaps[i - 1]
    if part:get_width() == 0 then gap = 0 elseif prev:get_width() == 0 then gap = 0.32 end
    part:next_to(prev, m.RIGHT, gap)
    part:set_y(y)
  end
  local ic = m.Tex('e^{' .. C.c(m.GREY_B, '0') .. '} = 1', { font_size = 72 })
  local group = m.VGroup(deriv, ic):arrange(m.RIGHT, m.LARGE_BUFF)
  group:to_edge(m.UP)
  return deriv, ic
end

--- Boxes and words under the velocity, constant and position terms.
function L.term_boxes(deriv, const_text)
  local parts = { m.VGroup(deriv[1], deriv[2]), deriv[4], deriv[6] }
  local colors = { C.VELOCITY_COLOR, C.CONST_COLOR, C.POSITION_COLOR }
  local words = { 'Velocity', const_text, 'Position' }
  local rects, labels = {}, {}
  for i = 1, 3 do
    rects[i] = m.SurroundingRectangle(parts[i], { color = colors[i], stroke_width = 2 })
    labels[i] = m.TexText(words[i] or '', { color = colors[i] }):next_to(rects[i], m.DOWN)
  end
  return rects, labels
end

return L
