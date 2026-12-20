-- Shared pieces of the DE2 port: shared_constructs.py (temperature_to_color,
-- two_d_temp_func) and wordy_scenes.py's WriteHeatEquationTemplate (the heat
-- equations), plus the 2D camera every flat part starts from.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (_2019/diffyq/part2/shared_constructs.py and
-- wordy_scenes.py, github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}
C.DEG = math.pi / 180
C.TIME_COLOR = m.YELLOW
C.X_COLOR = m.GREEN

--- manim's 2D camera inside the chapter's ThreeDScene.
function C.flat(scene)
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation({ phi = 0, theta = -90 * C.DEG, zoom = 1, focus = m.ORIGIN })
end

--- A part's start: its section, an empty screen and the flat camera.
function C.start(scene, name, source, three_d)
  scene:section(name, { source = source })
  scene:clear()
  if not three_d then C.flat(scene) end
end

function C.hex(c) return m.interpolate_color(c, c, 0) end

local TEMP_COLORS = { m.BLUE, m.TEAL, m.GREEN, m.YELLOW, 0xFF0000 }

--- shared_constructs.temperature_to_color: BLUE (min) .. TEAL .. GREEN ..
--- YELLOW .. red (max).
function C.temperature_to_color(temp, min_temp, max_temp)
  min_temp, max_temp = min_temp or -1, max_temp or 1
  local alpha = (temp - min_temp) / (max_temp - min_temp)
  alpha = math.max(0, math.min(1, alpha))
  local n = #TEMP_COLORS - 1
  local r = alpha * n
  local i = math.min(n - 1, math.floor(r))
  return m.interpolate_color(TEMP_COLORS[i + 1], TEMP_COLORS[i + 2], r - i)
end

--- shared_constructs.two_d_temp_func.
local TWO_D = {
  { 0.2, 1, 1 }, { 0.3, 3, 1 }, { 0.02, 5, 1 }, { 0.01, 7, 1 },
  { 0.5, 2, 2 }, { 0.1, 10, 2 }, { 0.01, 20, 2 },
}
function C.two_d_temp_func(x, y, t)
  local s = 0
  for _, c in ipairs(TWO_D) do
    local var = c[3] == 1 and x or y
    s = s + c[1] * math.sin(c[2] * var) * math.exp(-(c[2] ^ 2) * t)
  end
  return s
end

-- WriteHeatEquationTemplate's tex_to_color_map as \textcolor inside one Tex
-- per part (separate keys would split the fractions apart).
local MAP = { ['{t}'] = m.YELLOW, ['{x}'] = m.GREEN, ['{y}'] = m.RED, ['{z}'] = m.BLUE }

function C.color(tex, extra)
  for key, color in pairs(extra or {}) do
    tex = tex:gsub(key:gsub('%p', '%%%0'), '{\\textcolor{' .. C.hex(color) .. '}' .. key .. '}')
  end
  for key, color in pairs(MAP) do
    tex = tex:gsub(key:gsub('%p', '%%%0'), '{\\textcolor{' .. C.hex(color) .. '}' .. key .. '}')
  end
  return tex
end

-- Each part is its own Tex in a row, so rectangles and braces around a part
-- fit it (a part of one multi-part Tex has the whole expression's box).
local function tex(parts, opts)
  local row = m.VGroup()
  for _, p in ipairs(parts) do
    row:add(m.Tex(C.color(p, opts and opts.extra), { display = true, font_size = opts and opts.font_size }))
  end
  row:arrange(m.RIGHT, opts and opts.buff or 0.15)
  return row
end
C.tex = tex

function C.d1_equation(opts)
  return tex({
    '\\frac{\\partial {T}}{\\partial {t}}({x}, {t})', '=', '\\alpha \\cdot',
    '\\frac{\\partial^2 {T}}{\\partial {x}^2}({x}, {t})',
  }, opts)
end

function C.d1_equation_without_inputs(opts)
  return tex({ '\\frac{\\partial {T}}{\\partial {t}}', '=', '\\alpha \\cdot', '\\frac{\\partial^2 {T}}{\\partial {x}^2}' }, opts)
end

function C.d3_equation(opts)
  return tex({
    '\\frac{\\partial {T}}{\\partial {t}}', '=', '\\alpha \\Big(',
    '\\frac{\\partial^2 {T}}{\\partial {x}^2}', '+', '\\frac{\\partial^2 {T}}{\\partial {y}^2}', '+',
    '\\frac{\\partial^2 {T}}{\\partial {z}^2}', '\\Big)',
  }, opts)
end

function C.general_equation(opts)
  return tex({ '\\frac{\\partial {T}}{\\partial {t}}', '=', '\\alpha', '\\nabla^2 {T}' }, opts)
end

function C.d1_group()
  local g = m.VGroup(m.TexText('Heat equation\\\\(1 dimension)'), C.d1_equation({ font_size = 40 }))
  g:arrange(m.DOWN, m.MED_LARGE_BUFF)
  return g
end

function C.d3_group()
  local g = m.VGroup(m.TexText('Heat equation\\\\(3 dimensions)'), C.d3_equation({ font_size = 40 }))
  g:arrange(m.DOWN, m.MED_LARGE_BUFF)
  return g
end

--- ShowCreationThenFadeAround: a rectangle drawn around `mob`, then faded.
function C.flash_around(mob, opts)
  opts = opts or {}
  local rect = m.SurroundingRectangle(mob, { color = opts.color or m.YELLOW, buff = opts.buff or m.SMALL_BUFF,
    stroke_width = opts.stroke_width or 4 })
  local half = (opts.run_time or 1) / 2
  return m.Succession(m.Create(rect, { run_time = half }), m.FadeOut(rect, { run_time = half }))
end

return C
