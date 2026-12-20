-- RomeoAndJuliet's helpers: the two lovers (stand-in pi creatures) whose
-- love is a ValueTracker, heart eyes past 4.5, the love scales (a vertical
-- number line, a dot and "x = ..."), and the state-space point moved along
-- arcs (manim's `psp_tracker.move_to` with `path_arc`).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local L = {}

local CUTOFF = 5

--- Romeo (BLUE_E, facing left) and Juliet (BLUE_B): VGroup(romeo, juliet).
--- Each has `love_tracker` and `get_love()` (the tracker, unless a part
--- overrides it with a function of time).
function L.get_romeo_and_juliet()
  local romeo = m.PiCreature({ color = m.BLUE_E, flip = true })
  local juliet = m.PiCreature({ color = m.BLUE_B })
  for _, pi in ipairs({ romeo, juliet }) do
    pi.love_tracker = m.ValueTracker(0)
    pi.get_love = function() return pi.love_tracker:get_value() end
  end
  return m.VGroup(romeo, juliet)
end

--- Heart eyes over `pi`'s eyes, fading in as its love passes 4.5
--- (make_character_dynamic's update_eyes).
function L.heart_eyes(pi)
  return m.always_redraw(function()
    local love = pi.get_love()
    local a = math.max(0, math.min(1, (love - (CUTOFF - 0.5)) / 0.5))
    local hearts = m.VGroup()
    if a <= 0 then return hearts end
    for _, eye in ipairs(pi.eyes.submobjects) do
      local heart = C.heart()
      heart:set_width(eye:get_width() * 1.25)
      heart:move_to(eye)
      heart:set_opacity(a)
      hearts:add(heart)
    end
    return hearts
  end)
end

--- "Romeo" and "Juliet" under the lovers: VGroup; each creature keeps
--- `name_label`.
function L.get_name_labels(lovers, font_size, spacing, buff)
  local labels = m.VGroup()
  for i, name in ipairs({ 'Romeo', 'Juliet' }) do
    local label = m.Text(name, { font_size = font_size or 36 })
    label:next_to(lovers[i], m.DOWN, buff or m.MED_SMALL_BUFF)
    lovers[i].name_label = label
    labels:add(label)
  end
  labels:space_out_submobjects(spacing or 1.2)
  return labels
end

--- get_love_scale: a vertical number line -5..5 beside `creature` on side
--- `direction`, a dot at its love and "var = value" above it. Returns
--- VGroup(number_line, dot, label) with those as fields; sets
--- `creature.scale_mob`.
function L.get_love_scale(creature, direction, var_name, color)
  local number_line = m.NumberLine({ x_range = { -5, 5, 1 }, length = 1.5 * creature:get_height() })
  number_line:rotate(90 * m.DEGREES)
  number_line:next_to(creature, direction, m.MED_LARGE_BUFF)
  number_line:add_numbers({ -4, -2, 0, 2, 4 }, { font_size = 18, direction = m.LEFT, buff = 0.1 })
  number_line.numbers:set_color(m.GREY_B)
  local dot = m.always_redraw(function()
    return m.Dot(number_line:n2p(creature.get_love()), { color = color })
  end)
  local var = m.Tex(var_name .. ' =', { font_size = 36, color = color })
  local label = m.always_redraw(function()
    local value = m.DecimalNumber(creature.get_love(), { num_decimal_places = 1, font_size = 24, color = color })
    local group = m.VGroup(var:copy(), value)
    group:arrange(m.RIGHT, m.SMALL_BUFF)
    group:next_to(number_line, m.UP)
    return group
  end)
  local result = m.VGroup(number_line, dot, label)
  result.number_line, result.dot, result.label, result.var = number_line, dot, label, var
  creature.scale_mob = result
  return result
end

--- An animation moving the state-space point (trackers `px`, `py`) to
--- `target` along an arc of `path_arc` radians (0: straight), like manim's
--- `psp_tracker.move_to` with `path_arc`.
function L.move_psp(px, py, target, opts)
  opts = opts or {}
  local x0, y0 = px:get_value(), py:get_value()
  local x1, y1 = target[1], target[2]
  local arc = opts.path_arc or 0
  local function at(a)
    if math.abs(arc) < 1e-6 then return x0 + (x1 - x0) * a, y0 + (y1 - y0) * a end
    local mx, my = (x0 + x1) / 2, (y0 + y1) / 2
    local dx, dy = x1 - x0, y1 - y0
    local half = math.sqrt(dx * dx + dy * dy) / 2
    local k = half / math.tan(arc / 2) / (2 * half)
    local cx, cy = mx - dy * k, my + dx * k
    local ang = arc * a
    local rx, ry = x0 - cx, y0 - cy
    return cx + rx * math.cos(ang) - ry * math.sin(ang), cy + rx * math.sin(ang) + ry * math.cos(ang)
  end
  local trackers = m.VGroup(px, py)
  return m.UpdateFromAlphaFunc(trackers, function(c, a)
    local x, y = at(a)
    c[1]:set_value(x)
    c[2]:set_value(y)
  end, { run_time = opts.run_time or 1, rate_func = opts.rate_func })
end

return L
