-- Shared pieces of the chapter's scenes: chapter8.py's colours and
-- get_vect_tex, ThreeStepPlan.get_det (the determinant with i-hat, j-hat,
-- k-hat in its first column), and cutaways (a short Scene class the video
-- cuts to in the middle of a longer one).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py and chapter8.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {}

--- State shared by parts that continue one shot (the 3D view of parts
--- 19-25).
C.ctx = {}

C.U_COLOR = m.ORANGE
C.V_COLOR = m.ORANGE -- the video renders v orange (chapter8.py had YELLOW)
C.W_COLOR = m.MAROON_B
C.P_COLOR = m.RED

--- `\vec{\textbf{s}}` for each letter (one string for one letter).
function C.vect_tex(...)
  local out = {}
  for i, s in ipairs({ ... }) do out[i] = '\\vec{\\textbf{' .. s .. '}}' end
  return unpack(out)
end

--- `tex` coloured inside one Tex (`\textcolor{#rrggbb}{tex}`).
function C.ctex(tex, color)
  return string.format('\\textcolor{#%06X}{%s}', color, tex)
end

--- A column (or, given rows, a matrix) of TeX entries, coloured.
function C.column(entries, color)
  local mx = m.Matrix(entries)
  if color then mx:set_column_colors(color) end
  return mx
end

--- ThreeStepPlan.get_det: det of [i-hat v w] with v and w as columns,
--- i-hat, j-hat, k-hat coloured like the axes. Returns the det text with
--- the matrix added to it, and the matrix.
function C.get_det()
  local matrix = m.Matrix({
    { '\\hat{\\imath}', 'v_1', 'w_1' },
    { '\\hat{\\jmath}', 'v_2', 'w_2' },
    { '\\hat{k}', 'v_3', 'w_3' },
  })
  matrix:set_column_colors(m.X_COLOR, C.V_COLOR, C.W_COLOR)
  matrix:get_mob_matrix()[2][1]:set_color(m.Y_COLOR)
  matrix:get_mob_matrix()[3][1]:set_color(m.Z_COLOR)
  local det_text = m.get_det_text(matrix)
  det_text:add(matrix)
  return det_text, matrix
end

--- Plays `cut(scene)` on an empty screen, then puts back what was on
--- screen before.
function C.cutaway(scene, cut)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  cut(scene)
  scene:clear()
  for _, mob in ipairs(saved) do scene.mobjects[#scene.mobjects + 1] = mob end
  scene:add()
end

--- The video's side-by-side cut: what is on screen moves to the left half
--- (a cut, no animation) while `cut` plays a 3D render on the right half
--- (`Space.new(scene, { center = C.RIGHT_HALF })`); then the render goes and
--- the screen moves back.
C.RIGHT_HALF = m.vec(3.6, -0.6, 0)
function C.beside(scene, cut)
  local saved, keep = {}, {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob; keep[mob] = true end
  local group = m.VGroup(unpack(saved))
  group:shift(m.LEFT * m.FRAME_X_RADIUS / 2)
  cut(scene)
  local added = {}
  for _, mob in ipairs(scene.mobjects) do
    if not keep[mob] then added[#added + 1] = mob end
  end
  if #added > 0 then scene:remove(unpack(added)) end
  group:shift(m.RIGHT * m.FRAME_X_RADIUS / 2)
end

--- A 16:9 rectangle (the screen frames of NextVideo and Prerequisites).
function C.screen_rect(height, color)
  local rect = m.Rectangle({ width = 16, height = 9, color = color or m.BLUE })
  rect:set_height(height)
  return rect
end

return C
