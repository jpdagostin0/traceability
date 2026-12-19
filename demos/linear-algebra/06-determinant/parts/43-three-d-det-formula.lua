-- ThreeDDetFormula: the 3x3 formula by cofactors along the first row.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The 3D formula', { source = 536 })
  scene:clear()
  local function letters(s)
    local out = {}
    for ch in s:gmatch('.') do out[#out + 1] = ch end
    return out
  end
  local matrix = m.Matrix({ letters('abc'), letters('def'), letters('ghi') })
  matrix:set_column_colors(C.X_COLOR, C.Y_COLOR, C.Z_COLOR)
  local m1 = m.Matrix({ { 'e', 'f' }, { 'h', 'i' } })
  m1:set_column_colors(C.Y_COLOR, C.Z_COLOR)
  local m2 = m.Matrix({ { 'd', 'f' }, { 'g', 'i' } })
  m2:set_column_colors(C.X_COLOR, C.Z_COLOR)
  local m3 = m.Matrix({ { 'd', 'e' }, { 'g', 'h' } })
  m3:set_column_colors(C.X_COLOR, C.Y_COLOR)
  local groups = {}
  -- manim adds the det text into each matrix: one piece when arranged.
  for k, mx in ipairs({ matrix, m1, m2, m3 }) do groups[k] = m.VGroup(m.VGroup(mx, m.get_det_text(mx))) end
  local entries = matrix:get_entries()
  local a, b, c = entries[1], entries[2], entries[3]
  local parts = {
    groups[1],
    m.VGroup(m.Tex('='), a:copy(), groups[2][1]),
    m.VGroup(m.Tex('-'), b:copy(), groups[3][1]),
    m.VGroup(m.Tex('+'), c:copy(), groups[4][1]),
  }
  for _, p in ipairs(parts) do p:arrange(m.RIGHT, 0.2) end
  parts[2]:next_to(parts[1], m.RIGHT)
  parts[3]:next_to(parts[2], m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  parts[4]:next_to(parts[3], m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local all = m.VGroup(unpack(parts))
  all:center():to_edge(m.UP)
  for _, p in ipairs(parts) do scene:play(m.Write(p)) end
  scene:wait(2)
end
