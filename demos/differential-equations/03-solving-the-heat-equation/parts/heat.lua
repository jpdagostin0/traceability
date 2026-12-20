-- Shared pieces of the heat equation chapter: the colours and equations of
-- WriteHeatEquationTemplate (_2019/diffyq/part2/wordy_scenes.py), the 2D
-- camera, live numbers and the state parts hand to each other.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos, _2019/diffyq/part3). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local H = {}

H.DEG = m.DEGREES
H.TAU = 2 * math.pi
H.PI = math.pi

-- Hex strings for \textcolor (m.GREEN etc. are numbers).
local function hex(c) return string.format('#%06X', m.interpolate_color(c, c, 0)) end
H.hex = hex
H.X_HEX, H.T_HEX = '#83C167', '#FFFF00'

-- The camera that makes the ThreeDScene look like manim's 2D camera.
H.FLAT = { phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } }

--- Puts the camera back to the flat 2D view (instantly).
function H.flat(scene)
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation(H.FLAT)
end

--- Starts a part: a section at the video time `source`, an empty scene,
--- and the flat camera unless `opts.three_d`.
function H.begin(scene, name, source, opts)
  opts = opts or {}
  scene:section(name, { source = source })
  scene:clear()
  if not opts.three_d then H.flat(scene) end
end

--- `s` with WriteHeatEquationTemplate's colours: {x} green, {t} yellow,
--- {y} red, {z} blue (the `{...}` keys of tex_to_color_map).
function H.c(s)
  s = s:gsub('{x}', '{\\textcolor{' .. H.X_HEX .. '}{x}}')
  s = s:gsub('{t}', '{\\textcolor{' .. H.T_HEX .. '}{t}}')
  return s
end

--- An m.Tex of parts coloured by `H.c`.
function H.tex(...)
  local args = { ... }
  for i, a in ipairs(args) do
    if type(a) == 'string' then args[i] = H.c(a) end
  end
  return m.Tex(unpack(args))
end

--- get_d1_equation: dT/dt (x, t) = alpha * d2T/dx2 (x, t), in four parts.
function H.d1_equation(opts)
  return H.tex('{\\partial T \\over \\partial {t}}({x}, {t})', '=', '\\alpha \\cdot',
    '{\\partial^2 T \\over \\partial {x}^2}({x}, {t})', opts or { display = true })
end

--- get_d1_equation_without_inputs.
function H.d1_equation_without_inputs(opts)
  return H.tex('{\\partial T \\over \\partial {t}}', '=', '\\alpha \\cdot',
    '{\\partial^2 T \\over \\partial {x}^2}', opts or { display = true })
end

-- Glyph widths of a live number, in units of the font size / 48.
local GLYPH = { ['.'] = 0.28, ['-'] = 0.6 }

--- A number that changes every frame, built from one cached Tex per
--- character (a whole-string Tex would be typeset anew each frame).
--- `opts`: num_decimal_places (2), font_size (48), color.
function H.live_number(value, opts)
  opts = opts or {}
  local places = opts.num_decimal_places or 2
  local s = string.format('%.' .. places .. 'f', value)
  local size = opts.font_size or 48
  local unit = 0.5 * size / 48
  local g = m.VGroup()
  local x = 0
  -- Glyph boxes are their ink: digits and the point sit on the baseline
  -- (y = 0), the minus on the math axis; the digits end up centred.
  for ch in s:gmatch('.') do
    local w = (GLYPH[ch] or 0.5) * unit
    local glyph = m.Tex(ch, { font_size = size, color = opts.color })
    if ch == '-' then
      glyph:move_to({ x + w / 2, 0.25 * unit, 0 })
    else
      glyph:move_to({ x + w / 2, 0, 0 }, m.DOWN)
    end
    g:add(glyph)
    x = x + w
  end
  g:shift({ -x / 2, -0.33 * unit, 0 })
  return g
end

-- State parts share (a part that resumes an earlier class reads it here).
H.ctx = {}

return H
