-- manim's colour constants and colour helpers.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, min, max = math.floor, math.min, math.max

local colors = {
  BLUE_E = 0x1C758A, BLUE_D = 0x29ABCA, BLUE_C = 0x58C4DD, BLUE_B = 0x9CDCEB, BLUE_A = 0xC7E9F1,
  TEAL_E = 0x49A88F, TEAL_D = 0x55C1A7, TEAL_C = 0x5CD0B3, TEAL_B = 0x76DDC0, TEAL_A = 0xACEAD7,
  GREEN_E = 0x699C52, GREEN_D = 0x77B05D, GREEN_C = 0x83C167, GREEN_B = 0xA6CF8C, GREEN_A = 0xC9E2AE,
  YELLOW_E = 0xE8C11C, YELLOW_D = 0xF4D345, YELLOW_C = 0xFFFF00, YELLOW_B = 0xFFEA94, YELLOW_A = 0xFFF1B6,
  GOLD_E = 0xC78D46, GOLD_D = 0xE1A158, GOLD_C = 0xF0AC5F, GOLD_B = 0xF9B775, GOLD_A = 0xF7C797,
  RED_E = 0xCF5044, RED_D = 0xE65A4C, RED_C = 0xFC6255, RED_B = 0xFF8080, RED_A = 0xF7A1A3,
  MAROON_E = 0x94424F, MAROON_D = 0xA24D61, MAROON_C = 0xC55F73, MAROON_B = 0xEC92AB, MAROON_A = 0xECABC1,
  PURPLE_E = 0x644172, PURPLE_D = 0x715582, PURPLE_C = 0x9A72AC, PURPLE_B = 0xB189C6, PURPLE_A = 0xCAA3E8,
  GREY_E = 0x222222, GREY_D = 0x444444, GREY_C = 0x888888, GREY_B = 0xBBBBBB, GREY_A = 0xDDDDDD,
  WHITE = 0xFFFFFF, BLACK = 0x000000, GREY_BROWN = 0x736357, DARK_BROWN = 0x8B4513,
  LIGHT_BROWN = 0xCD853F, PINK = 0xD147BD, LIGHT_PINK = 0xDC75CD, GREEN_SCREEN = 0x00FF00,
  ORANGE = 0xFF862F, PURE_RED = 0xFF0000, PURE_GREEN = 0x00FF00, PURE_BLUE = 0x0000FF,
}
for _, hue in ipairs({ 'BLUE', 'TEAL', 'GREEN', 'YELLOW', 'GOLD', 'RED', 'MAROON', 'PURPLE', 'GREY' }) do
  colors[hue] = colors[hue .. '_C']
end
for name, value in pairs(colors) do
  M[name] = value
  if name:find('GREY') then M[name:gsub('GREY', 'GRAY')] = value end
end

--- `{ r, g, b }` in 0..1 from 0xRRGGBB, '#rrggbb' or an `{ r, g, b }` table.
local function rgb(c)
  if type(c) == 'table' then return { c[1], c[2], c[3] } end
  if type(c) == 'string' then c = tonumber(c:gsub('^#', ''), 16) or 0xFFFFFF end
  c = c or 0xFFFFFF
  return { floor(c / 65536) % 256 / 255, floor(c / 256) % 256 / 255, c % 256 / 255 }
end
M.rgb = rgb

local function to_hex(c)
  local function byte(v) return floor(max(0, min(1, v)) * 255 + 0.5) end
  return byte(c[1]) * 65536 + byte(c[2]) * 256 + byte(c[3])
end

--- The colour a fraction `alpha` of the way from `a` to `b`, as 0xRRGGBB.
function M.interpolate_color(a, b, alpha)
  a, b = rgb(a), rgb(b)
  return to_hex({ a[1] + (b[1] - a[1]) * alpha, a[2] + (b[2] - a[2]) * alpha, a[3] + (b[3] - a[3]) * alpha })
end

--- `n` colours evenly spread along the gradient through `list`.
function M.color_gradient(list, n)
  local out = {}
  if n == 1 then return { list[1] } end
  for i = 0, n - 1 do
    local s = i / (n - 1) * (#list - 1)
    local k = min(floor(s), #list - 2)
    out[#out + 1] = M.interpolate_color(list[k + 1], list[k + 2], s - k)
  end
  return out
end

local function lerp_rgb(a, b, t)
  return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

I.lerp_rgb, I.rgb, I.to_hex = lerp_rgb, rgb, to_hex
