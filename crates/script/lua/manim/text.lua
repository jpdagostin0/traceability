-- Text and TeX, matrices, numbers, braces, value trackers and redrawn mobjects.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, atan2, floor, abs, min, max, PI = math.sqrt, math.atan2, math.floor, math.abs, math.min, math.max, math.pi
local FONT_UNIT, tovec, rgb, Mobject, class, current = I.FONT_UNIT, I.tovec, I.rgb, I.Mobject, I.class, I.current
local new_mobject, touch, VMobject, vmobject = I.new_mobject, I.touch, I.VMobject, I.vmobject

--- Text with inline TeX (`$...$`), drawn with `pl:text`.
function M.Text(text, opts)
  opts = opts or {}
  local size = (opts.font_size or 48) * FONT_UNIT
  local w, h = pipeline.text.measure(text, size)
  w, h = max(w, 1e-3), max(h, 1e-3)
  local color = rgb(opts.color or M.WHITE)
  local m = new_mobject('text', {
    text = text,
    text_width = w / size,
    text_height = h / size,
    -- Corners: bottom left, bottom right, top right, top left.
    points = { -w / 2, -h / 2, 0, w / 2, -h / 2, 0, w / 2, h / 2, 0, -w / 2, h / 2, 0 },
    fill_color = color,
    stroke_color = color,
    fill_opacity = opts.opacity or 1,
    stroke_opacity = opts.opacity or 1,
    stroke_width = 0,
  })
  return m
end

--- TeX math: the arguments are joined and typeset in math mode.
function M.Tex(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  return M.Text('$' .. table.concat(args, ' ') .. '$', opts)
end
M.MathTex = M.Tex
M.OldTex = M.Tex

--- Text that may hold inline TeX between dollar signs.
M.TexText = M.Text
M.OldTexText = M.Text

--- A matrix of entries (numbers or TeX strings), typeset with brackets.
function M.Matrix(rows, opts)
  opts = opts or {}
  local lines = {}
  for _, row in ipairs(rows) do
    local cells = {}
    for _, v in ipairs(row) do
      cells[#cells + 1] = type(v) == 'number' and M.format_number(v, opts.num_decimal_places) or tostring(v)
    end
    lines[#lines + 1] = table.concat(cells, ' & ')
  end
  local env = opts.bracket or 'bmatrix'
  return M.Tex('\\begin{' .. env .. '}' .. table.concat(lines, ' \\\\ ') .. '\\end{' .. env .. '}', opts)
end

function M.format_number(v, places)
  places = places or (v == floor(v) and 0 or 2)
  local s = string.format('%.' .. places .. 'f', v)
  if s == '-0' then s = '0' end
  return s
end

--- A number typeset with `num_decimal_places` (2) decimals.
function M.DecimalNumber(value, opts)
  opts = opts or {}
  local places = opts.num_decimal_places or 2
  local text = string.format('%.' .. places .. 'f', value)
  if opts.include_sign and value >= 0 then text = '+' .. text end
  local m = M.Tex(text, opts)
  m.value = value
  return m
end

function M.Integer(value, opts)
  opts = opts or {}
  opts.num_decimal_places = 0
  return M.DecimalNumber(value, opts)
end

--- A curly brace along the `direction` side (DOWN) of a mobject.
function M.Brace(mob, direction, opts)
  opts = opts or {}
  direction = tovec(direction or M.DOWN)
  local angle = atan2(direction[2], direction[1]) + PI / 2
  -- Built below the mobject turned so that `direction` points down.
  local lo, hi = mob:copy():rotate(-angle, { about_point = M.ORIGIN }):get_bounds()
  local width = hi[1] - lo[1]
  local depth = min(0.25, 0.1 + width * 0.05)
  local top = lo[2] - M.SMALL_BUFF
  local pts = {}
  local n = 64
  for i = 0, n do
    local s = i / n
    -- Rounded ends rising to the arms, and a point in the middle.
    local ends = sqrt(min(1, s * 12)) * sqrt(min(1, (1 - s) * 12))
    local tip = max(0, 1 - abs(s - 0.5) * 24)
    local y = top - depth * (0.5 * ends + 0.5 * tip)
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = lo[1] + width * s, y, 0
  end
  local brace = vmobject(pts, opts, { stroke_width = 3 })
  brace:rotate(angle, { about_point = M.ORIGIN })
  brace.brace_direction = direction
  return setmetatable(brace, I.Brace)
end

I.Brace = class('Brace', VMobject)

--- Text placed at the tip of the brace.
function I.Brace:get_text(text, opts)
  local label = M.Text(text, opts)
  label:next_to(self, self.brace_direction, M.SMALL_BUFF)
  return label
end

function I.Brace:get_tex(...)
  local label = M.Tex(...)
  label:next_to(self, self.brace_direction, M.SMALL_BUFF)
  return label
end

--- A value tracked over the timeline, for `always_redraw` and updaters.
function M.ValueTracker(value)
  local t = new_mobject('value', { value = value or 0 })
  t.is_tracker = true
  return t
end

--- A tracker following the scene parameter `name` from `t.params`: its value
--- is `pipeline.params[name]` whenever it is read, so `always_redraw`
--- builders follow the page's slider. `default` stands in while there is no
--- value yet (at chunk level, before `pipeline.conf`).
function M.Parameter(name, default)
  local t = M.ValueTracker(default)
  if default ~= nil then t.value = default end
  t.param = name
  return t
end

function Mobject:get_value()
  if self.param then
    local value = pipeline.params[self.param]
    if value ~= nil then return value end
  end
  return current(self).value
end

function Mobject:set_value(value)
  if self.param then error("m.Parameter '" .. self.param .. "' is set on the page, not by the scene", 2) end
  self.value = value
  touch(self)
  return self
end

function Mobject:increment_value(d) return self:set_value(self.value + d) end

--- A mobject rebuilt by `f()` every time it is drawn (manim's always_redraw).
function M.always_redraw(f)
  local m = new_mobject('dynamic', { builder = f })
  return m
end
