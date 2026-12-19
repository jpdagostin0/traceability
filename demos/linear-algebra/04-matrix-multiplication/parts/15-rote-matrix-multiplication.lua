-- RoteMatrixMultiplication (NumericalMatrixMultiplication of
-- once_useful_constructs/matrix_multiplication.py): the algorithm usually
-- taught, entry by entry. Each step plays in half the original's second
-- so the class fits the nine seconds the video gives it.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local left_matrix = { { -3, 1 }, { 2, 5 } }
local right_matrix = { { 5, 3 }, { 7, -3 } }
local STEP = 0.5

local function get_result_matrix(left, right)
  local rows = {}
  for a = 1, 2 do
    rows[a] = {}
    for b = 1, 2 do
      local parts = {}
      for c = 1, 2 do
        parts[c] = (c == 1 and '' or '+') .. string.format('(%d)(%d)', left[a][c], right[c][b])
      end
      rows[a][b] = m.Tex(parts[1], parts[2])
    end
  end
  -- Wide pitches: the entries are whole sums.
  return m.MobjectMatrix(rows, { h_buff = 4.6 })
end

return function(scene)
  scene:section('The rote way', { source = 420 })
  scene:clear()
  local left = m.Matrix(left_matrix)
  local right = m.Matrix(right_matrix)
  local result = get_result_matrix(left_matrix, right_matrix)
  local everything = m.VGroup(left, right, m.Tex('='), result)
  everything:arrange(m.RIGHT)
  everything:set_width(m.FRAME_WIDTH - 1)
  scene:add(everything)

  local l, r, res = left:get_mob_matrix(), right:get_mob_matrix(), result:get_mob_matrix()
  local circle = m.Circle({ radius = l[1][1]:get_height(), color = m.GREEN })
  local circles = m.VGroup(m.VectorizedPoint(l[1][1]:get_center()), m.VectorizedPoint(r[1][1]:get_center()))
  for a = 1, 2 do for b = 1, 2 do res[a][b]:set_color(m.BLACK) end end
  local lagging = {}
  for a = 1, 2 do
    for b = 1, 2 do
      for c = 1, 2 do
        l[a][c]:set_color(m.YELLOW)
        r[c][b]:set_color(m.YELLOW)
      end
      for c = 1, 2 do
        local start_parts = m.VGroup(l[a][c]:copy(), r[c][b]:copy())
        local entry = res[a][b][c]
        local new_circles = m.VGroup(circle:copy():move_to(l[a][c]), circle:copy():move_to(r[c][b]))
        scene:play(m.Transform(circles, new_circles), { run_time = STEP })
        local target = entry:copy():set_color(m.YELLOW)
        local anims = { m.Transform(start_parts, target, { path_arc = -math.pi / 2, lag_ratio = 0 }) }
        for _, x in ipairs(lagging) do anims[#anims + 1] = x end
        anims[#anims + 1] = { run_time = STEP }
        scene:play(unpack(anims))
        entry:set_color(m.YELLOW)
        scene:remove(start_parts)
        scene:add(entry)
        lagging = { m.ApplyMethod(entry, function(e) e:set_color(m.WHITE) end) }
      end
      for c = 1, 2 do
        l[a][c]:set_color(m.WHITE)
        r[c][b]:set_color(m.WHITE)
      end
    end
  end
  local anims = { m.FadeOut(circles) }
  for _, x in ipairs(lagging) do anims[#anims + 1] = x end
  scene:play(unpack(anims))
  scene:wait()
end
