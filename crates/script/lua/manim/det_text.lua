-- manim's get_det_text: "det( matrix ) = value" around a Matrix mobject.

local shared = require 'manim.shared'
local M = shared.M

--- A parenthesis as tall as `height`: an arc bulging left (`side` -1) or
--- right (1).
local function paren(height, side, opts)
  local r = height * 0.9
  local half = math.asin(math.min(1, height / 2 / r))
  local start = side < 0 and math.pi - half or -half
  local arc = M.Arc({ radius = r, start_angle = start, angle = 2 * half, color = opts.color or M.WHITE,
    stroke_width = opts.stroke_width or 3 })
  return arc
end

--- "det(", ")" around `matrix` (a Matrix mobject) and, when `determinant`
--- is given, "= determinant" after it (manim's `get_det_text`). Returns a
--- group `{ det, l_paren, r_paren[, eq, result] }`; `opts.background_rect`
--- puts a backing behind "det".
function M.get_det_text(matrix, determinant, opts)
  opts = opts or {}
  local h = math.max(matrix:get_height(), 0.5)
  local l_paren, r_paren = paren(h, -1, opts), paren(h, 1, opts)
  l_paren:next_to(matrix, M.LEFT, 0.1)
  r_paren:next_to(matrix, M.RIGHT, 0.1)
  local det = M.TexText('det', { font_size = opts.font_size })
  det:next_to(l_paren, M.LEFT, 0.1)
  if opts.background_rect then det:add_background_rectangle() end
  local group = M.VGroup(det, l_paren, r_paren)
  if determinant ~= nil then
    local eq = M.Tex('=', { font_size = opts.font_size })
    eq:next_to(r_paren, M.RIGHT, 0.1)
    local text = type(determinant) == 'number' and M.format_number(determinant,
      math.abs(determinant - math.floor(determinant + 0.5)) < 1e-9 and 0 or 2) or tostring(determinant)
    local result = M.Tex(text, { font_size = opts.font_size, color = opts.result_color })
    result:next_to(eq, M.RIGHT, 0.2)
    group:add(eq, result)
    group.eq, group.result = eq, result
  end
  group.det, group.l_paren, group.r_paren = det, l_paren, r_paren
  return group
end
