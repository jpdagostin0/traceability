-- Shared pieces of the chapter's parts: chapter2.py's colours, which
-- chapter3.py imports, and cutaways (a short Scene class the video cuts to
-- in the middle of a longer one, after which the longer one resumes).
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {
  DISTANCE_COLOR = m.BLUE,
  TIME_COLOR = m.YELLOW,
  VELOCITY_COLOR = m.GREEN,
}
C.OUTPUT_COLOR = C.DISTANCE_COLOR
C.INPUT_COLOR = C.TIME_COLOR
C.DERIVATIVE_COLOR = C.VELOCITY_COLOR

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

--- A deterministic random number generator in [0, 1) (scenes must come
--- out the same on every load).
function C.random(seed)
  local state = seed or 1
  return function()
    state = (state * 1103515245 + 12345) % 2147483648
    return state / 2147483648
  end
end

return C
