-- Shared pieces of the chapter's parts: the eola matrices (in manim's
-- transposed form, rows = where i-hat and j-hat land), LinearTransformationScene
-- setups and the TeacherStudentsScene staging.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

C.ROTATION = { { 0, 1 }, { -1, 0 } }
C.SHEAR = { { 1, 0 }, { 1, 1 } }
--- foreground_plane_kwargs of the scenes that compose two maps.
C.WIDE = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_WIDTH, secondary_line_ratio = 0 }
C.TALL = { x_radius = m.FRAME_X_RADIUS, y_radius = m.FRAME_WIDTH, secondary_line_ratio = 0 }

--- A fresh LinearTransformationScene on the cleared screen.
function C.lt(scene, cfg)
  scene:clear()
  return m.LinearTransformationScene(scene, cfg)
end

--- The teacher and three students on the cleared screen.
function C.teacher_students(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

local blinks = 0
--- manim's random_blink, deterministic: the creatures take turns.
function C.random_blink(staging)
  local all = { staging:get_teacher() }
  for _, s in ipairs(staging:get_students()) do all[#all + 1] = s end
  blinks = blinks + 1
  staging.scene:play(m.Blink(all[(blinks * 3) % #all + 1]))
end

--- The scene's mobjects (real ones, not broken-up leftovers) except `keep`.
function C.others(scene, keep)
  local skip = {}
  for _, mob in ipairs(keep or {}) do skip[mob] = true end
  local out = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob.copy and not skip[mob] then out[#out + 1] = mob end
  end
  return out
end

--- FadeOut of each mobject in `list`.
function C.fade_outs(list)
  local anims = {}
  for _, mob in ipairs(list) do anims[#anims + 1] = m.FadeOut(mob) end
  return anims
end

return C
