-- PutTogether3x3Matrix and its subclass PutTogetherRotationMatrix: where
-- i-hat, j-hat and k-hat land, written as three columns, which slide
-- together into one 3x3 matrix. Drawn fixed in the frame, over the 3D
-- picture they describe (the video composites them the same way).
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

local P = {}

P.CONFIG = {
  col1 = { 1, 0, -1 },
  col2 = { 1, 1, 0 },
  col3 = { 1, 0, 1 },
}

--- Plays the class on `scene` with `config` (col1, col2, col3) and returns
--- the finished matrix's parts (a VGroup).
function P.construct(scene, config)
  config = config or P.CONFIG
  local i_to = m.Tex('\\hat{\\imath} \\to'):set_color(m.X_COLOR)
  local j_to = m.Tex('\\hat{\\jmath} \\to'):set_color(m.Y_COLOR)
  local k_to = m.Tex('\\hat{k} \\to'):set_color(m.Z_COLOR)
  local i_array = m.Matrix(config.col1)
  local j_array = m.Matrix(config.col2)
  local k_array = m.Matrix(config.col3)
  local gaps = { m.Tex('='):set_color(m.BLACK), m.Tex('='):set_color(m.BLACK), m.Tex('='):set_color(m.BLACK) }
  local everything = m.VGroup(
    i_to, i_array, gaps[1],
    j_to, j_array, gaps[2],
    k_to, k_array, gaps[3])
  everything:arrange(m.RIGHT, 0.1)
  -- manim's FRAME_WIDTH - 1 band shrinks to the reader's portrait pane:
  -- two thirds of it keeps the columns big enough to read there.
  everything:set_width((m.FRAME_WIDTH - 1) * 0.7)
  everything:to_edge(m.DOWN)

  i_array:set_color(m.X_COLOR)
  j_array:set_color(m.Y_COLOR)
  k_array:set_color(m.Z_COLOR)
  local arrays = { i_array, j_array, k_array }
  local rows = {}
  for i = 1, 3 do
    rows[i] = {}
    for j, array in ipairs(arrays) do rows[i][j] = array:copy():get_mob_matrix()[i][1] end
  end
  local matrix = m.MobjectMatrix(rows)
  matrix:to_edge(m.DOWN)
  S.hud(everything)
  S.hud(matrix)
  -- The source wrote the columns on a black screen of their own; over the 3D
  -- picture a backing keeps the axes from running through them.
  local backing = S.hud(m.BackgroundRectangle(everything, { buff = 0.15, fill_opacity = 0.85 }))
  scene:add(backing)

  local start_entries, target_entries = {}, {}
  for j, array in ipairs(arrays) do
    for i = 1, 3 do
      start_entries[#start_entries + 1] = array:get_mob_matrix()[i][1]
      target_entries[#target_entries + 1] = matrix:get_mob_matrix()[i][j]
    end
  end
  local start_brackets = m.VGroup(i_array:get_brackets()[1], k_array:get_brackets()[2])
  local target_brackets = matrix:get_brackets()

  for _, mob in ipairs(everything.submobjects) do
    scene:play(m.Write(mob, { run_time = 1 }))
  end
  scene:wait()
  local leaving = m.VGroup(i_to, j_to, k_to, gaps[1], gaps[2], gaps[3],
    i_array:get_brackets()[2], j_array:get_brackets(), k_array:get_brackets()[1])
  scene:play(
    m.FadeOut(leaving),
    m.Transform(m.VGroup(unpack(start_entries)), m.VGroup(unpack(target_entries))),
    m.Transform(start_brackets, target_brackets))
  scene:wait()
  return m.VGroup(m.VGroup(unpack(start_entries)), start_brackets)
end

return P
